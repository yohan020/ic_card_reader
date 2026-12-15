import 'package:flutter/material.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/widgets/tool_region_filter.dart';
import '../../../core/localization/app_strings.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../data/coin_locker_link_opener.dart';
import '../data/coin_locker_repository.dart';
import '../domain/coin_locker_catalog.dart';

class StationGuidePresentation {
  const StationGuidePresentation({
    required this.titleKo,
    required this.titleEn,
    required this.titleJa,
    required this.linkCount,
    required this.content,
    required this.helpButton,
  });
  final String titleKo, titleEn, titleJa;
  final int Function(CoinLockerPlace) linkCount;
  final Widget Function(CoinLockerPlace) content;
  final Widget helpButton;
}

class CoinLockerPage extends StatefulWidget {
  const CoinLockerPage({
    super.key,
    this.load,
    this.openLink,
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
    this.guide,
  });
  final Future<CoinLockerCatalog> Function()? load;
  final Future<bool> Function(Uri)? openLink;
  final StationNameDisplayMode stationNameDisplayMode;
  final StationGuidePresentation? guide;

  @override
  State<CoinLockerPage> createState() => _CoinLockerPageState();
}

class _CoinLockerPageState extends State<CoinLockerPage> {
  final _repository = CoinLockerRepository();
  final _query = TextEditingController();
  final _scroll = ScrollController();
  late Future<CoinLockerCatalog> _future;
  String? _region;

