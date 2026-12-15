import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../data/alighting_timetable_loader.dart';
import '../data/metro_alert_station_names.g.dart';
import '../data/alighting_station_readings.dart';
import '../../settings/presentation/timetable_terms_page.dart';
import '../domain/mita_timetable.dart';
import '../domain/toei_alert_timetables.dart';
import '../domain/timer_station_search.dart';

const _jstOffset = Duration(hours: 9);
final _timetableLoader = AlightingTimetableLoader.bundled();

String _jst(DateTime instant, {bool seconds = false}) {
  final t = instant.toUtc().add(_jstOffset);
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${pad(t.month)}-${pad(t.day)} ${pad(t.hour)}:${pad(t.minute)}'
      '${seconds ? ':${pad(t.second)}' : ''}';
}

class MitaTimerPage extends StatefulWidget {
  const MitaTimerPage({
    super.key,
    required this.stationNameDisplayMode,
    this.loadTimetables,
    this.timetableLoader,
    this.now = DateTime.now,
  });

  final StationNameDisplayMode stationNameDisplayMode;
  final Future<List<MitaTimetable>> Function()? loadTimetables;
  final AlightingTimetableLoader? timetableLoader;
  final DateTime Function() now;

  static const alarmChannel = MethodChannel('app.iccardreader/alighting_timer');

  @override
  State<MitaTimerPage> createState() => _MitaTimerPageState();
}