  @override
  void initState() {
    super.initState();
    _future = (widget.load ?? _repository.load)();
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _filter({String? region, bool regionChanged = false}) {
    setState(() {
      if (regionChanged) _region = region;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _select(CoinLockerPlace place) async {
    FocusScope.of(context).unfocus();
    final guide = widget.guide;
    final singleMap = guide != null && guide.linkCount(place) == 1;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      backgroundColor: AppColors.toolRegionBackground(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .78,
          ),
          child: SingleChildScrollView(
            key: const ValueKey('station-guide-sheet'),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: _PlaceName(
                          place: place,
                          stationNameDisplayMode: widget.stationNameDisplayMode,
                          title: true,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: localized(context, '닫기', 'Close', '閉じる'),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.guide == null
                      ? localized(
                          context,
                          '위치 안내 · 외부 사이트',
                          'Location guides · External sites',
                          '場所の案内 · 外部サイト',
                        )
                      : singleMap
                      ? localized(
                          context,
                          '운영사 공식 구내도',
                          'Official station map',
                          '鉄道事業者の公式構内図',
                        )
                      : localized(
                          context,
                          '이용할 운영사와 노선을 확인해 주세요.',
                          'Check the operator and line.',
                          'ご利用の事業者と路線をご確認ください。',
                        ),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedText(context),
                  ),
                ),
                const SizedBox(height: 12),
                guide?.content(place) ??
                    _LockerLinks(
                      place: place,
                      openLink:
                          widget.openLink ?? const CoinLockerLinkOpener().open,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlace(BuildContext context, CoinLockerPlace place) {
    final count =
        widget.guide?.linkCount(place) ??
        place.sources.fold<int>(0, (n, s) => n + s.links.length);
    return Material(
      key: ValueKey('locker-place-${place.id}'),
      color: AppColors.toolRegionBackground(context),
      child: InkWell(
        key: ValueKey('locker-toggle-${place.id}'),
        onTap: () => _select(place),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          constraints: const BoxConstraints(minHeight: 68),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.outline(context)),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: _PlaceName(
                  place: place,
                  stationNameDisplayMode: widget.stationNameDisplayMode,
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .42,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.guide == null
                        ? localized(
                            context,
                            '안내 $count',
                            count == 1 ? '1 guide' : '$count guides',
                            '案内 $count',
                          )
                        : localized(
                            context,
                            '구내도 $count',
                            count == 1 ? '1 map' : '$count maps',
                            '構内図 $count',
                          ),
                    style: TextStyle(
                      color: AppColors.accent(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.mutedText(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.toolRegionBackground(context),
      appBar: AppBar(
        backgroundColor: AppColors.toolRegionBackground(context),
        surfaceTintColor: Colors.transparent,
        actions: widget.guide == null
            ? null
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: widget.guide!.helpButton,
                ),
              ],
        title: Text(
          localized(
            context,
            widget.guide?.titleKo ?? '코인락커 찾기',
            widget.guide?.titleEn ?? 'Find coin lockers',
            widget.guide?.titleJa ?? 'コインロッカーを探す',
          ),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<CoinLockerCatalog>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        localized(
                          context,
                          widget.guide == null
                              ? '코인락커 안내를 불러오지 못했어요.'
                              : '역 구내도를 불러오지 못했어요.',
                          widget.guide == null
                              ? 'Couldn’t load the locker guides.'
                              : 'Couldn’t load the station maps.',
                          widget.guide == null
                              ? 'ロッカー情報を読み込めませんでした。'
                              : '駅構内図を読み込めませんでした。',
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _future = (widget.load ?? _repository.load)();
                        }),
                        child: Text(
                          localized(context, '다시 불러오기', 'Try again', '再試行'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final catalog = snapshot.requireData;
            final matches = catalog.search(_query.text, region: _region);

            return CustomScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: Column(
                      children: [
                        Semantics(
                          label: localized(
                            context,
                            '역 이름 검색',
                            'Search for a station',
                            '駅を検索',
                          ),
                          child: TextField(
                            controller: _query,
                            onChanged: (_) => _filter(),
                            textInputAction: TextInputAction.search,
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: localized(
                                context,
                                widget.guide == null
                                    ? '한국어·일본어 역 이름 검색'
                                    : '역 이름 검색',
                                'Search station names',
                                '駅名を検索',
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppColors.mutedText(context),
                              ),
                              hintStyle: TextStyle(
                                color: AppColors.mutedText(context),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              suffixIcon: _query.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: localized(
                                        context,
                                        '검색어 지우기',
                                        'Clear search',
                                        '検索をクリア',
                                      ),
                                      onPressed: () {
                                        _query.clear();
                                        _filter();
                                      },
                                      icon: const Icon(Icons.close, size: 20),
                                    ),
                              filled: true,
                              fillColor: AppColors.toolRegionBackground(
                                context,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                                borderSide: BorderSide(
                                  color: AppColors.outline(context),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                                borderSide: BorderSide(
                                  color: AppColors.outline(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                                borderSide: BorderSide(
                                  color: AppColors.accent(context),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              widget.guide == null
                                  ? Icons.location_on_outlined
                                  : Icons.map_outlined,
                              size: 16,
                              color: AppColors.accent(context),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                widget.guide == null
                                    ? localized(
                                        context,
                                        '위치 안내 전용 · 실시간 빈자리 및 예약 미지원',
                                        'Locations only · No live availability or reservations',
                                        '場所のみ · 空き状況や予約には非対応',
                                      )
                                    : localized(
                                        context,
                                        '운영사별 공식 구내도를 외부에서 열어요.',
                                        'Official maps open in your browser.',
                                        '各事業者の公式構内図を外部で開きます。',
                                      ),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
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
                SliverToBoxAdapter(
                  child: ColoredBox(
                    key: const ValueKey('station-guide-region-background'),
                    color: AppColors.toolRegionBackground(context),
                    child: ToolRegionFilter(
                      label: (r) => localized(
                        context,
                        _shortRegion(r),
                        _englishRegion(r),
                        _japaneseRegion(r),
                      ),
                      regions: catalog.regions,
                      selected: _region,
                      onSelect: (region) =>
                          _filter(region: region, regionChanged: true),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: matches.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              _query.text.trim().isNotEmpty
                                  ? localized(
                                      context,
                                      '검색 결과',
                                      'Search results',
                                      '検索結果',
                                    )
                                  : _region == null
                                  ? localized(
                                      context,
                                      '전체 목록',
                                      'All places',
                                      '一覧',
                                    )
                                  : localized(
                                      context,
                                      '${_shortRegion(_region)}의 역·공항',
                                      '${_englishRegion(_region)} stations & airports',
                                      '${_japaneseRegion(_region)}の駅・空港',
                                    ),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              localized(
                                context,
                                '${matches.length}곳',
                                '${matches.length} places',
                                '${matches.length}か所',
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedText(context),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final place = matches[index - 1];
                    return _buildPlace(context, place);
                  },
                ),
                if (matches.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        localized(
                          context,
                          '연결된 안내를 찾지 못했어요.\n다른 역 이름이나 지역으로 검색해 주세요.',
                          'No matching guides.\nTry another station or region.',
                          '該当する案内がありません。\n別の駅名や地域でお試しください。',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.mutedText(context),
                          height: 1.55,
                        ),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _shortRegion(String? region) => region == null
    ? '전체'
    : region == '홋카이도'
    ? region
    : region.replaceFirst(RegExp(r'[도부현]$'), '');

String _englishRegion(String? region) => switch (region) {
  null => 'All',
  '도쿄도' => 'Tokyo',
  '오사카부' => 'Osaka',
  '후쿠오카현' => 'Fukuoka',
  '지바현' => 'Chiba',
  '교토부' => 'Kyoto',
  '홋카이도' => 'Hokkaido',
  '오이타현' => 'Oita',
  '오키나와현' => 'Okinawa',
  '아이치현' => 'Aichi',
  '가나가와현' => 'Kanagawa',
  _ => 'Other',
};

String _japaneseRegion(String? region) => switch (region) {
  null => 'すべて',
  '도쿄도' => '東京',
  '오사카부' => '大阪',
  '후쿠오카현' => '福岡',
  '지바현' => '千葉',
  '교토부' => '京都',
  '홋카이도' => '北海道',
  '오이타현' => '大分',
  '오키나와현' => '沖縄',
  '아이치현' => '愛知',
  '가나가와현' => '神奈川',
  _ => 'その他',
};

class _PlaceName extends StatelessWidget {
  const _PlaceName({
    required this.place,
    required this.stationNameDisplayMode,
    this.title = false,
  });
  final CoinLockerPlace place;
  final StationNameDisplayMode stationNameDisplayMode;
  final bool title;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        stationNameDisplayMode == StationNameDisplayMode.english
            ? place.nameEn ?? place.nameJa
            : stationNameDisplayMode == StationNameDisplayMode.japanese ||
                  stationNameDisplayMode ==
                      StationNameDisplayMode.japaneseEnglish ||
                  !_hasKoreanName(place)
            ? place.nameJa
            : place.nameKo,
        style: TextStyle(
          fontSize: title ? 19 : 16,
          height: 1.45,
          fontWeight: FontWeight.w700,
        ),
      ),
      if ((stationNameDisplayMode == StationNameDisplayMode.both &&
              _hasKoreanName(place)) ||
          (stationNameDisplayMode == StationNameDisplayMode.japaneseEnglish &&
              place.nameEn != null &&
              place.nameEn != place.nameJa)) ...[
        const SizedBox(height: 2),
        Text(
          stationNameDisplayMode == StationNameDisplayMode.japaneseEnglish
              ? place.nameEn!
              : place.nameJa,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppColors.mutedText(context),
          ),
        ),
      ],
    ],
  );
}

class _LockerLinks extends StatefulWidget {
  const _LockerLinks({required this.place, required this.openLink});
  final CoinLockerPlace place;
  final Future<bool> Function(Uri) openLink;
  @override
  State<_LockerLinks> createState() => _LockerLinksState();
}

class _LockerLinksState extends State<_LockerLinks> {
  Uri? _opening, _failedLink;
  Future<void> _open(Uri uri) async {
    if (_opening != null) return;
    setState(() {
      _opening = uri;
      _failedLink = null;
    });
    var opened = false;
    try {
      opened = await widget.openLink(uri);
    } catch (_) {
      // A failed launcher is recoverable; never log URLs or session contents.
    }
    if (!mounted) return;
    setState(() {
      _opening = null;
      _failedLink = opened ? null : uri;
    });
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (place.kind != 'station') ...[
          Text(
            place.kind == 'airport_area'
                ? localized(
                    context,
                    '공항 터미널 중심의 안내예요.',
                    'These guides focus on airport terminals.',
                    '空港ターミナルの案内です。',
                  )
                : localized(
                    context,
                    '서로 다른 역이 포함된 지역이에요.\n이용할 역에 맞는 안내를 선택해 주세요.',
                    'This area includes several stations.\nChoose the guide for the station you’ll use.',
                    'このエリアには複数の駅があります。\n利用する駅の案内を選んでください。',
                  ),
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.mutedText(context),
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final source in place.sources) ...[
          if (source != place.sources.first)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: AppColors.outline(context)),
            ),
          Text(
            localized(
              context,
              source.name,
              source.englishName,
              source.japaneseName,
            ),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.5,
              color: AppColors.mutedText(context),
            ),
          ),
          const SizedBox(height: 5),
          for (final link in source.links) ...[
            _ExternalLink(
              key: ValueKey('locker-link-${link.uri}'),
              link: link,
              place: place,
              source: source,
              busy: _opening == link.uri,
              disabled: _opening != null,
              onTap: () => _open(link.uri),
            ),
            if (link.caution != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  localized(
                    context,
                    link.caution!,
                    link.englishCaution!,
                    link.japaneseCaution!,
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: AppColors.mutedText(context),
                  ),
                ),
              ),
            if (_failedLink == link.uri)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      localized(
                        context,
                        '안내를 열지 못했어요. 브라우저 설정을 확인해 주세요.',
                        'Couldn’t open the guide. Check your browser settings.',
                        '案内を開けませんでした。ブラウザーの設定をご確認ください。',
                      ),
                      style: const TextStyle(fontSize: 12, height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _opening == null ? () => _open(link.uri) : null,
                    child: Text(
                      localized(context, '다시 열기', 'Try again', '再試行'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
          ],
        ],
      ],
    );
  }
}

// The catalog keeps the Japanese fallback in nameKo when no verified Korean
// mapping exists, sometimes with an operator qualifier. Do not repeat that
// fallback as a second Japanese line in bilingual mode.
bool _hasKoreanName(CoinLockerPlace place) =>
    RegExp(r'[가-힣]').hasMatch(place.nameKo) && place.nameKo != place.nameJa;

class _ExternalLink extends StatelessWidget {
  const _ExternalLink({
    super.key,
    required this.link,
    required this.place,
    required this.source,
    required this.busy,
    required this.disabled,
    required this.onTap,
  });
  final CoinLockerLink link;
  final CoinLockerPlace place;
  final CoinLockerSource source;
  final bool busy;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (strings(context).localeName) {
      'en' => link.englishLabel(place),
      'ja' => source.japaneseLinkTitle(link, place),
      _ => link.label,
    };
    return Semantics(
      link: true,
      label: localized(
        context,
        '$label, 외부 브라우저에서 열기',
        '$label, opens in browser',
        '$label、ブラウザーで開く',
      ),
      onTap: disabled ? null : onTap,
      enabled: !disabled,
      excludeSemantics: true,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(9),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent(context),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (busy)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    Icons.open_in_new,
                    size: 18,
                    color: AppColors.accent(context),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