class _MitaTimerPageState extends State<MitaTimerPage>
    with WidgetsBindingObserver {
  late Future<ToeiAlertTimetables> _loading;
  late final AlightingTimetableLoader _source;
  late ToeiAlertTimetables _catalog;
  Future<ToeiAlertTimetables>? _injected;
  String? _from, _to, _permission, _message;
  ToeiAlertJourney? _selected;
  DateTime? _departureAfter;
  bool _showReservation = false, _loadedReservations = false, _arriveBy = false;
  String? _editingId;
  int _leadSeconds = 120;
  static const _gutters = 20.0;
  List<Map<String, Object?>> _reservations = [];
  String? _activeIssue, _interruption;
  Timer? _expiration;
  bool _working = false;

  String _l(String ko, String en, String ja) => localized(context, ko, en, ja);
  MethodChannel get _channel => MitaTimerPage.alarmChannel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _source = widget.timetableLoader ?? _timetableLoader;
    _catalog = _source.catalog;
    _loading = _loadTimetables();
    unawaited(_refresh());
  }

  Future<ToeiAlertTimetables> _loadTimetables() async {
    if (widget.loadTimetables case final load?) {
      return _injected ??= _loadInjected(load);
    }
    if (_from == null || _to == null) return _catalog;
    return _source.loadPair(_from!, _to!);
  }

  Future<ToeiAlertTimetables> _loadInjected(
    Future<List<MitaTimetable>> Function() load,
  ) async {
    try {
      return _catalog = ToeiAlertTimetables(await load());
    } catch (_) {
      _injected = null;
      rethrow;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _expiration?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_working) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final status = await _channel.invokeMapMethod<String, Object?>('active');
      if (!mounted) return;
      _expiration?.cancel();
      final rows = (status?['reservations'] as List? ?? const [])
          .map((r) => Map<String, Object?>.from(r as Map))
          .toList();
      setState(() {
        _reservations = rows;
        if (!_loadedReservations) {
          _showReservation = rows.isNotEmpty;
          _loadedReservations = true;
        }
        _activeIssue = status?['issue'] as String?;
        _interruption = status?['interruption'] as String?;
      });
      if (rows.isNotEmpty) {
        final at = rows
            .map((r) => r['at'] as int)
            .reduce((a, b) => a < b ? a : b);
        final remaining = DateTime.fromMillisecondsSinceEpoch(
          at,
        ).difference(widget.now());
        if (remaining > Duration.zero) {
          _expiration = Timer(remaining + const Duration(seconds: 1), _refresh);
        }
      }
    } on PlatformException {
      // A failed refresh is not evidence that Android canceled the reservation.
    } on MissingPluginException {
      // A widget preview may not have an Android host.
    }
  }

  String _station(MitaStation station) {
    final (ko, en) = _stationNames(station);
    return displayStationName(
      japanese: station.japanese,
      korean: ko,
      english: en,
      mode: widget.stationNameDisplayMode,
    );
  }

  String _headsign(MitaTimetable timetable, String japanese) {
    for (final station in timetable.stations) {
      if (station.japanese == japanese) return _station(station);
    }
    if (timetable.route == 'TWR.Rinkai') {
      final translated = switch (japanese) {
        '川越' => ('가와고에', 'Kawagoe'),
        '大宮' => ('오미야', 'Omiya'),
        '赤羽' => ('아카바네', 'Akabane'),
        '武蔵浦和' => ('무사시우라와', 'Musashi-urawa'),
        '池袋' => ('이케부쿠로', 'Ikebukuro'),
        _ => null,
      };
      if (translated != null) {
        return displayStationName(
          japanese: japanese,
          korean: translated.$1,
          english: translated.$2,
          mode: widget.stationNameDisplayMode,
        );
      }
    }
    if (timetable.route.startsWith('TokyoMetro.')) {
      final translated = metroAlertNamesByJapanese[japanese];
      if (translated != null) {
        return displayStationName(
          japanese: japanese,
          korean: translated.$1,
          english: translated.$2,
          mode: widget.stationNameDisplayMode,
        );
      }
    }
    final names = switch (japanese) {
      '笹塚' || '笹塚' => ('사사즈카', 'Sasazuka'),
      '橋本' => ('하시모토', 'Hashimoto'),
      '京王多摩センター' => ('게이오타마센터', 'Keio-tama-center'),
      '若葉台' => ('와카바다이', 'Wakabadai'),
      '海老名' => ('에비나', 'Ebina'),
      '日吉' => ('히요시', 'Hiyoshi'),
      '武蔵小杉' => ('무사시코스기', 'Musashi-kosugi'),
      '新横浜' => ('신요코하마', 'Shin-yokohama'),
      '西谷' => ('니시야', 'Nishiya'),
      '湘南台' => ('쇼난다이', 'Shonandai'),
      '大和' => ('야마토', 'Yamato'),
      '京急久里浜' => ('게이큐쿠리하마', 'Keikyu Kurihama'),
      '京成高砂' => ('게이세이타카사고', 'Keisei Takasago'),
      '京成成田' => ('게이세이나리타', 'Keisei Narita'),
      '京成佐倉' => ('게이세이사쿠라', 'Keisei Sakura'),
      '金沢文庫' => ('가나자와분코', 'Kanazawa-bunko'),
      '逗子・葉山' => ('즈시·하야마', 'Zushi-Hayama'),
      '三崎口' => ('미사키구치', 'Misakiguchi'),
      '三浦海岸' => ('미우라카이간', 'Miurakaigan'),
      '成田空港' => ('나리타공항', 'Narita Airport'),
      '神奈川新町' => ('가나가와신마치', 'Kanagawa-shimmachi'),
      '羽田空港' => ('하네다공항', 'Haneda Airport'),
      '印西牧の原' => ('인자이마키노하라', 'Inzai-makinohara'),
      '印旛日本医大' => ('인바니혼이다이', 'Imba-nihon-idai'),
      '宗吾参道' => ('소고산도', 'Sogosando'),
      '芝山千代田' => ('시바야마치요다', 'Shibayama-chiyoda'),
      '品川' => ('시나가와', 'Shinagawa'),
      '青砥' => ('아오토', 'Aoto'),
      '唐津' => ('가라쓰', 'Karatsu'),
      '西唐津' => ('니시카라쓰', 'Nishi-karatsu'),
      '筑前前原' => ('지쿠젠마에바루', 'Chikuzen-maebaru'),
      '筑前深江' => ('지쿠젠후카에', 'Chikuzen-fukae'),
      '中央林間' => ('주오린칸', 'Chuo-rinkan'),
      '長津田' => ('나가쓰타', 'Nagatsuta'),
      '鷺沼' => ('사기누마', 'Saginuma'),
      '南栗橋' => ('미나미쿠리하시', 'Minami-kurihashi'),
      '久喜' => ('구키', 'Kuki'),
      '北越谷' => ('기타코시가야', 'Kita-koshigaya'),
      '東武動物公園' => ('도부도부쓰코엔', 'Tobu-dobutsu-koen'),
      _ => null,
    };
    if (names == null ||
        (!timetable.route.startsWith('TokyoMetro.') &&
            !{
              'Toei.Mita',
              'TokyoMetro.Hanzomon',
              'Toei.Shinjuku',
              'Toei.Asakusa',
              'Toei.Oedo',
              'Fukuoka.Airport',
              'Fukuoka.Hakozaki',
              'Fukuoka.Nanakuma',
            }.contains(timetable.route))) {
      return japanese;
    }
    return displayStationName(
      japanese: japanese,
      korean: names.$1,
      english: names.$2,
      mode: widget.stationNameDisplayMode,
    );
  }

  Future<void> _alarm({
    DateTime? at,
    String? body,
    String? openPermission,
    bool closeBookingOnSuccess = false,
    String? cancelId,
  }) async {
    if (_working) return;
    final selection = _selected;
    if (at != null && selection != null) {
      if (!selection.timetable.canSchedule(
            selection.trip,
            leadSeconds: _leadSeconds,
            now: widget.now(),
          ) ||
          at !=
              selection.trip.arrivalUtc.subtract(
                Duration(seconds: _leadSeconds),
              )) {
        _toast(
          _l(
            '예약할 수 없는 알림 시각이에요. 다른 열차를 선택해 주세요.',
            'This alert time is unavailable. Choose another train.',
            'この時刻には通知を予約できません。別の列車を選んでください。',
          ),
        );
        return;
      }
    }
    setState(() {
      _working = true;
      _message = null;
      if (openPermission == null) _permission = null;
    });
    try {
      if (openPermission != null) {
        await _channel.invokeMethod<bool>('permission', {
          'kind': openPermission,
        });
      } else if (at == null) {
        await _channel.invokeMethod<void>('cancel', {'id': cancelId!});
        if (!mounted) return;
        _resetSearch();
        _showReservation = _reservations.length > 1;
        _toast(_l('예약을 취소했어요.', 'Alarm canceled.', '通知予約を取り消しました。'));
      } else {
        final status = await _channel.invokeMethod<String>('schedule', {
          'at': at.millisecondsSinceEpoch,
          'title': _l('곧 내릴 역이에요', 'Your stop is coming up', 'まもなく降車駅です'),
          'body': body!,
          'channelName': _l('하차 알림', 'Alighting alerts', '降車通知'),
          if (_editingId != null) 'replaceId': _editingId,
        });
        if (!mounted) return;
        if (status == 'ok' && closeBookingOnSuccess) {
          _selected = null;
          _editingId = null;
          _showReservation = true;
        }
        _permission = switch (status) {
          'exact' || 'channel' || 'notifications' => status,
          _ => null,
        };
        _message = switch (status) {
          'ok' => null,
          'past' => _l(
            '알림 시각이 지났어요. 다른 열차를 선택해 주세요.',
            'That alert time has passed. Choose another train.',
            '通知時刻を過ぎています。別の列車を選択してください。',
          ),
          'exact' => _l(
            'Android 설정에서 ‘알람 및 리마인더’를 허용한 다음 다시 눌러 주세요.',
            'Allow Alarms & reminders in Android settings, then try again.',
            'Androidの「アラームとリマインダー」を許可してから再試行してください。',
          ),
          'channel' => _l(
            '하차 알림의 알림과 진동을 켠 다음 다시 눌러 주세요.',
            'Enable notifications and vibration for alighting alerts, then try again.',
            '降車通知とバイブレーションを有効にしてから再試行してください。',
          ),
          'notifications' => _l(
            '알림을 허용한 다음 다시 눌러 주세요.',
            'Allow notifications, then try again.',
            '通知を許可してから再試行してください。',
          ),
          _ => _l(
            '알림을 예약하지 못했어요.',
            'Could not schedule the alarm.',
            '通知を予約できませんでした。',
          ),
        };
      }
    } on PlatformException {
      if (mounted) {
        _message = _l(
          'Android 알림을 처리하지 못했어요.',
          'Android could not complete the alarm action.',
          'Androidで通知を設定できませんでした。',
        );
      }
    } on MissingPluginException {
      if (mounted) {
        _message = _l(
          '알림 기능에 연결하지 못했어요. 앱을 완전히 종료한 뒤 다시 열어 주세요.',
          'Could not connect to alerts. Close the app completely, then reopen it.',
          '通知機能に接続できませんでした。アプリを完全に終了してから開き直してください。',
        );
      }
    } finally {
      if (mounted) {
        await _refresh();
        if (mounted) setState(() => _working = false);
      }
    }
  }

  void _toast(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _resetSearch() {
    _from = null;
    _to = null;
    _selected = null;
    _departureAfter = null;
    _arriveBy = false;
    _editingId = null;
    _permission = null;
    _message = null;
    _loading = _loadTimetables();
  }

  void _newReservation({String? replacing}) => setState(() {
    _resetSearch();
    _editingId = replacing;
    _showReservation = false;
  });

  void _backToPreviousStep() {
    if (_selected != null) {
      setState(() => _selected = null);
    } else if (_showReservation) {
      setState(() => _showReservation = false);
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  String? _reservationWarning() => switch ((_interruption, _activeIssue)) {
    ('exact', _) => _l(
      '‘알람 및 리마인더’ 권한이 꺼져 기존 예약이 취소됐어요. 권한을 켠 뒤 다시 예약해 주세요.',
      'Turning off Alarms & reminders canceled the alert. Enable it and schedule again.',
      'アラームの権限がオフになり、予約が取り消されました。権限を有効にして再予約してください。',
    ),
    ('notifications' || 'channel', _) => _l(
      '알림 설정이 꺼져 예약한 알림을 받지 못했어요.',
      'The scheduled alert was missed because notification settings were off.',
      '通知設定がオフだったため、予約した通知を受け取れませんでした。',
    ),
    (_, 'notifications') => _l(
      '알림이 꺼져 있어 울리지 않아요. 예약 시각 전에 알림을 다시 켜 주세요.',
      'Notifications are off. Turn them back on before the scheduled time to receive this alert.',
      '通知がオフです。予約時刻までに通知をオンにしてください。',
    ),
    (_, 'channel') => _l(
      '하차 알림의 알림 또는 진동이 꺼져 있어 울리지 않아요.',
      'This alert will not go off while alighting notifications or vibration are off.',
      '降車通知またはバイブレーションがオフのため、通知されません。',
    ),
    _ => null,
  };

  String _line(String route) => switch (route) {
    'TWR.Rinkai' => _l('린카이선', 'Rinkai Line', 'りんかい線'),
    'TokyoMetro.Ginza' => _l('긴자선', 'Ginza Line', '銀座線'),
    'TokyoMetro.Marunouchi' => _l('마루노우치선', 'Marunouchi Line', '丸ノ内線'),
    'TokyoMetro.Hibiya' => _l('히비야선', 'Hibiya Line', '日比谷線'),
    'TokyoMetro.Tozai' => _l('도자이선', 'Tozai Line', '東西線'),
    'TokyoMetro.Chiyoda' => _l('지요다선', 'Chiyoda Line', '千代田線'),
    'TokyoMetro.Yurakucho' => _l('유라쿠초선', 'Yurakucho Line', '有楽町線'),
    'TokyoMetro.Namboku' => _l('난보쿠선', 'Namboku Line', '南北線'),
    'TokyoMetro.Fukutoshin' => _l('후쿠토신선', 'Fukutoshin Line', '副都心線'),
    'TokyoMetro.Hanzomon' => _l('한조몬선', 'Hanzomon Line', '半蔵門線'),
    'Nagoya.Higashiyama' => _l('히가시야마선', 'Higashiyama Line', '東山線'),
    'Toei.Shinjuku' => _l('신주쿠선', 'Shinjuku Line', '新宿線'),
    'Toei.Asakusa' => _l('아사쿠사선', 'Asakusa Line', '浅草線'),
    'Toei.Oedo' => _l('오에도선', 'Oedo Line', '大江戸線'),
    'Fukuoka.Airport' => _l('후쿠오카 공항선', 'Fukuoka Airport Line', '福岡市地下鉄空港線'),
    'Fukuoka.Hakozaki' => _l(
      '후쿠오카 하코자키선',
      'Fukuoka Hakozaki Line',
      '福岡市地下鉄箱崎線',
    ),
    'Fukuoka.Nanakuma' => _l(
      '후쿠오카 나나쿠마선',
      'Fukuoka Nanakuma Line',
      '福岡市地下鉄七隈線',
    ),
    _ => _l('미타선', 'Mita Line', '三田線'),
  };

  String _arrivalLabel(bool estimated) => estimated
      ? _l('추정 도착', 'Estimated arrival', '推定到着')
      : _l('도착 예정', 'Scheduled arrival', '到着予定');
  String _referenceLabel(MitaTimetable timetable) =>
      timetable.usesDepartureReference
      ? _l('도착역 발차', 'Departure at destination', '到着駅の発車')
      : _arrivalLabel(timetable.usesEstimatedArrivals);
  String get _nagoyaNotice => _l(
    '도착역 발차 시각 기준이에요. 실제 도착 전 알림은 보장되지 않아요.',
    'Based on departure at your destination. An alert before arrival is not guaranteed.',
    '到着駅の発車時刻が基準です。到着前の通知は保証されません。',
  );
  String get _fukuokaNotice => _l(
    '추정 도착 시각 2분 전에 알려드려요. 실제 도착 시각과 차이가 있을 수 있어요.',
    'Alerts are 2 minutes before estimated arrival. Actual arrival may differ.',
    '推定到着時刻の2分前に通知します。実際の到着時刻と異なる場合があります。',
  );

  String _timeOf(DateTime time, {bool seconds = false}) =>
      _jst(time, seconds: seconds).split(' ').last;

  String _leadLabel(int seconds) => seconds < 60
      ? _l('$seconds초', '$seconds sec', '$seconds秒')
      : seconds % 60 == 0
      ? _l('${seconds ~/ 60}분', '${seconds ~/ 60} min', '${seconds ~/ 60}分')
      : _l(
          '${seconds ~/ 60}분 ${seconds % 60}초',
          '${seconds ~/ 60} min ${seconds % 60} sec',
          '${seconds ~/ 60}分${seconds % 60}秒',
        );

  Future<void> _pickStation(
    ToeiAlertTimetables timetable,
    bool departure,
  ) async {
    final candidates = departure ? null : timetable.destinationsFrom(_from);
    final from = departure ? null : _from;
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => _TimerStationPicker(
          origin: from == null ? null : _station(timetable.station(from)),
          title: departure
              ? _l('출발역 검색', 'Find departure station', '出発駅を検索')
              : _l('도착역 검색', 'Find arrival station', '到着駅を検索'),
          lines: (s) => timetable.stationLines(s.code, from: from),
          lineName: _line,
          stations: timetable.stations
              .where((s) => candidates == null || candidates.contains(s.code))
              .toList(),
          label: _station,
          nameMode: widget.stationNameDisplayMode,
          supportedRoutes: departure ? timetable.routes.toList() : null,
        ),
      ),
    );
    if (!mounted || code == null) return;
    setState(() {
      if (departure) {
        _from = code;
        if (!timetable.destinationsFrom(code).contains(_to)) _to = null;
        if (widget.loadTimetables == null) {
          unawaited(_source.prefetchFrom(code));
        }
      } else {
        _to = code;
      }
      _loading = _loadTimetables();
    });
  }

  Widget _stationPanel(ToeiAlertTimetables timetable) => Material(
    color: AppColors.panel(context),
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: LayoutBuilder(
      builder: (context, constraints) {
        // Keep the compact horizontal picker on tablets and in landscape.
        final wide = constraints.maxWidth >= 580;
        final from = _stationField(timetable, departure: true, wide: wide);
        final to = _stationField(timetable, departure: false, wide: wide);
        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: from),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.accent(context),
                ),
                Expanded(child: to),
              ],
            ),
          );
        }
        return Column(
          children: [from, const Divider(indent: 36, endIndent: 16), to],
        );
      },
    ),
  );

  Widget _stationField(
    ToeiAlertTimetables timetable, {
    required bool departure,
    required bool wide,
  }) {
    final code = departure ? _from : _to;
    final theme = Theme.of(context);
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    final stackLabel =
        wide ||
        MediaQuery.textScalerOf(context).scale(14) > 17 ||
        Localizations.localeOf(context).languageCode == 'en' ||
        MediaQuery.sizeOf(context).width < 335;
    final label = Text(
      departure
          ? _l('출발역', 'Departure station', '出発駅')
          : _l('도착역', 'Arrival station', '到着駅'),
      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
    );
    final value = Text(
      code == null
          ? _l('역 이름 검색', 'Search stations', '駅名を検索')
          : _station(timetable.station(code)),
      style: theme.textTheme.titleMedium?.copyWith(
        fontSize: code == null ? 16 : 18,
        color: code == null ? muted : theme.colorScheme.onSurface,
        fontWeight: code == null ? FontWeight.w500 : FontWeight.w700,
      ),
    );
    return InkWell(
      key: ValueKey(departure ? 'mita-from' : 'mita-to'),
      onTap: () {
        if (!departure && _from == null) {
          _toast(
            _l(
              '출발역을 먼저 선택해 주세요',
              'Choose a departure station first',
              '先に出発駅を選択してください',
            ),
          );
          return;
        }
        _pickStation(timetable, departure);
      },
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (!wide)
            Positioned.fill(
              left: 21,
              child: Align(
                alignment: departure ? Alignment.bottomLeft : Alignment.topLeft,
                child: FractionallySizedBox(
                  heightFactor: .5,
                  child: Container(
                    width: 2,
                    color: accent.withValues(alpha: .45),
                  ),
                ),
              ),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      border: Border.all(color: accent, width: 3),
                      borderRadius: BorderRadius.circular(departure ? 6 : 2),
                      color: departure ? AppColors.panel(context) : accent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: stackLabel
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [label, const SizedBox(height: 3), value],
                          )
                        : Row(
                            children: [
                              label,
                              const SizedBox(width: 16),
                              Expanded(child: value),
                            ],
                          ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.expand_more_rounded, size: 21),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _departureControl() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        FilledButton.tonal(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            textStyle: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            backgroundColor: AppColors.softSurface(context),
            foregroundColor: AppColors.accent(context),
            shape: const StadiumBorder(),
          ),
          onPressed: _pickDepartureTime,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.schedule_rounded, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _departureAfter == null
                      ? (_arriveBy
                            ? _l('지금까지 도착', 'Arrive by now', '現在時刻までに到着')
                            : _l('지금 이후', 'From now', '現在時刻以降'))
                      : '${_arriveBy ? _l('도착 이전 · ', 'Arrive by · ', '到着まで · ') : ''}${_jst(_departureAfter!)} JST',
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more, size: 18),
            ],
          ),
        ),
        if (_departureAfter == null)
          Text(
            _l('일본 시간 · JST', 'Japan time · JST', '日本時間 · JST'),
            style: _supportStyle,
          ),
      ],
    ),
  );

  TextStyle? get _supportStyle =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
        fontSize: 13,
        color: AppColors.mutedText(context),
        height: 1.45,
      );

  Future<void> _pickDepartureTime() async {
    final clock = (_departureAfter ?? widget.now()).toUtc().add(_jstOffset);
    var date = DateTime(clock.year, clock.month, clock.day);
    var hour = clock.hour, minute = clock.minute;
    var basis = _arriveBy;
    final todayClock = widget.now().toUtc().add(_jstOffset);
    final today = DateTime.utc(
      todayClock.year,
      todayClock.month,
      todayClock.day,
    );
    final firstDate = DateTime.utc(clock.year - 1);
    final dateCount = DateTime.utc(clock.year + 2).difference(firstDate).inDays;
    final dateController = FixedExtentScrollController(
      initialItem: DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(firstDate).inDays,
    );
    final hourController = FixedExtentScrollController(initialItem: hour);
    final minuteController = FixedExtentScrollController(initialItem: minute);
    final result =
        await showModalBottomSheet<
          ({bool reset, DateTime? time, bool arriveBy})
        >(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          backgroundColor: AppColors.fieldSurface(context),
          constraints: const BoxConstraints(maxWidth: 560),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (sheetContext) => StatefulBuilder(
            builder: (context, update) {
              return SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _l('검색 시각', 'Search time', '検索時刻'),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: _l('닫기', 'Close', '閉じる'),
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      Text(
                        _l('일본 시간(JST) 기준', 'Japan time (JST)', '日本時間（JST）'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      _SearchTimeBasisSwitch(
                        arriveBy: basis,
                        departureLabel: _l('출발 이후', 'Depart after', '出発以降'),
                        arrivalLabel: (_from?.startsWith('NG-H-') ?? false)
                            ? _l(
                                '도착역 발차 이전',
                                'Destination departs by',
                                '到着駅の発車まで',
                              )
                            : _l('도착 이전', 'Arrive by', '到着まで'),
                        onChanged: (value) => update(() => basis = value),
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final dateWheel = _TimeWheel(
                            key: const ValueKey('departure-date'),
                            label: _l('날짜', 'Date', '日付'),
                            controller: dateController,
                            count: dateCount,
                            value: (index) {
                              final day = firstDate.add(Duration(days: index));
                              if (day == today) return _l('오늘', 'Today', '今日');
                              if (day == today.add(const Duration(days: 1))) {
                                return _l('내일', 'Tomorrow', '明日');
                              }
                              return '${day.year}/${day.month.toString().padLeft(2, '0')}/${day.day.toString().padLeft(2, '0')}';
                            },
                            onChanged: (index) => update(
                              () => date = firstDate.add(Duration(days: index)),
                            ),
                          );
                          final hourWheel = _TimeWheel(
                            key: const ValueKey('departure-hour'),
                            label: _l('시', 'Hour', '時'),
                            controller: hourController,
                            count: 24,
                            value: (v) => v.toString().padLeft(2, '0'),
                            onChanged: (v) => update(() => hour = v),
                          );
                          final minuteWheel = _TimeWheel(
                            key: const ValueKey('departure-minute'),
                            label: _l('분', 'Minute', '分'),
                            controller: minuteController,
                            count: 60,
                            value: (v) => v.toString().padLeft(2, '0'),
                            onChanged: (v) => update(() => minute = v),
                          );
                          if (MediaQuery.textScalerOf(context).scale(16) > 24) {
                            return Column(
                              children: [
                                dateWheel,
                                Row(
                                  children: [
                                    Expanded(child: hourWheel),
                                    const SizedBox(width: 12),
                                    Expanded(child: minuteWheel),
                                  ],
                                ),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(flex: 3, child: dateWheel),
                              const SizedBox(width: 8),
                              Expanded(child: hourWheel),
                              const SizedBox(width: 8),
                              Expanded(child: minuteWheel),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext, (
                          reset: true,
                          time: null,
                          arriveBy: basis,
                        )),
                        child: Text(
                          _l('현재 시각으로', 'Use current time', '現在時刻に戻す'),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, (
                          reset: false,
                          arriveBy: basis,
                          time: DateTime.utc(
                            date.year,
                            date.month,
                            date.day,
                            hour,
                            minute,
                          ).subtract(_jstOffset),
                        )),
                        child: Text(_l('적용', 'Apply', '適用')),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
    dateController.dispose();
    hourController.dispose();
    minuteController.dispose();
    if (!mounted || result == null) return;
    setState(() {
      _departureAfter = result.reset ? null : result.time;
      _arriveBy = result.arriveBy;
    });
  }

  List<Widget> _resultWidgets(ToeiAlertTimetables timetable) {
    final from = _from, to = _to;
    if (from == null || to == null) {
      final theme = Theme.of(context);
      return [
        Padding(
          key: const ValueKey('alert-route-hint'),
          padding: const EdgeInsets.fromLTRB(12, 56, 12, 32),
          child: Column(
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 208,
                  child: Column(
                    children: [
                      CustomPaint(
                        key: const ValueKey('alert-route-graphic'),
                        size: const Size(208, 44),
                        painter: _RouteHintPainter(
                          color: Color.lerp(
                            AppColors.accent(context),
                            Theme.of(context).scaffoldBackgroundColor,
                            .2,
                          )!,
                          surface: Theme.of(context).scaffoldBackgroundColor,
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              _l('출발', 'Departure', '出発'),
                              textAlign: TextAlign.left,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: Text(
                              _l('도착', 'Arrival', '到着'),
                              textAlign: TextAlign.right,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _l(
                  '이동할 구간을 선택해 주세요',
                  'Choose your travel route',
                  '乗車区間を選択してください',
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _l(
                  '선택한 구간의 열차가 여기에 표시돼요.',
                  'Trains for your route will appear here.',
                  '選択した区間の列車がここに表示されます。',
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    final result = timetable.search(
      fromCode: from,
      toCode: to,
      notBefore: _departureAfter ?? widget.now(),
      limit: 10,
      arriveBy: _arriveBy,
      earliestDeparture: _arriveBy ? widget.now() : null,
    );
    final notice = switch (result.status) {
      MitaSearchStatus.outsideFeed => _l(
        '이 날짜는 시간표 제공 범위 밖이에요.',
        'This date is outside the timetable period.',
        '時刻表の提供期間外です。',
      ),
      MitaSearchStatus.unverifiedDate => _l(
        '이 날짜의 임시 시간표는 아직 확인하지 않았어요.',
        'The special timetable for this date has not been verified.',
        'この日の臨時ダイヤは未確認です。',
      ),
      MitaSearchStatus.available =>
        result.journeys.isEmpty
            ? (_arriveBy
                  ? _l(
                      '선택한 시각까지 도착하는 열차가 없어요.',
                      'No upcoming trains arrive by the selected time.',
                      '指定時刻までに到着する列車はありません。',
                    )
                  : _l(
                      '선택한 시각 이후에 도착역에 정차하는 열차가 없어요.',
                      'No trains stop at the arrival station after the selected time.',
                      '指定時刻以降に到着駅へ停車する列車はありません。',
                    ))
            : null,
    };
    final departureLabel = _l('출발', 'Departure', '出発');
    final referenceLabel =
        result.journeys.any((j) => j.timetable.usesDepartureReference)
        ? _l('도착역 발차', 'Departure at destination', '到着駅の発車')
        : result.journeys.any((j) => j.timetable.usesEstimatedArrivals)
        ? _arrivalLabel(true)
        : _l('도착 예정', 'Arrival', '到着予定');
    return [
      const SizedBox(height: 12),
      if (_from?.startsWith('NG-H-') ?? false) ...[
        Text(_nagoyaNotice, style: _supportStyle),
        const SizedBox(height: 8),
      ],
      if (result.journeys.any((j) => j.timetable.usesEstimatedArrivals)) ...[
        Text(_fukuokaNotice, style: _supportStyle),
        const SizedBox(height: 8),
      ],
      if (notice != null)
        Text(notice)
      else ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              _l('열차 선택', 'Choose a train', '列車を選択'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              _jst(
                _arriveBy
                    ? result.journeys.first.trip.arrivalUtc
                    : result.journeys.first.trip.departureUtc,
              ).split(' ').first,
              style: _supportStyle,
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // Use the same widths for the headings and every train.
            final scale = MediaQuery.textScalerOf(context).scale(22) / 22;
            final compact =
                constraints.maxWidth < 316 * scale ||
                Localizations.localeOf(context).languageCode == 'en';
            final heading = _supportStyle?.copyWith(
              fontWeight: FontWeight.w600,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 7, 44, 7),
                  decoration: BoxDecoration(
                    color: AppColors.panel(context),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: _trainColumns(
                    departure: Text(departureLabel, style: heading),
                    arrival: Text(referenceLabel, style: heading),
                    compact: compact,
                    header: true,
                    service: Text(
                      _l('노선 · 행선지', 'Line · destination', '路線・行先'),
                      style: heading,
                    ),
                  ),
                ),
                for (final (index, selection) in result.journeys.indexed) ...[
                  if (index != 0) const Divider(),
                  _trainTile(selection, compact),
                ],
              ],
            );
          },
        ),
      ],
    ];
  }

  Widget _trainColumns({
    required Widget departure,
    required Widget arrival,
    required Widget service,
    required bool compact,
    bool header = false,
  }) {
    final times = Row(
      children: [
        Expanded(child: departure),
        SizedBox(
          width: 24,
          child: header
              ? null
              : Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.mutedText(context),
                  size: 17,
                ),
        ),
        Expanded(child: arrival),
      ],
    );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          times,
          if (!header) ...[const SizedBox(height: 3), service],
        ],
      );
    }
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(22) * 6 + 24,
          child: times,
        ),
        const SizedBox(width: 12),
        Expanded(child: service),
      ],
    );
  }

  Widget _lineBadge(String route) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      border: Border.all(
        color: route == 'TokyoMetro.Ginza'
            ? const Color(0xFFF7981E)
            : AppColors.accent(context),
        width: 3.5,
      ),
      shape: BoxShape.circle,
    ),
  );

  Widget _trainTile(ToeiAlertJourney selection, bool compact) {
    final (timetable: timetable, trip: journey) = selection;
    final line = _line(timetable.route);
    final headsign = _headsign(timetable, journey.headsignJapanese);
    final crossingMidnight =
        _jst(journey.departureUtc).split(' ').first !=
        _jst(journey.arrivalUtc).split(' ').first;
    return ListTile(
      minTileHeight: 62,
      minVerticalPadding: 8,
      horizontalTitleGap: 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      key: ValueKey(
        'train-${journey.tripId}-${journey.serviceDateJst}-${journey.departureUtc.millisecondsSinceEpoch}',
      ),
      title: _trainColumns(
        compact: compact,
        departure: _resultTime(
          journey.departureUtc,
          _l('출발', 'Departure', '出発'),
          day: crossingMidnight && _arriveBy
              ? _l('전날', 'Previous day', '前日')
              : null,
        ),
        arrival: _resultTime(
          journey.arrivalUtc,
          _referenceLabel(timetable),
          day: crossingMidnight && !_arriveBy
              ? _l('다음 날', 'Next day', '翌日')
              : null,
        ),
        service: compact
            ? Row(
                children: [
                  _lineBadge(timetable.route),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('$line · $headsign', style: _supportStyle),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _lineBadge(timetable.route),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          line,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _l('$headsign행', headsign, '$headsign行'),
                    style: _supportStyle,
                  ),
                ],
              ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 20,
        color: AppColors.mutedText(context),
      ),
      onTap: _working
          ? null
          : () => setState(() {
              _leadSeconds = 120;
              _selected = selection;
            }),
    );
  }

  Widget _resultTime(DateTime time, String label, {String? day}) => Semantics(
    label: '$label ${_timeOf(time)}${day == null ? '' : ' · $day'}',
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _timeOf(time),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -.4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (day != null) Text(day, style: _supportStyle),
      ],
    ),
  );

  Widget _booking(ToeiAlertTimetables timetable, ToeiAlertJourney selection) {
    final trip = selection.trip;
    final estimated = selection.timetable.usesEstimatedArrivals;
    final departureReference = selection.timetable.usesDepartureReference;
    final conservative = selection.timetable.requiresConservativeLead;
    final from = _station(timetable.station(_from!));
    final to = _station(timetable.station(_to!));
    final at = trip.arrivalUtc.subtract(Duration(seconds: _leadSeconds));
    final canSchedule = selection.timetable.canSchedule(
      trip,
      leadSeconds: _leadSeconds,
      now: widget.now(),
    );
    final theme = Theme.of(context);
    final accent = AppColors.accent(context);
    final date = _jst(trip.departureUtc).split(' ').first;
    final endDate = _jst(trip.arrivalUtc).split(' ').first;
    final headsign = _headsign(selection.timetable, trip.headsignJapanese);
    final dateLabel = date == endDate
        ? '$date · ${_l('일본 시간', 'Japan time', '日本時間')} (JST)'
        : '$date → $endDate JST';
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutters, 12, _gutters, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: AppColors.panel(context),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            _lineBadge(selection.timetable.route),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Wrap(
                                spacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    _line(selection.timetable.route),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    _l(
                                      '· $headsign행',
                                      '· To $headsign',
                                      '· $headsign行',
                                    ),
                                    style: _supportStyle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * .36,
                        ),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            foregroundColor: accent,
                          ),
                          onPressed: () => setState(() => _selected = null),
                          child: Text(_l('열차 변경', 'Change train', '列車を変更')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stack =
                          constraints.maxWidth <
                          MediaQuery.textScalerOf(context).scale(28) * 8;
                      final origin = _bookingStop(
                        from,
                        trip.departureUtc,
                        _l('출발', 'Departure', '出発'),
                      );
                      final destination = _bookingStop(
                        to,
                        trip.arrivalUtc,
                        _referenceLabel(selection.timetable),
                        alignRight: !stack,
                      );
                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            origin,
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Icon(
                                Icons.arrow_downward_rounded,
                                color: accent,
                              ),
                            ),
                            destination,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: origin),
                          SizedBox(
                            width: 52,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle_outlined,
                                  color: accent,
                                  size: 10,
                                ),
                                Expanded(
                                  child: Divider(thickness: 2, color: accent),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: accent,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: destination),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    dateLabel,
                    textAlign: TextAlign.center,
                    style: _supportStyle,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            departureReference
                ? _l(
                    '도착역 발차 시각 기준',
                    'Before departure at destination',
                    '到着駅の発車時刻が基準',
                  )
                : estimated
                ? _l(
                    '추정 도착 2분 전',
                    '2 minutes before estimated arrival',
                    '推定到着の2分前',
                  )
                : _l('도착 예정 시각 기준', 'Before scheduled arrival', '到着予定時刻の前'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (departureReference || estimated) ...[
            const SizedBox(height: 6),
            Text(
              departureReference ? _nagoyaNotice : _fukuokaNotice,
              key: const ValueKey('timer-timing-notice'),
              style: _supportStyle,
            ),
          ],
          const SizedBox(height: 14),
          _leadChoices(selection.timetable.allowedLeadSeconds),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.softSurface(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 19,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _l('알림 시각', 'Alert time', '通知時刻'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        '${_timeOf(at, seconds: true)} JST',
                        key: const ValueKey('alert-preview'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.mutedText(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _l(
                          '시간표를 기준으로 기기 알림을 예약해요.\n실시간 지연·운휴는 반영하지 않아요.',
                          'This device alert uses the timetable. Live delays and cancellations are not included.',
                          '時刻表をもとに端末に通知を予約します。リアルタイムの遅延・運休は反映されません。',
                        ),
                        style: _supportStyle?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('schedule-reservation'),
            onPressed: _working || !canSchedule
                ? null
                : () => _alarm(
                    at: at,
                    closeBookingOnSuccess: true,
                    body:
                        '$from → $to\n${_line(selection.timetable.route)} · ${_timeOf(trip.departureUtc)} → ${departureReference || estimated ? '${_referenceLabel(selection.timetable)} ' : ''}${_jst(trip.arrivalUtc)} JST',
                  ),
            icon: const Icon(Icons.notifications_outlined),
            label: Text(
              _editingId == null
                  ? _l('알림 예약', 'Schedule alert', '通知を予約')
                  : _l('예약 변경', 'Replace alert', '予約を変更'),
            ),
          ),
          if (!at.isAfter(widget.now()))
            Text(
              _l(
                '알림 시각이 지났어요. 시간을 바꿔 주세요.',
                'That alert time has passed. Choose another time.',
                '通知時刻を過ぎています。別の時刻を選んでください。',
              ),
            ),
          if (conservative && at.isBefore(trip.departureUtc))
            Text(
              _l(
                '${_leadLabel(_leadSeconds)} 전 알림이 출발 전이 되어 예약할 수 없어요. 더 긴 구간을 선택해 주세요.',
                'The ${_leadLabel(_leadSeconds)} alert would occur before departure. Choose a longer journey.',
                '${_leadLabel(_leadSeconds)}前の通知が出発前になるため予約できません。より長い区間を選んでください。',
              ),
            ),
        ],
      ),
    );
  }

  Widget _bookingStop(
    String name,
    DateTime instant,
    String label, {
    bool alignRight = false,
  }) {
    final theme = Theme.of(context);
    final align = alignRight ? TextAlign.end : TextAlign.start;
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          textAlign: align,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _timeOf(instant),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, textAlign: align, style: _supportStyle),
      ],
    );
  }

  Widget _leadChoices(List<int> leads) => LayoutBuilder(
    builder: (context, constraints) {
      // Seconds and minutes form separate rows. Keep their order and labels
      // when a long translation or a large type scale needs extra lines.
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final groups = [
        leads.where((s) => s < 60).toList(),
        leads.where((s) => s >= 60).toList(),
      ].where((group) => group.isNotEmpty);
      final accent = AppColors.accent(context);
      final colors = Theme.of(context).colorScheme;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final group in groups)
            for (final seconds in group)
              SizedBox(
                width:
                    constraints.maxWidth <
                        (group.any((s) => s % 60 != 0 && s > 60) ? 130 : 92) *
                            group.length *
                            scale
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 8 * (group.length - 1)) /
                          group.length,
                child: Semantics(
                  selected: seconds == _leadSeconds,
                  inMutuallyExclusiveGroup: true,
                  child: OutlinedButton(
                    key: ValueKey('lead-$seconds'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 56),
                      foregroundColor: _leadSeconds == seconds
                          ? accent
                          : colors.onSurface,
                      backgroundColor: _leadSeconds == seconds
                          ? AppColors.softSurface(context)
                          : Colors.transparent,
                      side: BorderSide(
                        width: _leadSeconds == seconds ? 2 : 1,
                        color: _leadSeconds == seconds
                            ? accent
                            : colors.outline,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: _working
                        ? null
                        : () => setState(() => _leadSeconds = seconds),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _leadSeconds == seconds
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 19,
                          color: _leadSeconds == seconds
                              ? accent
                              : colors.outline,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _leadLabel(seconds),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _leadSeconds == seconds
                                      ? accent
                                      : colors.onSurface,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      );
    },
  );

  Widget _reservationAction() {
    const key = ValueKey('open-reservations');
    final label = _l('예약 내역', 'Reservations', '予約一覧');
    void open() => setState(() => _showReservation = true);
    if (MediaQuery.sizeOf(context).width < 350 ||
        MediaQuery.textScalerOf(context).scale(14) > 16 ||
        Localizations.localeOf(context).languageCode == 'en') {
      return IconButton(
        key: key,
        tooltip: label,
        onPressed: open,
        icon: const Icon(Icons.event_note_outlined),
      );
    }
    return TextButton(
      key: key,
      onPressed: open,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        textStyle: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  Widget _reservationView(Map<String, Object?> active) {
    final theme = Theme.of(context);
    final time = DateTime.fromMillisecondsSinceEpoch(active['at'] as int);
    final body = active['body'] as String;
    final parts = body.split('\n');
    final detail = RegExp(
      r'^(.+) · (\d{2}:\d{2}) → (.*?)(\d{4}-\d{2}-\d{2} \d{2}:\d{2}) JST$',
    ).firstMatch(parts.skip(1).join('\n'));
    final referenceTime = detail == null
        ? null
        : DateTime.tryParse('${detail[4]!.replaceFirst(' ', 'T')}+09:00');
    final structured = referenceTime != null;
    final today = _jst(widget.now()).split(' ').first;
    final alertDate = _jst(time).split(' ').first;
    final referenceDate = referenceTime == null
        ? null
        : _jst(referenceTime).split(' ').first;
    final referenceLabel = (detail?[3] ?? '').trim();
    final seconds = referenceTime?.difference(time).inSeconds;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.mutedText(context),
      fontSize: 13,
      height: 1.45,
    );

    final route = Text(
      structured ? parts.first : body,
      key: ValueKey('reservation-route-${active['id']}'),
      style: theme.textTheme.titleSmall?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
    final status = Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          _activeIssue == null
              ? Icons.check_circle_outline_rounded
              : Icons.notifications_off_outlined,
          size: 15,
          color: _activeIssue == null
              ? AppColors.accent(context)
              : theme.colorScheme.error,
        ),
        Text(
          _activeIssue == null
              ? _l('예약됨', 'Scheduled', '予約済み')
              : _l('알림 차단됨', 'Alert blocked', '通知が無効'),
          style: muted?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _activeIssue == null
                ? AppColors.accent(context)
                : theme.colorScheme.error,
          ),
        ),
      ],
    );
    final alarm = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          children: [
            Text(_l('알림', 'Alert', '通知'), style: muted?.copyWith(fontSize: 12)),
            Text(
              _timeOf(time, seconds: true),
              key: ValueKey('reservation-time-${active['id']}'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 19,
                color: AppColors.accent(context),
                fontFeatures: const [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (alertDate != today) Text(alertDate, style: muted),
      ],
    );
    final lead = structured && seconds != null && seconds > 0
        ? Text(
            _l(
              '${_leadLabel(seconds)} 전 알림',
              'Notify ${_leadLabel(seconds)} before',
              '${_leadLabel(seconds)}前に通知',
            ),
            key: ValueKey('reservation-lead-${active['id']}'),
            style: muted,
          )
        : null;
    final actions = Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      children: [
        TextButton(
          key: const ValueKey('edit-reservation'),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
          ),
          onPressed: _working
              ? null
              : () => _newReservation(replacing: active['id'] as String),
          child: Text(_l('변경', 'Change', '変更')),
        ),
        TextButton(
          key: const ValueKey('cancel-reservation'),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: AppColors.mutedText(context),
            textStyle: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
          ),
          onPressed: _working
              ? null
              : () => _alarm(cancelId: active['id'] as String),
          child: Text(_l('취소', 'Cancel', '取消')),
        ),
      ],
    );
    return Padding(
      key: ValueKey('reservation-${active['id']}'),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(14) > 19) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    route,
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: alarm,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: route),
                  const SizedBox(width: 12),
                  alarm,
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Wrap(
            key: ValueKey('reservation-meta-${active['id']}'),
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (structured) Text(detail![1]!, style: muted),
              status,
            ],
          ),
          if (structured) ...[
            const SizedBox(height: 8),
            Text(
              '${_l('출발', 'Departure', '出発')} ${detail![2]} · '
              '${referenceLabel.isEmpty ? _arrivalLabel(false) : referenceLabel} '
              '${referenceDate != alertDate ? '$referenceDate ' : ''}'
              '${_timeOf(referenceTime)}',
              style: muted,
            ),
          ],
          const SizedBox(height: 2),
          LayoutBuilder(
            builder: (context, constraints) {
              if (lead == null) {
                return Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actions,
                );
              }
              if (constraints.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(14) > 19) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    lead,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: actions,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: lead),
                  const SizedBox(width: 8),
                  actions,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final permission = _activeIssue ?? _permission;
    final reservationWarning = _reservationWarning();
    return PopScope(
      canPop: _selected == null && !_showReservation,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && (_selected != null || _showReservation)) {
          _backToPreviousStep();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _backToPreviousStep),
          titleSpacing: 0,
          title: Text(
            _selected != null
                ? _l('알림 시점 설정', 'Alert timing', '通知時刻の設定')
                : _showReservation
                ? _l('예약 내역', 'Reservations', '予約一覧')
                : _l('하차 알림', 'Alighting alert', '降車通知'),
          ),
          actions: [
            if (!_showReservation && _selected == null) _reservationAction(),
            if (_selected == null)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: _DirectTrainHelp(),
              ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            key: PageStorageKey(
              _selected != null
                  ? 'alert-booking'
                  : _showReservation
                  ? 'alert-reservations'
                  : 'alert-search',
            ),
            padding: EdgeInsets.symmetric(vertical: _selected == null ? 12 : 0),
            children: [
              if (_showReservation && _selected == null) ...[
                if (_reservations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _l(
                        '예약한 알림이 없어요.',
                        'No alerts scheduled.',
                        '予約した通知はありません。',
                      ),
                    ),
                  ),
                if (_reservations.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _gutters,
                      8,
                      _gutters,
                      12,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${_l('오늘', 'Today', '今日')} · ${_jst(widget.now()).split(' ').first}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          _l(
                            '예약 ${_reservations.length}개',
                            '${_reservations.length} reservations',
                            '予約${_reservations.length}件',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _gutters),
                    child: Material(
                      key: const ValueKey('reservation-list-surface'),
                      color: AppColors.panel(context),
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            for (var i = 0; i < _reservations.length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: 1,
                                  color: AppColors.outline(context),
                                ),
                              _reservationView(_reservations[i]),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gutters),
                  child: OutlinedButton.icon(
                    key: const ValueKey('add-reservation'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.softSurface(context),
                      foregroundColor: AppColors.accent(context),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _working ? null : () => _newReservation(),
                    icon: const Icon(Icons.add),
                    label: Text(_l('알림 예약 추가', 'Add alert', '通知予約を追加')),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_gutters, 16, _gutters, 4),
                  child: Text(
                    _l(
                      '일본 시간(JST) 기준\n실시간 지연·운휴는 반영하지 않아요.',
                      'Japan time (JST)\nLive delays and cancellations are not included.',
                      '日本時間（JST）基準\nリアルタイムの遅延・運休は反映されません。',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText(context),
                      height: 1.8,
                    ),
                  ),
                ),
              ],
              if ((reservationWarning ?? _message) case final message?)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _gutters,
                    vertical: 8,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              if (permission != null)
                TextButton(
                  onPressed: _working
                      ? null
                      : () => _alarm(openPermission: permission),
                  child: Text(
                    _l('알림 권한 설정', 'Manage alarm permissions', '通知の権限設定'),
                  ),
                ),
              if (_working) const LinearProgressIndicator(),
              if (!_showReservation || _selected != null)
                FutureBuilder<ToeiAlertTimetables>(
                  future: _loading,
                  builder: (context, snapshot) {
                    final timetable = _catalog;
                    final hasPair = _from != null && _to != null;
                    final pending =
                        hasPair &&
                        snapshot.connectionState != ConnectionState.done;
                    if (_selected case final trip?) {
                      return _booking(timetable, trip);
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _gutters),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasPair &&
                              !pending &&
                              !snapshot.hasError &&
                              (snapshot.data?.unavailableRoutes.isNotEmpty ??
                                  false))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                _l(
                                  '일부 노선의 시간표를 준비하지 못했어요. 불러온 노선의 열차만 표시해요.',
                                  'Some timetables are unavailable. Only loaded lines are shown.',
                                  '一部の時刻表を読み込めませんでした。読み込めた路線のみ表示します。',
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          _stationPanel(timetable),
                          _departureControl(),
                          const Divider(),
                          if (pending)
                            Padding(
                              key: const ValueKey('selected-timetable-loading'),
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 4,
                              ),
                              child: Semantics(
                                liveRegion: true,
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _l(
                                          '선택한 구간의 시간표를 준비하고 있어요.',
                                          'Preparing timetables for your route.',
                                          '選択した区間の時刻表を準備しています。',
                                        ),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (snapshot.connectionState ==
                                  ConnectionState.done &&
                              snapshot.hasError)
                            TextButton(
                              key: const ValueKey('retry-selected-timetable'),
                              onPressed: () =>
                                  setState(() => _loading = _loadTimetables()),
                              child: Text(
                                _l(
                                  '시간표를 불러오지 못했어요. 다시 시도',
                                  'Could not load the timetable. Retry',
                                  '時刻表を読み込めませんでした。再試行',
                                ),
                              ),
                            )
                          else
                            ..._resultWidgets(
                              hasPair ? snapshot.data ?? timetable : timetable,
                            ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteHintPainter extends CustomPainter {
  const _RouteHintPainter({required this.color, required this.surface});
  final Color color, surface;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 208, size.height / 44);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = surface;
    canvas.drawLine(
      const Offset(14, 28),
      const Offset(194, 28),
      Paint()
        ..color = color.withValues(alpha: .45)
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(const Offset(14, 28), 7, fill);
    canvas.drawCircle(const Offset(14, 28), 7, stroke);
    final pin = Path()
      ..moveTo(194, 30)
      ..cubicTo(190, 24, 182, 18, 182, 11)
      ..cubicTo(182, -4, 206, -4, 206, 11)
      ..cubicTo(206, 18, 198, 24, 194, 30)
      ..close();
    canvas.drawPath(pin, Paint()..color = color);
    canvas.drawCircle(const Offset(194, 10), 4.5, fill);
    // Linked metro cars, doors and small bogies distinguish rail from a bus.
    // Decorative static motif, not a live-position indicator.
    for (final rect in [
      const Rect.fromLTWH(87, 10, 22, 16),
      const Rect.fromLTWH(112, 10, 25, 16),
    ]) {
      final car = RRect.fromRectAndRadius(rect, const Radius.circular(2));
      canvas.drawRRect(car, fill);
      canvas.drawRRect(car, Paint()..color = color.withValues(alpha: .09));
      canvas.drawRRect(car, stroke);
    }
    canvas.drawLine(const Offset(109, 19), const Offset(112, 19), stroke);
    final detail = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (final x in [91.0, 102.0, 116.0, 127.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 13, 4, 5),
          const Radius.circular(.7),
        ),
        detail,
      );
    }
    for (final x in [97.0, 122.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 13, 3, 11), detail);
    }
    // A narrow cab window at the right-hand end, without a bus-like hood.
    canvas.drawLine(const Offset(134, 13), const Offset(134, 18), detail);
    for (final x in [91.0, 102.0, 116.0, 130.0]) {
      canvas.drawLine(Offset(x, 28), Offset(x + 3, 28), stroke);
    }
    canvas.drawLine(const Offset(76, 16), const Offset(82, 16), stroke);
    canvas.drawLine(const Offset(72, 21), const Offset(81, 21), stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RouteHintPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.surface != surface;
}

class _SearchTimeBasisSwitch extends StatelessWidget {
  const _SearchTimeBasisSwitch({
    required this.arriveBy,
    required this.departureLabel,
    required this.arrivalLabel,
    required this.onChanged,
  });
  final bool arriveBy;
  final String departureLabel, arrivalLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedColor = theme.colorScheme.secondaryContainer;
    return Material(
      key: const ValueKey('search-basis-track'),
      color: Color.lerp(AppColors.fieldSurface(context), selectedColor, .35),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                key: const ValueKey('search-basis-indicator'),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: arriveBy
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: .5,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selectedColor,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final arrival in [false, true])
                  Expanded(
                    child: Semantics(
                      selected: arriveBy == arrival,
                      button: true,
                      child: InkWell(
                        key: ValueKey(
                          arrival
                              ? 'search-basis-arrival'
                              : 'search-basis-departure',
                        ),
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => onChanged(arrival),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (arriveBy == arrival) ...[
                                  Icon(
                                    Icons.check,
                                    size: 16,
                                    color:
                                        theme.colorScheme.onSecondaryContainer,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    arrival ? arrivalLabel : departureLabel,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: arriveBy == arrival
                                          ? theme
                                                .colorScheme
                                                .onSecondaryContainer
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeWheel extends StatelessWidget {
  const _TimeWheel({
    super.key,
    required this.label,
    required this.controller,
    required this.count,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final FixedExtentScrollController controller;
  final int count;
  final String Function(int) value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extent = MediaQuery.textScalerOf(context).scale(16) + 24;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        SizedBox(
          height: extent * 3,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: extent,
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              ListWheelScrollView.useDelegate(
                controller: controller,
                itemExtent: extent,
                physics: const FixedExtentScrollPhysics(),
                diameterRatio: 2.5,
                perspective: .002,
                overAndUnderCenterOpacity: .45,
                onSelectedItemChanged: onChanged,
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: count,
                  builder: (context, index) => Center(
                    child: Text(
                      value(index),
                      maxLines: 1,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const _names = [
  ('메구로', 'Meguro'),
  ('시로카네다이', 'Shirokanedai'),
  ('시로카네타카나와', 'Shirokane-takanawa'),
  ('미타', 'Mita'),
  ('시바코엔', 'Shibakoen'),
  ('오나리몬', 'Onarimon'),
  ('우치사이와이초', 'Uchisaiwaicho'),
  ('히비야', 'Hibiya'),
  ('오테마치', 'Otemachi'),
  ('진보초', 'Jimbocho'),
  ('스이도바시', 'Suidobashi'),
  ('가스가', 'Kasuga'),
  ('하쿠산', 'Hakusan'),
  ('센고쿠', 'Sengoku'),
  ('스가모', 'Sugamo'),
  ('니시스가모', 'Nishi-sugamo'),
  ('신이타바시', 'Shin-itabashi'),
  ('이타바시쿠야쿠쇼마에', 'Itabashi-kuyakushomae'),
  ('이타바시혼초', 'Itabashihoncho'),
  ('모토하스누마', 'Motohasunuma'),
  ('시무라사카우에', 'Shimura-sakaue'),
  ('시무라산초메', 'Shimura-sanchome'),
  ('하스네', 'Hasune'),
  ('니시다이', 'Nishidai'),
  ('다카시마다이라', 'Takashimadaira'),
  ('신타카시마다이라', 'Shin-takashimadaira'),
  ('니시타카시마다이라', 'Nishi-takashimadaira'),
];

const _shinjukuNames = [
  ('신주쿠', 'Shinjuku'),
  ('신주쿠산초메', 'Shinjuku-sanchome'),
  ('아케보노바시', 'Akebonobashi'),
  ('이치가야', 'Ichigaya'),
  ('구단시타', 'Kudanshita'),
  ('진보초', 'Jimbocho'),
  ('오가와마치', 'Ogawamachi'),
  ('이와모토초', 'Iwamotocho'),
  ('바쿠로요코야마', 'Bakuro-yokoyama'),
  ('하마초', 'Hamacho'),
  ('모리시타', 'Morishita'),
  ('기쿠카와', 'Kikukawa'),
  ('스미요시', 'Sumiyoshi'),
  ('니시오지마', 'Nishi-ojima'),
  ('오지마', 'Ojima'),
  ('히가시오지마', 'Higashi-ojima'),
  ('후나보리', 'Funabori'),
  ('이치노에', 'Ichinoe'),
  ('미즈에', 'Mizue'),
  ('시노자키', 'Shinozaki'),
  ('모토야와타', 'Motoyawata'),
];

const _asakusaNames = [
  ('니시마고메', 'Nishi-magome'),
  ('마고메', 'Magome'),
  ('나카노부', 'Nakanobu'),
  ('도고시', 'Togoshi'),
  ('고탄다', 'Gotanda'),
  ('다카나와다이', 'Takanawadai'),
  ('센가쿠지', 'Sengakuji'),
  ('미타', 'Mita'),
  ('다이몬', 'Daimon'),
  ('신바시', 'Shimbashi'),
  ('히가시긴자', 'Higashi-ginza'),
  ('다카라초', 'Takaracho'),
  ('니혼바시', 'Nihombashi'),
  ('닌교초', 'Ningyocho'),
  ('히가시니혼바시', 'Higashi-nihombashi'),
  ('아사쿠사바시', 'Asakusabashi'),
  ('구라마에', 'Kuramae'),
  ('아사쿠사', 'Asakusa'),
  ('혼조아즈마바시', 'Honjo-azumabashi'),
  ('오시아게', 'Oshiage'),
];

const _oedoNames = [
  ('신주쿠니시구치', 'Shinjuku-nishiguchi'),
  ('히가시신주쿠', 'Higashi-shinjuku'),
  ('와카마쓰카와다', 'Wakamatsu-kawada'),
  ('우시고메야나기초', 'Ushigome-yanagicho'),
  ('우시고메카구라자카', 'Ushigome-kagurazaka'),
  ('이다바시', 'Iidabashi'),
  ('가스가', 'Kasuga'),
  ('혼고산초메', 'Hongo-sanchome'),
  ('우에노오카치마치', 'Ueno-okachimachi'),
  ('신오카치마치', 'Shin-okachimachi'),
  ('구라마에', 'Kuramae'),
  ('료고쿠', 'Ryogoku'),
  ('모리시타', 'Morishita'),
  ('기요스미시라카와', 'Kiyosumi-shirakawa'),
  ('몬젠나카초', 'Monzen-nakacho'),
  ('쓰키시마', 'Tsukishima'),
  ('가치도키', 'Kachidoki'),
  ('쓰키지시조', 'Tsukijishijo'),
  ('시오도메', 'Shiodome'),
  ('다이몬', 'Daimon'),
  ('아카바네바시', 'Akabanebashi'),
  ('아자부주반', 'Azabu-juban'),
  ('롯폰기', 'Roppongi'),
  ('아오야마잇초메', 'Aoyama-itchome'),
  ('고쿠리쓰쿄기조', 'Kokuritsu-kyogijo'),
  ('요요기', 'Yoyogi'),
  ('신주쿠', 'Shinjuku'),
  ('도초마에', 'Tochomae'),
  ('니시신주쿠고초메', 'Nishi-shinjuku-gochome'),
  ('나카노사카우에', 'Nakano-sakaue'),
  ('히가시나카노', 'Higashi-nakano'),
  ('나카이', 'Nakai'),
  ('오치아이미나미나가사키', 'Ochiai-minami-nagasaki'),
  ('신에고타', 'Shin-egota'),
  ('네리마', 'Nerima'),
  ('도시마엔', 'Toshimaen'),
  ('네리마카스가초', 'Nerima-kasugacho'),
  ('히카리가오카', 'Hikarigaoka'),
];

const _fukuokaAirportNames = [
  ('메이노하마', 'Meinohama'),
  ('무로미', 'Muromi'),
  ('후지사키', 'Fujisaki'),
  ('니시진', 'Nishijin'),
  ('도진마치', 'Tojinmachi'),
  ('오호리코엔', 'Ohorikoen'),
  ('아카사카', 'Akasaka'),
  ('텐진', 'Tenjin'),
  ('나카스카와바타', 'Nakasu-Kawabata'),
  ('기온', 'Gion'),
  ('하카타', 'Hakata'),
  ('히가시히에', 'Higashi-Hie'),
  ('후쿠오카공항', 'Fukuoka Airport'),
];
const _fukuokaHakozakiNames = [
  ('나카스카와바타', 'Nakasu-Kawabata'),
  ('고후쿠마치', 'Gofukumachi'),
  ('치요켄초구치', 'Chiyo-Kenchoguchi'),
  ('마이다시큐다이뵤인마에', 'Maidashi-Kyudai-byoin-mae'),
  ('하코자키미야마에', 'Hakozaki-Miyamae'),
  ('하코자키큐다이마에', 'Hakozaki-Kyudai-mae'),
  ('가이즈카', 'Kaizuka'),
];
const _fukuokaNanakumaNames = [
  ('하시모토', 'Hashimoto'),
  ('지로마루', 'Jiro-maru'),
  ('가모', 'Kamo'),
  ('노케', 'Noke'),
  ('우메바야시', 'Umebayashi'),
  ('후쿠다이마에', 'Fukudaimae'),
  ('나나쿠마', 'Nanakuma'),
  ('가나야마', 'Kanayama'),
  ('차야마', 'Chayama'),
  ('베후', 'Befu'),
  ('롯폰마쓰', 'Ropponmatsu'),
  ('사쿠라자카', 'Sakurazaka'),
  ('야쿠인오도리', 'Yakuin-odori'),
  ('야쿠인', 'Yakuin'),
  ('와타나베도리', 'Watanabe-dori'),
  ('텐진미나미', 'Tenjin-minami'),
  ('쿠시다진자마에', 'Kushida Shrine'),
  ('하카타', 'Hakata'),
];

const _nagoyaHigashiyamaNames = [
  ('다카바타', 'Takabata'),
  ('핫타', 'Hatta'),
  ('이와쓰카', 'Iwatsuka'),
  ('나카무라코엔', 'Nakamura Koen'),
  ('나카무라닛세키', 'Nakamura Nisseki'),
  ('혼진', 'Honjin'),
  ('가메지마', 'Kamejima'),
  ('나고야', 'Nagoya'),
  ('후시미', 'Fushimi'),
  ('사카에', 'Sakae'),
  ('신사카에마치', 'Shinsakae-machi'),
  ('지쿠사', 'Chikusa'),
  ('이마이케', 'Imaike'),
  ('이케시타', 'Ikeshita'),
  ('가쿠오잔', 'Kakuozan'),
  ('모토야마', 'Motoyama'),
  ('히가시야마코엔', 'Higashiyama Koen'),
  ('호시가오카', 'Hoshigaoka'),
  ('잇샤', 'Issha'),
  ('가미야시로', 'Kamiyashiro'),
  ('혼고', 'Hongo'),
  ('후지가오카', 'Fujigaoka'),
];

const _rinkaiNames = [
  ('신키바', 'Shin-kiba'),
  ('시노노메', 'Shinonome'),
  ('고쿠사이텐지조', 'Kokusai-tenjijo'),
  ('도쿄텔레포트', 'Tokyo Teleport'),
  ('덴노즈아일', 'Tennozu Isle'),
  ('시나가와시사이드', 'Shinagawa Seaside'),
  ('오이마치', 'Oimachi'),
  ('오사키', 'Osaki'),
];

const _hanzomonNames = [
  ('시부야', 'Shibuya'),
  ('오모테산도', 'Omote-sando'),
  ('아오야마잇초메', 'Aoyama-itchome'),
  ('나가타초', 'Nagatacho'),
  ('한조몬', 'Hanzomon'),
  ('구단시타', 'Kudanshita'),
  ('진보초', 'Jimbocho'),
  ('오테마치', 'Otemachi'),
  ('미쓰코시마에', 'Mitsukoshimae'),
  ('스이텐구마에', 'Suitengumae'),
  ('기요스미시라카와', 'Kiyosumi-shirakawa'),
  ('스미요시', 'Sumiyoshi'),
  ('긴시초', 'Kinshicho'),
  ('오시아게', 'Oshiage'),
];

(String, String) _stationNames(MitaStation station) {
  if (station.code.startsWith('TM-')) {
    return metroAlertStationNames[station.code] ??
        (station.japanese, station.japanese);
  }
  if (station.code.startsWith('NG-H-')) {
    return _nagoyaHigashiyamaNames[int.parse(station.code.split('-').last) - 1];
  }
  final names = switch (station.code.substring(0, 1)) {
    'R' => _rinkaiNames,
    'Z' => _hanzomonNames,
    'S' => _shinjukuNames,
    'A' => _asakusaNames,
    'E' => _oedoNames,
    'K' => _fukuokaAirportNames,
    'H' => _fukuokaHakozakiNames,
    'N' => _fukuokaNanakumaNames,
    _ => _names,
  };
  return names[int.parse(station.code.substring(2)) - 1];
}

class _TimerStationPicker extends StatefulWidget {
  const _TimerStationPicker({
    required this.title,
    required this.lines,
    required this.lineName,
    required this.stations,
    required this.label,
    required this.nameMode,
    this.supportedRoutes,
    required this.origin,
  });
  final String? origin;
  final String title;
  final Iterable<({String route, String code})> Function(MitaStation) lines;
  final String Function(String) lineName;
  final List<MitaStation> stations;
  final String Function(MitaStation) label;
  final StationNameDisplayMode nameMode;
  final List<String>? supportedRoutes;

  @override
  State<_TimerStationPicker> createState() => _TimerStationPickerState();
}

class _TimerStationPickerState extends State<_TimerStationPicker> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.stations.where((s) {
      final (ko, en) = _stationNames(s);
      return matchesTimerStationSearch(
        _query.text,
        [ko, en, s.japanese],
        codes: [s.code, ...widget.lines(s).map((line) => line.code)],
      );
    }).toList();
    if (_query.text.trim().isEmpty) {
      options.sort((a, b) {
        String key(MitaStation station) {
          final (ko, en) = _stationNames(station);
          return switch (widget.nameMode) {
            StationNameDisplayMode.korean || StationNameDisplayMode.both => ko,
            StationNameDisplayMode.english => en.toLowerCase(),
            _ => alightingStationReading(station.japanese),
          };
        }

        final order = key(a).compareTo(key(b));
        return order != 0 ? order : a.code.compareTo(b.code);
      });
    }
    final textScaler = MediaQuery.textScalerOf(context);
    final headingStyle =
        Theme.of(context).appBarTheme.titleTextStyle ??
        Theme.of(context).textTheme.titleLarge!;
    Size textSize(String text, TextStyle style, double width, {int? maxLines}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
        maxLines: maxLines,
      )..layout(maxWidth: width);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final buttonLabel = localized(context, '지원 노선', 'Supported lines', '対応路線');
    final buttonStyle = Theme.of(
      context,
    ).textTheme.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w700);
    final titleHeight = textSize(
      widget.title,
      headingStyle,
      MediaQuery.sizeOf(context).width - 72,
      maxLines: 2,
    ).height;
    final toolbarHeight = [
      56.0,
      titleHeight + 12,
    ].reduce((a, b) => a > b ? a : b);
    final surface = AppColors.toolRegionBackground(context);
    final muted = AppColors.mutedText(context);
    final accent = AppColors.accent(context);
    final origin = widget.origin;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: AppColors.outline(context)),
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
          child: TextField(
            controller: _query,
            key: const ValueKey('timer-station-query'),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: muted),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: localized(
                        context,
                        '검색 지우기',
                        'Clear search',
                        '検索をクリア',
                      ),
                      icon: Icon(Icons.close_rounded, color: muted),
                      onPressed: () => setState(_query.clear),
                    ),
              hintText: localized(
                context,
                '역 이름 또는 역 번호 검색',
                'Station name or number',
                '駅名または駅番号で検索',
              ),
              hintMaxLines: 2,
              filled: true,
              fillColor: AppColors.panel(context),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: accent),
              ),
            ),
          ),
        ),
        if (widget.supportedRoutes case final routes?)
          Padding(
            key: const ValueKey('alighting-supported-lines-row'),
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final hint = localized(
                  context,
                  '이용 가능한 노선이 궁금하다면',
                  'Check which lines are supported',
                  '対応路線を確認できます',
                );
                final hintStyle = Theme.of(context).textTheme.bodySmall!
                    .copyWith(
                      fontSize: 13,
                      color: AppColors.mutedText(context),
                    );
                final explanation = Text(hint, style: hintStyle);
                final action = _SupportedAlertLines(
                  routes: routes,
                  lineName: widget.lineName,
                  label: buttonLabel,
                );
                final fits =
                    textSize(hint, hintStyle, double.infinity).width +
                        textSize(
                          buttonLabel,
                          buttonStyle,
                          double.infinity,
                        ).width +
                        34 <=
                    constraints.maxWidth;

                return fits
                    ? Row(
                        children: [
                          Expanded(child: explanation),
                          const SizedBox(width: 12),
                          action,
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          explanation,
                          Align(
                            alignment: Alignment.centerRight,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth,
                              ),
                              child: action,
                            ),
                          ),
                        ],
                      );
              },
            ),
          ),
        if (origin != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on_outlined, color: accent, size: 18),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        localized(
                          context,
                          '$origin 출발',
                          'From $origin',
                          '$origin 発',
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  localized(
                    context,
                    '같은 노선의 도착 가능 역만 보여요.',
                    'Only destinations on the same line are shown.',
                    '同じ路線で選べる到着駅のみ表示します。',
                  ),
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
          ),
        Divider(
          height: 1,
          indent: 18,
          endIndent: 18,
          color: AppColors.outline(context),
        ),
      ],
    );
    final results = Material(
      key: const ValueKey('timer-station-sheet'),
      color: surface,
      child: options.isEmpty
          ? SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
              child: Column(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 36,
                    color: muted.withValues(alpha: .65),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      localized(
                        context,
                        '검색 결과가 없어요',
                        'No results found',
                        '検索結果がありません',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    origin == null
                        ? localized(
                            context,
                            '역 이름이나 역 번호, 지원 노선을 확인해 주세요.',
                            'Check the station name, number or supported lines.',
                            '駅名・駅番号や対応路線をご確認ください。',
                          )
                        : localized(
                            context,
                            '역 이름이나 출발역을 확인해 주세요.',
                            'Check the station name or departure station.',
                            '駅名や出発駅をご確認ください。',
                          ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.55, color: muted),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 4),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final s = options[index];
                final routes = widget
                    .lines(s)
                    .map((line) => line.route)
                    .toSet();
                return ListTile(
                  key: ValueKey('timer-station-${s.code}'),
                  minTileHeight: 71,
                  title: Text(
                    widget.label(s),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: muted.withValues(alpha: .7),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Wrap(
                      spacing: 11,
                      runSpacing: 4,
                      children: [
                        for (final route in routes)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                key: ValueKey('station-dot-${s.code}-$route'),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: alightingLineColors[route] ?? muted,
                                ),
                                child: const SizedBox.square(dimension: 7),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  widget.lineName(route),
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  onTap: () => Navigator.pop(context, s.code),
                );
              },
            ),
    );
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        toolbarHeight: toolbarHeight,
        title: Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,

        child: LayoutBuilder(
          builder: (context, space) {
            // Keep results reachable when the keyboard leaves little vertical space.
            final reserve = (space.maxHeight * .4).clamp(0.0, 92.0);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: space.maxHeight - reserve,
                  ),
                  child: SingleChildScrollView(primary: false, child: header),
                ),
                Expanded(child: results),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Display colors for the station picker, keyed by timetable route ID.
const alightingLineColors = <String, Color>{
  'Toei.Mita': Color(0xFF0079C2),
  'Toei.Shinjuku': Color(0xFF78B42F),
  'Toei.Asakusa': Color(0xFFE8526D),
  'Toei.Oedo': Color(0xFFCE327A),
  'Nagoya.Higashiyama': Color(0xFFF2C318),
  'Fukuoka.Airport': Color(0xFFE87520),
  'Fukuoka.Hakozaki': Color(0xFF1877BF),
  'Fukuoka.Nanakuma': Color(0xFF16A05B),
  'TokyoMetro.Hanzomon': Color(0xFF8F76D6),
  'TokyoMetro.Ginza': Color(0xFFF7981E),
  'TokyoMetro.Marunouchi': Color(0xFFF62E36),
  'TokyoMetro.Hibiya': Color(0xFF98A6B0),
  'TokyoMetro.Tozai': Color(0xFF009BBF),
  'TokyoMetro.Chiyoda': Color(0xFF00A77B),
  'TokyoMetro.Yurakucho': Color(0xFFC1A470),
  'TokyoMetro.Namboku': Color(0xFF00ADA9),
  'TokyoMetro.Fukutoshin': Color(0xFF9C5E31),
  'TWR.Rinkai': Color(0xFF0082A1),
};

class _SupportedAlertLines extends StatelessWidget {
  const _SupportedAlertLines({
    required this.routes,
    required this.lineName,
    required this.label,
  });
  final List<String> routes;
  final String Function(String) lineName;
  final String label;

  @override
  Widget build(BuildContext context) {
    final title = localized(
      context,
      '현재 지원하는 노선',
      'Supported lines',
      '現在の対応路線',
    );
    return TextButton(
      key: const ValueKey('alighting-supported-lines'),
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        elevation: 0,
        foregroundColor: AppColors.accent(context),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        padding: EdgeInsets.zero,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              semanticsLabel: localized(
                context,
                '지원 노선',
                'Supported lines',
                '対応路線',
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.expand_more_rounded, size: 16),
        ],
      ),
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        final groups = <String, List<String>>{};
        for (final route in routes.toSet()) {
          (groups[route.split('.').first] ??= []).add(route);
        }
        // Presentation order follows the approved A preview; unknown operators
        // retain their catalog order after the known groups.
        final order = [
          for (final id in ['TokyoMetro', 'Toei', 'TWR', 'Nagoya', 'Fukuoka'])
            if (groups.containsKey(id)) id,
          ...groups.keys.where(
            (id) => !const [
              'TokyoMetro',
              'Toei',
              'TWR',
              'Nagoya',
              'Fukuoka',
            ].contains(id),
          ),
        ];
        showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          backgroundColor: AppColors.fieldSurface(context),
          constraints: const BoxConstraints(maxWidth: 560),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          clipBehavior: Clip.antiAlias,
          builder: (sheetContext) {
            String operator(String id) => switch (id) {
              'TokyoMetro' => localized(
                sheetContext,
                '도쿄메트로',
                'Tokyo Metro',
                '東京メトロ',
              ),
              'Toei' => localized(
                sheetContext,
                '도에이 지하철',
                'Toei Subway',
                '都営地下鉄',
              ),
              'TWR' => localized(
                sheetContext,
                '도쿄 임해고속철도',
                'Tokyo Waterfront Area Rapid Transit',
                '東京臨海高速鉄道',
              ),
              'Fukuoka' => localized(
                sheetContext,
                '후쿠오카시 지하철',
                'Fukuoka City Subway',
                '福岡市地下鉄',
              ),
              'Nagoya' => localized(
                sheetContext,
                '나고야시 지하철',
                'Nagoya City Subway',
                '名古屋市営地下鉄',
              ),
              _ => id,
            };

            final theme = Theme.of(sheetContext);
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                key: const ValueKey('alighting-supported-lines-sheet'),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * .8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 4,
                          margin: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            color: AppColors.outline(sheetContext),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 12, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  localized(
                                    sheetContext,
                                    '${groups.length}개 운영사 · ${routes.toSet().length}개 노선',
                                    '${groups.length} operators · ${routes.toSet().length} lines',
                                    '${groups.length}事業者・${routes.toSet().length}路線',
                                  ),
                                  key: const ValueKey(
                                    'supported-lines-summary',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.mutedText(sheetContext),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: const ValueKey('close-supported-lines'),
                            tooltip: localized(
                              sheetContext,
                              '닫기',
                              'Close',
                              '閉じる',
                            ),
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        key: const ValueKey('supported-lines-scroll'),
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final id in order) ...[
                              Divider(
                                height: 1,
                                color: AppColors.outline(sheetContext),
                              ),
                              _SupportedOperatorSection(
                                key: ValueKey('supported-operator-section-$id'),
                                id: id,
                                title: operator(id),
                                routes: groups[id]!,
                                lineName: lineName,
                              ),
                            ],
                            Divider(
                              height: 1,
                              color: AppColors.outline(sheetContext),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              localized(
                                sheetContext,
                                '회사명을 누르면 노선을 볼 수 있어요.',
                                'Tap an operator to see its lines.',
                                '事業者名をタップすると路線が表示されます。',
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(sheetContext),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SupportedOperatorSection extends StatefulWidget {
  const _SupportedOperatorSection({
    super.key,
    required this.id,
    required this.title,
    required this.routes,
    required this.lineName,
  });
  final String id, title;
  final List<String> routes;
  final String Function(String) lineName;

  @override
  State<_SupportedOperatorSection> createState() =>
      _SupportedOperatorSectionState();
}

class _SupportedOperatorSectionState extends State<_SupportedOperatorSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    Widget line(String route) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        widget.lineName(route),
        key: ValueKey('supported-line-$route'),
        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14, height: 1.5),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            key: ValueKey('supported-operator-toggle-${widget.id}'),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.accent(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      localized(
                        context,
                        '${widget.routes.length}개 노선',
                        '${widget.routes.length} ${widget.routes.length == 1 ? 'line' : 'lines'}',
                        '${widget.routes.length}路線',
                      ),
                      key: ValueKey('supported-operator-count-${widget.id}'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: _expanded ? .5 : 0,
                      duration: motion,
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.mutedText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: motion,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !_expanded
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final oneColumn =
                          constraints.maxWidth < 280 ||
                          MediaQuery.textScalerOf(context).scale(14) > 19.6;
                      if (oneColumn) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final route in widget.routes) line(route),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (var i = 0; i < widget.routes.length; i += 2)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: line(widget.routes[i])),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: i + 1 < widget.routes.length
                                      ? line(widget.routes[i + 1])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                        ],
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _DirectTrainHelp extends StatelessWidget {
  const _DirectTrainHelp();

  @override
  Widget build(BuildContext context) {
    final title = localized(
      context,
      '하차 알림 이용 안내',
      'About alighting alerts',
      '降車通知のご案内',
    );
    return IconButton(
      key: const ValueKey('alighting-direct-help'),
      tooltip: title,
      icon: const Icon(Icons.info_outline_rounded),
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          constraints: const BoxConstraints(maxWidth: 560),
          backgroundColor: AppColors.fieldSurface(context),
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (sheetContext) => _AlightingGuideSheet(title: title),
        );
      },
    );
  }
}

class _AlightingGuideSheet extends StatelessWidget {
  const _AlightingGuideSheet({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    Widget heading(String ko, String en, String ja) => Semantics(
      header: true,
      child: Text(
        localized(context, ko, en, ja),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    Widget detail(String text) => Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(color: muted, height: 1.55),
    );
    Widget step(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                detail(body),
              ],
            ),
          ),
        ],
      ),
    );
    Widget note(String key, String title, String body) => Padding(
      key: ValueKey(key),
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          detail(body),
        ],
      ),
    );
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        key: const ValueKey('alighting-guide-sheet'),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 8),
              child: Row(
                children: [
                  Icon(Icons.notifications_outlined, color: accent, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('close-alighting-guide'),
                    tooltip: localized(context, '닫기', 'Close', '閉じる'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                key: const ValueKey('alighting-guide-scroll'),
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    heading('설정 순서', 'Set up your alert', '設定の流れ'),
                    step(
                      Icons.place_outlined,
                      localized(
                        context,
                        '출발·도착역 선택',
                        'Choose your stations',
                        '出発・到着駅を選択',
                      ),
                      localized(
                        context,
                        '출발역을 고르면 같은 지원 노선의 역만 도착역에 표시돼요.',
                        'Choose a departure station to see destinations on the same supported lines.',
                        '出発駅を選ぶと、同じ対応路線の到着駅が表示されます。',
                      ),
                    ),
                    step(
                      Icons.train_outlined,
                      localized(context, '열차 선택', 'Choose a train', '列車を選択'),
                      localized(
                        context,
                        '두 역에 모두 정차하며 환승 없이 갈 수 있는 열차를 선택해요.',
                        'Choose a train that stops at both stations without transferring.',
                        '両駅に停車し、乗り換えなしで利用できる列車を選びます。',
                      ),
                    ),
                    step(
                      Icons.notifications_outlined,
                      localized(
                        context,
                        '알림 예약',
                        'Schedule your alert',
                        '通知を予約',
                      ),
                      localized(
                        context,
                        '미리 알림을 받을 시간을 고르고 예약해요.',
                        'Choose how early to be notified, then schedule your alert.',
                        '何秒・何分前に知らせるかを選んで予約します。',
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.schedule_rounded, size: 20, color: accent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                heading(
                                  '시간표 기준 알림',
                                  'Timetable-based alerts',
                                  '時刻表に基づく通知',
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  localized(
                                    context,
                                    '실시간 지연과 운휴는 반영하지 않아요.',
                                    'Live delays and cancellations are not reflected.',
                                    'リアルタイムの遅延や運休は反映されません。',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.55,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    heading('노선별 유의사항', 'Line-specific notes', '路線別のご注意'),
                    note(
                      'guide-nagoya',
                      localized(
                        context,
                        '나고야 · 히가시야마선',
                        'Nagoya · Higashiyama Line',
                        '名古屋・東山線',
                      ),
                      localized(
                        context,
                        '도착이 아닌 도착역 발차 시각의 1분 30초 전·2분 전 알림이에요. 종착역과 발차 간격이 긴 열차는 지원하지 않아요.',
                        'Alerts are 1 min 30 sec or 2 min before destination departure, not arrival. Termini and trains with long departure gaps are unsupported.',
                        '到着時刻ではなく、到着駅の発車時刻の1分30秒前・2分前に通知します。終着駅や発車間隔の長い列車は対象外です。',
                      ),
                    ),
                    note(
                      'guide-fukuoka',
                      localized(
                        context,
                        '후쿠오카 · 시 지하철',
                        'Fukuoka · Subway',
                        '福岡・市営地下鉄',
                      ),
                      localized(
                        context,
                        '공식 시간표와 표준 정차시간으로 도착을 추정해요. 오차를 고려해 추정 도착 2분 전 알림만 지원해요.',
                        'Arrival is estimated from the official timetable and standard dwell times. To allow for uncertainty, only alerts 2 minutes before estimated arrival are supported.',
                        '公式時刻表と標準停車時間から到着を推定します。誤差を考慮し、推定到着の2分前の通知のみ対応します。',
                      ),
                    ),
                    note(
                      'guide-metro',
                      localized(
                        context,
                        '도쿄 · 도쿄메트로',
                        'Tokyo · Tokyo Metro',
                        '東京・東京メトロ',
                      ),
                      localized(
                        context,
                        '9개 노선의 메트로 구간만 지원해요. 지선·급행의 실제 정차역으로 검색하며, 직통 타사 구간은 제외해요. 공식 GTFS는 분 단위이므로 실제 도착 초는 보장하지 않아요.',
                        'All 9 lines are supported within Metro segments. Searches follow actual branch/rapid stops, excluding other operators. Published GTFS minutes do not guarantee actual arrival seconds.',
                        '9路線のメトロ区間のみ対応します。支線・快速の実際の停車駅で検索し、直通先の他社区間は対象外です。公式GTFSは分単位のため、実際の到着秒は保証しません。',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Divider(color: AppColors.outline(context), height: 1),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        key: const ValueKey('alighting-guide-terms'),
                        icon: const Icon(Icons.description_outlined, size: 18),
                        label: Text(TimetableTermsPage.title(context)),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TimetableTermsPage(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
