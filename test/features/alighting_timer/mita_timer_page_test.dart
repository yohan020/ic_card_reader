import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const channel = MitaTimerPage.alarmChannel;
  final now = DateTime.utc(2026, 11, 29, 23);
  late MitaTimetable timetable;
  late MitaTimetable shinjuku;
  late MitaTimetable asakusa, oedo;
  late List<MitaTimetable> fukuoka;
  late MitaTimetable nagoya;
  late List<MethodCall> calls;
  late Map<Object?, Object?>? active;
  late List<Map<Object?, Object?>> extraReservations;
  var nextId = 0;
  late String? issue, interruption;
  late String scheduleStatus;

  setUpAll(() async {
    if (Platform.isWindows && const bool.fromEnvironment('ALERT_CAPTURE')) {
      final font = FontLoader('AlertPreview')
        ..addFont(
          File(
            'C:/Windows/Fonts/malgun.ttf',
          ).readAsBytes().then((v) => ByteData.sublistView(v)),
        );
      await font.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          Future<ByteData>(() async {
            final sdk = Platform.environment['FLUTTER_ROOT'];
            final path =
                sdk ??
                File(
                  Platform.resolvedExecutable,
                ).parent.parent.parent.parent.parent.path;
            return ByteData.sublistView(
              await File(
                '$path/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
              ).readAsBytes(),
            );
          }),
        );
      await icons.load();
    }
    timetable = await MitaTimetableRepository().load();
    nagoya = await MitaTimetableRepository(
      path: MitaTimetableRepository.nagoyaHigashiyamaAssetPath,
    ).load();
    shinjuku = await MitaTimetableRepository(
      path: MitaTimetableRepository.shinjukuAssetPath,
    ).load();
    asakusa = await MitaTimetableRepository(
      path: MitaTimetableRepository.asakusaAssetPath,
    ).load();
    oedo = await MitaTimetableRepository(
      path: MitaTimetableRepository.oedoAssetPath,
    ).load();
    fukuoka = await Future.wait([
      for (final path in [
        MitaTimetableRepository.fukuokaAirportAssetPath,
        MitaTimetableRepository.fukuokaHakozakiAssetPath,
        MitaTimetableRepository.fukuokaNanakumaAssetPath,
      ])
        MitaTimetableRepository(path: path).load(),
    ]);
  });
  setUp(() {
    calls = [];
    active = null;
    extraReservations = [];
    nextId = 0;
    issue = null;
    interruption = null;
    scheduleStatus = 'ok';
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'active':
          return {
            'reservations': [
              if (active != null) {'id': 'fixture', ...active!},
              ...extraReservations,
            ],
            'issue': issue,
            'interruption': interruption,
          };
        case 'schedule':
          if (scheduleStatus == 'ok') {
            final replacing = call.arguments['replaceId'];
            if (active != null && (active!['id'] ?? 'fixture') != replacing) {
              extraReservations.add({'id': 'fixture', ...active!});
            }
            extraReservations.removeWhere((r) => r['id'] == replacing);
            active = {
              'id': 'test-${nextId++}',
              ...Map<Object?, Object?>.of(call.arguments as Map),
            };
          }
          return scheduleStatus;
        case 'cancel':
          final id = call.arguments['id'];
          if ((active?['id'] ?? 'fixture') == id) {
            active = extraReservations.isEmpty
                ? null
                : extraReservations.removeAt(0);
          } else {
            extraReservations.removeWhere((r) => r['id'] == id);
          }
          return null;
        case 'permission':
          return true;
        default:
          throw MissingPluginException();
      }
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(375, 860),
    double scale = 1,
    bool bothLines = false,
    bool allLines = false,
    bool fukuokaLines = false,
    bool nagoyaLine = false,
    bool dark = true,
    bool disableAnimations = true,
    String language = 'en',
    StationNameDisplayMode? stationMode,
    DateTime Function()? clock,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: (dark ? AppTheme.dark : AppTheme.light).copyWith(
          appBarTheme: (dark ? AppTheme.dark : AppTheme.light).appBarTheme
              .copyWith(
                titleTextStyle: TextStyle(
                  fontFamily: language == 'ko' ? 'AlertPreview' : null,
                  fontSize: 22,
                  color: dark ? Colors.white : AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
          filledButtonTheme: FilledButtonThemeData(
            style: (dark ? AppTheme.dark : AppTheme.light)
                .filledButtonTheme
                .style
                ?.copyWith(
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(
                      fontFamily: language == 'ko' ? 'AlertPreview' : null,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: (dark ? AppTheme.dark : AppTheme.light)
                .outlinedButtonTheme
                .style
                ?.copyWith(
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(
                      fontFamily: language == 'ko' ? 'AlertPreview' : null,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
          ),
          textTheme: (dark ? AppTheme.dark : AppTheme.light).textTheme.apply(
            fontFamily: language == 'ko' ? 'AlertPreview' : null,
          ),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: MitaTimerPage(
          stationNameDisplayMode:
              stationMode ??
              (language == 'ko'
                  ? StationNameDisplayMode.korean
                  : StationNameDisplayMode.english),
          now: clock ?? () => now,
          loadTimetables: () async => [
            timetable,
            if (bothLines || allLines) shinjuku,
            if (allLines) ...[asakusa, oedo],
            if (fukuokaLines) ...fukuoka,
            if (nagoyaLine) nagoya,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final language in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('empty station results full width $language dark=$dark', (
        tester,
      ) async {
        await show(
          tester,
          size: const Size(360, 800),
          language: language,
          dark: dark,
          scale: 1.5,
        );
        await tester.tap(find.byKey(const ValueKey('mita-from')));
        await tester.pumpAndSettle();
        final sheet = find.byKey(const ValueKey('timer-station-sheet'));
        final original = tester.getRect(sheet);
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          'no-matching-station-xyz',
        );
        await tester.pumpAndSettle();
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        final empty = tester.getRect(sheet);
        expect(empty.left, original.left);
        expect(empty.width, original.width);
        expect(empty.width, 360);
        expect(
          find.text(switch (language) {
            'ko' => '검색 결과가 없어요',
            'ja' => '検索結果がありません',
            _ => 'No results found',
          }),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        if (language == 'ko' &&
            !dark &&
            const bool.fromEnvironment('ALERT_CAPTURE')) {
          await expectLater(
            find.byType(Scaffold).last,
            matchesGoldenFile('goldens/alert-picker-no-results.png'),
          );
        }
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          'I-01',
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(sheet).width, empty.width);
        expect(
          find.byKey(const ValueKey('timer-station-I-01')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final language in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('B reservation layout $language dark=$dark', (tester) async {
        final reference = switch (language) {
          'ko' => '도착역 발차',
          'ja' => '到着駅の発車',
          _ => 'Departure at destination',
        };
        active = {
          'id': 'nagoya',
          'at': DateTime.utc(2026, 12, 9, 3, 31, 30).millisecondsSinceEpoch,
          'body':
              '나고야 → 가메지마\n히가시야마선 · 12:31 → $reference 2026-12-09 12:33 JST',
        };
        extraReservations.add({
          'id': 'mita',
          'at': DateTime.utc(2026, 12, 9, 4, 11, 30).millisecondsSinceEpoch,
          'body': '스가모 → 진보초\n미타선 · 13:05 → 2026-12-09 13:12 JST',
        });
        await show(
          tester,
          language: language,
          dark: dark,
          size: const Size(360, 800),
          clock: () => DateTime.utc(2026, 12, 9, 3, 20),
        );
        expect(
          find.byKey(const ValueKey('reservation-list-surface')),
          findsOneWidget,
        );
        expect(find.text('나고야 → 가메지마'), findsOneWidget);
        expect(find.text('12:31:30'), findsOneWidget);
        expect(find.textContaining('$reference 12:33'), findsOneWidget);
        expect(
          find.textContaining('1분 30초 전 알림'),
          language == 'ko' ? findsOneWidget : findsNothing,
        );
        expect(
          tester
              .getTopLeft(
                find.byKey(const ValueKey('reservation-route-nagoya')),
              )
              .dx,
          lessThan(
            tester
                .getTopLeft(
                  find.byKey(const ValueKey('reservation-time-nagoya')),
                )
                .dx,
          ),
        );
        final change = find.byKey(const ValueKey('edit-reservation')).first;
        expect(tester.widget(change), isA<TextButton>());
        expect(tester.getSize(change).height, greaterThanOrEqualTo(48));
        expect(
          tester.widget(find.byKey(const ValueKey('add-reservation'))),
          isA<OutlinedButton>(),
        );
        if (language == 'ko') {
          // Absolute height depends on glyph metrics; measure it only with
          // the real Korean preview font, not Flutter's square Ahem font.
          if (const bool.fromEnvironment('ALERT_CAPTURE')) {
            expect(
              tester
                  .getSize(find.byKey(const ValueKey('reservation-nagoya')))
                  .height,
              lessThan(170),
            );
          }
          final lead = tester.getCenter(
            find.byKey(const ValueKey('reservation-lead-nagoya')),
          );
          expect(lead.dy, closeTo(tester.getCenter(change).dy, 1));
          final route = tester.getCenter(
            find.byKey(const ValueKey('reservation-route-nagoya')),
          );
          final time = tester.getCenter(
            find.byKey(const ValueKey('reservation-time-nagoya')),
          );
          expect(route.dy, closeTo(time.dy, 1));
        }
        expect(
          find.byKey(const ValueKey('edit-reservation')),
          findsNWidgets(2),
        );
        expect(
          find.byKey(const ValueKey('cancel-reservation')),
          findsNWidgets(2),
        );
        expect(
          calls.where((c) => c.method == 'schedule' || c.method == 'cancel'),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
        if (language == 'ko' && const bool.fromEnvironment('ALERT_CAPTURE')) {
          await expectLater(
            find.byType(Scaffold).first,
            matchesGoldenFile(
              'goldens/reservations-b1-${dark ? 'dark' : 'light'}.png',
            ),
          );
        }
      });
    }
  }

  for (final config in [
    (const Size(320, 800), 2.0),
    (const Size(800, 375), 1.0),
    (const Size(900, 1200), 1.0),
  ]) {
    testWidgets('B reservation responsive ${config.$1} ${config.$2}', (
      tester,
    ) async {
      active = {
        'id': 'large',
        'at': DateTime.utc(2026, 12, 9, 3, 31, 30).millisecondsSinceEpoch,
        'body':
            'Shirokane-takanawa → Otemachi\nMita Line · 12:31 → 2026-12-09 12:33 JST',
      };
      await show(
        tester,
        size: config.$1,
        scale: config.$2,
        clock: () => DateTime.utc(2026, 12, 9, 3, 20),
      );
      expect(find.text('Shirokane-takanawa → Otemachi'), findsOneWidget);
      expect(find.text('12:31:30'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('add-reservation')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('B reservation preserves legacy body and cross-midnight date', (
    tester,
  ) async {
    active = {
      'id': 'night',
      'at': DateTime.utc(2026, 12, 9, 14, 59, 30).millisecondsSinceEpoch,
      'body':
          'Nagoya → Kamejima\nHigashiyama Line · 23:58 → Departure at destination 2026-12-10 00:01 JST',
    };
    extraReservations.add({
      'id': 'legacy',
      'at': DateTime.utc(2026, 12, 10, 0, 1).millisecondsSinceEpoch,
      'body': 'Old route\nUnrecognized saved details stay visible',
    });
    await show(tester, clock: () => DateTime.utc(2026, 12, 9, 14, 50));
    expect(
      find.textContaining('Departure at destination 2026-12-10 00:01'),
      findsOneWidget,
    );
    expect(find.text('2026-12-10'), findsOneWidget);
    expect(
      find.text('Old route\nUnrecognized saved details stay visible'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'initial station search preserves supported destination restriction',
    (tester) async {
      await show(
        tester,
        language: 'ko',
        dark: false,
        nagoyaLine: true,
        fukuokaLines: true,
      );
      await tester.tap(find.byKey(const ValueKey('mita-from')));
      await tester.pumpAndSettle();
      final query = find.byKey(const ValueKey('timer-station-query'));
      for (final entry in [('ㅅㄱㅁ', '스가모'), ('ㅎㅋㅌ', '하카타'), ('ㄴㄱㅇ', '나고야')]) {
        await tester.enterText(query, entry.$1);
        await tester.pumpAndSettle();
        expect(find.text(entry.$2), findsWidgets);
      }
      await tester.tap(find.byKey(const ValueKey('timer-station-NG-H-08')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mita-to')));
      await tester.pumpAndSettle();
      await tester.enterText(query, 'ㅎㅋㅌ');
      await tester.pumpAndSettle();
      expect(find.text('검색 결과가 없어요'), findsOneWidget);
      await tester.enterText(query, 'ㄱㅁㅈㅁ');
      await tester.pumpAndSettle();
      expect(find.text('가메지마'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('Nagoya departure-reference booking $language', (tester) async {
      final clock = DateTime.utc(2026, 12, 10, 3);
      await show(
        tester,
        nagoyaLine: true,
        language: language,
        dark: language == 'en',
        clock: () => clock,
        stationMode: language == 'ja' ? StationNameDisplayMode.japanese : null,
      );
      for (final field in [('mita-from', 'NG-H-08'), ('mita-to', 'NG-H-21')]) {
        await tester.tap(find.byKey(ValueKey(field.$1)));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          field.$2,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('timer-station-${field.$2}')));
        await tester.pumpAndSettle();
      }
      final train = find
          .byWidgetPredicate(
            (w) => w is ListTile && w.key.toString().contains('train-'),
          )
          .first;
      await tester.ensureVisible(train);
      await tester.tap(train);
      await tester.pumpAndSettle();
      final reference = language == 'ko'
          ? '도착역 발차'
          : language == 'en'
          ? 'Departure at destination'
          : '到着駅の発車';
      expect(find.text(reference), findsOneWidget);
      expect(find.byKey(const ValueKey('lead-120')), findsOneWidget);
      expect(find.byKey(const ValueKey('lead-90')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('timer-timing-notice'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const ValueKey('lead-90'))).dy),
      );
      expect(find.byKey(const ValueKey('lead-60')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lead-120')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          language == 'ko'
              ? '1분 30초'
              : language == 'en'
              ? '1 min 30 sec'
              : '1分30秒',
        ),
        findsOneWidget,
      );
      expect(find.text('12:25:00 JST'), findsOneWidget); // Default stays 2 min.
      if (language == 'ko' && const bool.fromEnvironment('ALERT_CAPTURE')) {
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-nagoya-booking.png'),
        );
      }
      await tester.ensureVisible(find.byKey(const ValueKey('lead-90')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lead-90')));
      await tester.pumpAndSettle();
      expect(find.text('12:25:30 JST'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lead-90')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      if (language == 'ko' && const bool.fromEnvironment('ALERT_CAPTURE')) {
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-nagoya-90-booking.png'),
        );
      }
      await tester.ensureVisible(
        find.byKey(const ValueKey('schedule-reservation')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('schedule-reservation')));
      await tester.pumpAndSettle();
      final call = calls.singleWhere((c) => c.method == 'schedule');
      expect(call.arguments['body'], contains(reference));
      // Nagoya12:02 -> Hongo12:27 departure reference -> 12:25:30 alert.
      expect(
        call.arguments['at'],
        DateTime.utc(2026, 12, 10, 3, 25, 30).millisecondsSinceEpoch,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Nagoya short section blocks booking at large text', (
    tester,
  ) async {
    await show(
      tester,
      nagoyaLine: true,
      language: 'ko',
      scale: 2,
      size: const Size(320, 800),
      clock: () => DateTime.utc(2026, 12, 9, 20),
    );
    for (final field in [('mita-from', 'NG-H-01'), ('mita-to', 'NG-H-02')]) {
      await tester.tap(find.byKey(ValueKey(field.$1)));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('timer-station-query')),
        field.$2,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('timer-station-${field.$2}')));
      await tester.pumpAndSettle();
    }
    final train = find
        .byWidgetPredicate(
          (w) => w is ListTile && w.key.toString().contains('train-'),
        )
        .first;
    await tester.ensureVisible(train);
    await tester.pumpAndSettle();
    await tester.tap(train);
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('schedule-reservation'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['ko', 'en', 'ja']) {
    for (final pair in [('K-13', 'K-08'), ('H-07', 'K-08'), ('N-01', 'N-14')]) {
      testWidgets('Fukuoka conservative booking $language $pair', (
        tester,
      ) async {
        final clock = DateTime.utc(2026, 12, 8, 0);
        await show(
          tester,
          fukuokaLines: true,
          language: language,
          dark: language == 'en',
          clock: () => clock,
          stationMode: language == 'ja'
              ? StationNameDisplayMode.japanese
              : null,
        );
        for (final field in [('mita-from', pair.$1), ('mita-to', pair.$2)]) {
          await tester.tap(find.byKey(ValueKey(field.$1)));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('timer-station-query')),
            field.$2,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(ValueKey('timer-station-${field.$2}')));
          await tester.pumpAndSettle();
        }
        expect(
          find.textContaining(
            language == 'ko'
                ? '추정 도착 시각 2분 전에'
                : language == 'en'
                ? 'Alerts are 2 minutes before estimated arrival'
                : '推定到着時刻の2分前に通知',
          ),
          findsOneWidget,
        );
        final train = find
            .byWidgetPredicate(
              (w) => w is ListTile && w.key.toString().contains('train-'),
            )
            .first;
        await tester.ensureVisible(train);
        await tester.tap(train);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('lead-120')), findsOneWidget);
        for (final seconds in [10, 20, 30, 60]) {
          expect(find.byKey(ValueKey('lead-$seconds')), findsNothing);
        }
        expect(
          find.text(
            language == 'ko'
                ? '추정 도착'
                : language == 'en'
                ? 'Estimated arrival'
                : '推定到着',
          ),
          findsOneWidget,
        );
        if (language == 'ko' &&
            pair.$1 == 'N-01' &&
            const bool.fromEnvironment('ALERT_CAPTURE')) {
          await expectLater(
            find.byType(Scaffold).first,
            matchesGoldenFile('goldens/alert-fukuoka-booking.png'),
          );
        }
        await tester.ensureVisible(
          find.byKey(const ValueKey('schedule-reservation')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('schedule-reservation')));
        await tester.pumpAndSettle();
        final scheduled = calls.where((c) => c.method == 'schedule');
        expect(scheduled, hasLength(1));
        final body = scheduled.single.arguments['body'] as String;
        expect(
          body,
          contains(
            language == 'ko'
                ? '추정 도착'
                : language == 'en'
                ? 'Estimated arrival'
                : '推定到着',
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'Fukuoka short section cannot reserve before departure; large text supported',
    (tester) async {
      await show(
        tester,
        fukuokaLines: true,
        language: 'ko',
        dark: false,
        scale: 2,
        size: const Size(320, 860),
        clock: () => DateTime.utc(2026, 12, 8),
      );
      for (final field in [('mita-from', 'K-09'), ('mita-to', 'K-10')]) {
        await tester.ensureVisible(find.byKey(ValueKey(field.$1)));
        await tester.tap(find.byKey(ValueKey(field.$1)));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          field.$2,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('timer-station-${field.$2}')));
        await tester.pumpAndSettle();
      }
      final train = find
          .byWidgetPredicate(
            (w) => w is ListTile && w.key.toString().contains('train-'),
          )
          .first;
      await tester.ensureVisible(train);
      await tester.pumpAndSettle();
      await tester.tap(train);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('schedule-reservation')),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('schedule-reservation')),
            )
            .onPressed,
        isNull,
      );
      expect(find.textContaining('2분 전 알림이 출발 전'), findsOneWidget);
      expect(calls.where((c) => c.method == 'schedule'), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['ko', 'en', 'ja']) {
    for (final codes in [('A-18', 'A-20'), ('E-38', 'E-01')]) {
      testWidgets('new line search and reservation $codes $language', (
        tester,
      ) async {
        await show(
          tester,
          allLines: true,
          language: language,
          dark: language != 'ko',
          stationMode: language == 'ja'
              ? StationNameDisplayMode.japanese
              : null,
        );
        for (final field in [('mita-from', codes.$1), ('mita-to', codes.$2)]) {
          await tester.tap(find.byKey(ValueKey(field.$1)));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('timer-station-query')),
            field.$2,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(ValueKey('timer-station-${field.$2}')));
          await tester.pumpAndSettle();
        }
        expect(find.byKey(const ValueKey('alert-route-hint')), findsNothing);
        if (language == 'ko' && const bool.fromEnvironment('ALERT_CAPTURE')) {
          await expectLater(
            find.byType(Scaffold).first,
            matchesGoldenFile('goldens/alert-expansion-${codes.$1}-search.png'),
          );
        }
        final train = find
            .byWidgetPredicate(
              (w) =>
                  w is ListTile &&
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('train-'),
            )
            .first;
        await tester.ensureVisible(train);
        await tester.tap(train);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('lead-30')));
        await tester.pumpAndSettle();
        if (language == 'ko' && const bool.fromEnvironment('ALERT_CAPTURE')) {
          await expectLater(
            find.byType(Scaffold).first,
            matchesGoldenFile(
              'goldens/alert-expansion-${codes.$1}-booking.png',
            ),
          );
        }
        await tester.ensureVisible(
          find.byKey(const ValueKey('schedule-reservation')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('schedule-reservation')));
        await tester.pumpAndSettle();
        expect(calls.where((c) => c.method == 'schedule'), hasLength(1));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Jimbocho is searchable by S-06 and offers both direct lines', (
    tester,
  ) async {
    await show(tester, bothLines: true);
    final query = find.byKey(const ValueKey('timer-station-query'));
    await tester.tap(find.byKey(const ValueKey('mita-from')));
    await tester.pumpAndSettle();
    await tester.enterText(query, 'S-06');
    await tester.pumpAndSettle();
    expect(find.text('Jimbocho'), findsOneWidget);
    for (final route in ['Toei.Mita', 'Toei.Shinjuku']) {
      final dot = tester.widget<DecoratedBox>(
        find.byKey(ValueKey('station-dot-I-10-$route')),
      );
      expect(
        (dot.decoration as BoxDecoration).color,
        alightingLineColors[route],
      );
    }
    expect(find.text('Mita Line'), findsOneWidget);
    expect(find.text('Shinjuku Line'), findsOneWidget);
    final sheetFinder = find.byKey(const ValueKey('timer-station-sheet'));
    final sheet = tester.widget<Material>(sheetFinder);
    expect(
      sheet.color,
      AppColors.toolRegionBackground(tester.element(sheetFinder)),
    );
    expect(sheet.borderRadius, isNull);
    expect(tester.getSize(sheetFinder).width, tester.view.physicalSize.width);
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && (w.data?.contains('S-06') ?? false),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('timer-station-I-10')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mita-to')));
    await tester.pumpAndSettle();
    expect(find.text('From Jimbocho'), findsOneWidget);
    await tester.enterText(query, 'xyz');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(query).controller!.text, isEmpty);
    await tester.enterText(query, 'Otemachi');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('timer-station-I-09')), findsOneWidget);
    await tester.enterText(query, 'Motoyawata');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('timer-station-S-21')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Shinjuku Line · Motoyawata'), findsWidgets);
    expect(find.textContaining('Mita Line ·'), findsNothing);
  });

  testWidgets('empty station fields align and test alarm is removed', (
    tester,
  ) async {
    await show(tester, size: const Size(844, 390), scale: 2);
    expect(find.text('Test alert in 10 seconds'), findsNothing);
    expect(find.byKey(const ValueKey('alert-route-hint')), findsOneWidget);
    final hintTitle = tester.widget<Text>(
      find.text('Choose your travel route'),
    );
    expect(hintTitle.style?.fontSize, 16);
    expect(hintTitle.style?.fontWeight, FontWeight.w600);
    expect(find.byKey(const ValueKey('alert-route-graphic')), findsOneWidget);
    final from = tester.getRect(find.byKey(const ValueKey('mita-from')));
    final to = tester.getRect(find.byKey(const ValueKey('mita-to')));
    expect(from.top, to.top);
    expect(from.height, to.height);
    expect(calls.where((c) => c.method == 'schedule'), isEmpty);
    await tester.tap(find.byKey(const ValueKey('mita-to')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a departure station first'), findsOneWidget);
    expect(find.byKey(const ValueKey('timer-station-query')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Choose a departure station first'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search basis uses a borderless sliding highlight', (
    tester,
  ) async {
    await show(tester, dark: false, disableAnimations: false);
    await tester.tap(find.text('From now'));
    await tester.pumpAndSettle();
    final track = tester.widget<Material>(
      find.byKey(const ValueKey('search-basis-track')),
    );
    expect(track.shape, isNull);
    final indicator = find.byKey(const ValueKey('search-basis-indicator'));
    expect(
      tester.widget<AnimatedAlign>(indicator).alignment,
      Alignment.centerLeft,
    );
    final highlight = find.descendant(
      of: indicator,
      matching: find.byType(DecoratedBox),
    );
    final before = tester.getRect(highlight);
    expect(before.height, greaterThanOrEqualTo(44));
    await tester.tap(find.byKey(const ValueKey('search-basis-arrival')));
    await tester.pump();
    expect(
      tester.widget<AnimatedAlign>(indicator).alignment,
      Alignment.centerRight,
    );
    await tester.pump(const Duration(milliseconds: 110));
    final middle = tester.getRect(highlight);
    await tester.pumpAndSettle();
    final after = tester.getRect(highlight);
    expect(middle.left, greaterThan(before.left));
    expect(middle.left, lessThan(after.left));
    expect(after.size, before.size);
    expect(tester.takeException(), isNull);
  });

  Future<void> resume(WidgetTester tester) async {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('pending alert warns when notifications are off and recovers', (
    tester,
  ) async {
    active = {
      'at': now.add(const Duration(minutes: 4)).millisecondsSinceEpoch,
      'body': 'Otemachi',
    };
    await show(tester);
    expect(find.text('Scheduled'), findsOneWidget);

    issue = 'notifications';
    await resume(tester);
    expect(find.text('Scheduled'), findsNothing);
    expect(find.text('Alert blocked'), findsOneWidget);
    expect(find.textContaining('Notifications are off.'), findsOneWidget);
    await tester.tap(find.text('Manage alarm permissions'));
    await tester.pumpAndSettle();
    expect(calls.lastWhere((call) => call.method == 'permission').arguments, {
      'kind': 'notifications',
    });

    issue = null;
    await resume(tester);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Alert blocked'), findsNothing);
    expect(find.text('Manage alarm permissions'), findsNothing);
    expect(calls.where((call) => call.method == 'schedule'), isEmpty);

    active = null;
    interruption = 'notifications';
    await resume(tester);
    expect(
      find.textContaining('The scheduled alert was missed'),
      findsOneWidget,
    );
    expect(find.text('Alert scheduled'), findsNothing);
  });

  testWidgets('canceled exact alarm tells the user to schedule again', (
    tester,
  ) async {
    issue = 'exact';
    interruption = 'exact';
    await show(tester);
    expect(find.textContaining('canceled the alert'), findsOneWidget);
    expect(find.text('Alert scheduled'), findsNothing);
    expect(find.text('Manage alarm permissions'), findsOneWidget);

    issue = null;
    await resume(tester);
    expect(find.textContaining('canceled the alert'), findsOneWidget);
    expect(find.text('Manage alarm permissions'), findsNothing);
    expect(calls.where((call) => call.method == 'schedule'), isEmpty);
  });

  testWidgets(
    'selects stations in order, shows trains immediately and reserves 30 seconds early',
    (tester) async {
      await show(tester);
      Future<void> select(String field, String label, String code) async {
        await tester.tap(find.byKey(ValueKey(field)));
        await tester.pumpAndSettle();
        final query = find.byKey(const ValueKey('timer-station-query'));
        await tester.enterText(query, label);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('timer-station-$code')));
        await tester.pumpAndSettle();
      }

      expect(
        tester.widget<InkWell>(find.byKey(const ValueKey('mita-to'))).onTap,
        isNotNull,
      );
      await select('mita-from', 'Mita', 'I-04');
      expect(find.byKey(const ValueKey('alert-route-hint')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('alighting-direct-help')));
      await tester.pumpAndSettle();
      expect(find.textContaining('without transferring'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await select('mita-to', 'Otemachi', 'I-09');
      expect(find.byKey(const ValueKey('alert-route-hint')), findsNothing);
      expect(find.byKey(const ValueKey('alert-route-graphic')), findsNothing);
      expect(find.text('Choose a train'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Choose a train')).style?.fontSize,
        20,
      );
      expect(find.text('Departure'), findsOneWidget);
      expect(find.text('Arrival'), findsOneWidget);
      final firstTime = tester.widget<Text>(
        find
            .byWidgetPredicate((w) => w is Text && w.style?.fontSize == 22)
            .first,
      );
      expect(firstTime.style?.fontWeight, FontWeight.w600);
      expect(find.text('Trains with no transfers'), findsNothing);
      final firstTrain = find
          .byWidgetPredicate(
            (w) =>
                w is ListTile &&
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('train-'),
          )
          .first;
      expect(
        tester.widget<ListTile>(firstTrain).contentPadding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      );
      await tester.tap(find.text('From now'));
      await tester.pumpAndSettle();
      FixedExtentScrollController wheel(String key) =>
          tester
                  .widget<ListWheelScrollView>(
                    find.descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(ListWheelScrollView),
                    ),
                  )
                  .controller!
              as FixedExtentScrollController;
      wheel('departure-hour').jumpToItem(9);
      wheel('departure-minute').jumpToItem(3);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Apply'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      final departure = find.text('09:03').first;
      await tester.ensureVisible(departure);
      await tester.pumpAndSettle();
      await tester.tap(departure);
      await tester.pumpAndSettle();
      final lead = find.byKey(const ValueKey('lead-30'));
      await tester.ensureVisible(lead);
      await tester.pumpAndSettle();
      await tester.tap(lead);
      await tester.pumpAndSettle();
      expect(find.textContaining('09:10:30 JST'), findsOneWidget);
      final reserve = find.text('Schedule alert');
      await tester.ensureVisible(reserve);
      await tester.pumpAndSettle();
      await tester.tap(reserve);
      await tester.pumpAndSettle();
      final call = calls.lastWhere((c) => c.method == 'schedule');
      expect(
        call.arguments['at'],
        DateTime.utc(2026, 11, 30, 0, 10, 30).millisecondsSinceEpoch,
      );
      expect(call.arguments['body'], contains('Otemachi'));
      expect(find.text('Scheduled'), findsOneWidget);
      expect(find.byKey(const ValueKey('mita-from')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('edit-reservation')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mita-from')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-reservations')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('cancel-reservation')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cancel-reservation')));
      await tester.pumpAndSettle();
      expect(active, isNull);
      expect(find.text('Search stations'), findsNWidgets(2));
      expect(find.text('Alarm canceled.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Alarm canceled.'), findsNothing);
    },
  );

  Future<void> chooseFirstTrip(WidgetTester tester) async {
    for (final (field, code) in [('mita-from', 'I-04'), ('mita-to', 'I-09')]) {
      await tester.tap(find.byKey(ValueKey(field)));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('timer-station-query')),
        code,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('timer-station-$code')));
      await tester.pumpAndSettle();
    }
    final train = find
        .byWidgetPredicate(
          (w) =>
              w is ListTile &&
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('train-'),
        )
        .first;
    await tester.ensureVisible(train);
    await tester.pumpAndSettle();
    await tester.tap(train);
    await tester.pumpAndSettle();
  }

  void seedTwoReservations() {
    final at = now.add(const Duration(minutes: 3)).millisecondsSinceEpoch;
    active = {'id': 'one', 'at': at, 'body': 'Mita → Otemachi'};
    extraReservations.add({
      'id': 'two',
      'at': at,
      'body': 'Shinjuku → Jimbocho',
    });
  }

  for (final language in ['ko', 'en', 'ja']) {
    for (final systemBack in [false, true]) {
      testWidgets(
        'reservation back returns to search preserving bookings $language system=$systemBack',
        (tester) async {
          seedTwoReservations();
          await show(tester, language: language);
          expect(find.byKey(const ValueKey('reservation-one')), findsOneWidget);
          Future<void> back() async {
            if (systemBack) {
              await tester.binding.handlePopRoute();
            } else {
              await tester.tap(find.byType(BackButton));
            }
            await tester.pumpAndSettle();
          }

          await back();
          expect(find.byKey(const ValueKey('mita-from')), findsOneWidget);
          expect(find.byKey(const ValueKey('mita-to')), findsOneWidget);
          await chooseFirstTrip(tester);
          await back(); // Existing booking → train search back behavior.
          final from = tester.widget(find.byKey(const ValueKey('mita-from')));
          final to = tester.widget(find.byKey(const ValueKey('mita-to')));
          final fromText = find.descendant(
            of: find.byWidget(from),
            matching: find.byType(Text),
          );
          final beforeFrom = tester
              .widgetList<Text>(fromText)
              .map((t) => t.data)
              .toList();
          final beforeTo = tester
              .widgetList<Text>(
                find.descendant(
                  of: find.byWidget(to),
                  matching: find.byType(Text),
                ),
              )
              .map((t) => t.data)
              .toList();
          await tester.tap(find.byKey(const ValueKey('open-reservations')));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('reservation-one')), findsOneWidget);
          await back();
          expect(
            tester
                .widgetList<Text>(
                  find.descendant(
                    of: find.byKey(const ValueKey('mita-from')),
                    matching: find.byType(Text),
                  ),
                )
                .map((t) => t.data)
                .toList(),
            beforeFrom,
          );
          expect(
            tester
                .widgetList<Text>(
                  find.descendant(
                    of: find.byKey(const ValueKey('mita-to')),
                    matching: find.byType(Text),
                  ),
                )
                .map((t) => t.data)
                .toList(),
            beforeTo,
          );
          expect(active!['id'], 'one');
          expect(extraReservations.single['id'], 'two');
          expect(
            calls.where((c) => c.method == 'cancel' || c.method == 'schedule'),
            isEmpty,
          );
        },
      );
    }
  }

  testWidgets(
    'multiple reservations add and cancel by ID without replacing others',
    (tester) async {
      seedTwoReservations();
      await show(tester);
      expect(find.byKey(const ValueKey('reservation-one')), findsOneWidget);
      expect(find.byKey(const ValueKey('reservation-two')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('cancel-reservation')).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cancel-reservation')).first);
      await tester.pumpAndSettle();
      expect(calls.lastWhere((c) => c.method == 'cancel').arguments, {
        'id': 'one',
      });
      expect(active!['id'], 'two');
      final add = find.byKey(const ValueKey('add-reservation'));
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Search stations'), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('open-reservations')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('reservation-two')), findsOneWidget);
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      await chooseFirstTrip(tester);
      final reserve = find.byKey(const ValueKey('schedule-reservation'));
      await tester.ensureVisible(reserve);
      await tester.pumpAndSettle();
      await tester.tap(reserve);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('reservation-two')), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-reservation')), findsNWidgets(2));
      expect(
        (calls.lastWhere((c) => c.method == 'schedule').arguments as Map)
            .containsKey('replaceId'),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed replacement preserves both reservations and retry replaces only one',
    (tester) async {
      seedTwoReservations();
      await show(tester);
      await tester.tap(find.byKey(const ValueKey('edit-reservation')).first);
      await tester.pumpAndSettle();
      await chooseFirstTrip(tester);
      final reserve = find.byKey(const ValueKey('schedule-reservation'));
      await tester.ensureVisible(reserve);
      await tester.pumpAndSettle();
      scheduleStatus = 'exact';
      await tester.tap(reserve);
      await tester.pumpAndSettle();
      expect(active!['id'], 'one');
      expect(extraReservations.single['id'], 'two');
      expect(find.textContaining('Allow Alarms & reminders'), findsOneWidget);
      scheduleStatus = 'ok';
      await tester.ensureVisible(reserve);
      await tester.pumpAndSettle();
      await tester.tap(reserve);
      await tester.pumpAndSettle();
      expect(
        calls.lastWhere((c) => c.method == 'schedule').arguments['replaceId'],
        'one',
      );
      expect(find.byKey(const ValueKey('reservation-two')), findsOneWidget);
      expect(find.byKey(const ValueKey('reservation-one')), findsNothing);
      expect(find.byKey(const ValueKey('edit-reservation')), findsNWidgets(2));
    },
  );

  testWidgets(
    'arrival time mode displays last departure before requested arrival',
    (tester) async {
      await show(tester);
      await tester.tap(find.text('From now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arrive by'));
      await tester.pumpAndSettle();
      FixedExtentScrollController wheel(String key) =>
          tester
                  .widget<ListWheelScrollView>(
                    find.descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(ListWheelScrollView),
                    ),
                  )
                  .controller!
              as FixedExtentScrollController;
      wheel('departure-hour').jumpToItem(9);
      wheel('departure-minute').jumpToItem(11);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Arrive by · 2026-11-30 09:11'),
        findsOneWidget,
      );
      await chooseFirstTrip(tester);
      expect(find.text('09:03'), findsOneWidget);
      expect(find.text('09:11'), findsOneWidget);
    },
  );

  testWidgets(
    'wheel date crosses month in JST and dismissal preserves selection',
    (tester) async {
      await show(tester);
      await tester.tap(find.text('From now'));
      await tester.pumpAndSettle();
      FixedExtentScrollController controller(String key) =>
          tester
                  .widget<ListWheelScrollView>(
                    find.descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(ListWheelScrollView),
                    ),
                  )
                  .controller!
              as FixedExtentScrollController;
      final date = controller('departure-date');
      date.jumpToItem(date.selectedItem + 1);
      controller('departure-hour').jumpToItem(0);
      controller('departure-minute').jumpToItem(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('2026-12-01 00:01 JST'), findsOneWidget);
      await tester.tap(find.text('2026-12-01 00:01 JST'));
      await tester.pumpAndSettle();
      controller('departure-hour').jumpToItem(23);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('2026-12-01 00:01 JST'), findsOneWidget);
      await tester.tap(find.text('2026-12-01 00:01 JST'));
      await tester.pumpAndSettle();
      expect(controller('departure-hour').selectedItem, 0);
      await tester.tap(find.text('Use current time'));
      await tester.pumpAndSettle();
      expect(find.text('From now'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (language, mode, headsign) in [
    ('ko', StationNameDisplayMode.korean, '에비나'),
    ('en', StationNameDisplayMode.english, 'Ebina'),
    ('ja', StationNameDisplayMode.japanese, '海老名'),
    ('en', StationNameDisplayMode.both, '에비나 (海老名)'),
    ('en', StationNameDisplayMode.japaneseEnglish, '海老名 (Ebina)'),
  ]) {
    testWidgets('Mita through headsign follows station mode $mode', (
      tester,
    ) async {
      await show(
        tester,
        language: language,
        stationMode: mode,
        clock: () => DateTime.utc(2026, 12, 8, 1, 12),
      );
      for (final (field, code) in [
        ('mita-from', 'I-05'),
        ('mita-to', 'I-04'),
      ]) {
        await tester.tap(find.byKey(ValueKey(field)));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          code,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('timer-station-$code')));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining(headsign), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('large text booking and time sheet $language', (tester) async {
      await show(
        tester,
        language: language,
        scale: 2,
        size: const Size(360, 800),
      );
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('departure-hour')), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(
        tester.element(find.byKey(const ValueKey('departure-date'))),
      ).pop();
      await tester.pumpAndSettle();
      for (final (field, code) in [
        ('mita-from', 'I-04'),
        ('mita-to', 'I-09'),
      ]) {
        await tester.tap(find.byKey(ValueKey(field)));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          code,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('timer-station-$code')));
        await tester.pumpAndSettle();
      }
      final train = find
          .byWidgetPredicate(
            (w) =>
                w is ListTile &&
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('train-'),
          )
          .first;
      await tester.ensureVisible(train);
      await tester.pumpAndSettle();
      await tester.tap(train);
      await tester.pumpAndSettle();
      final lead = find.byKey(const ValueKey('lead-20'));
      await tester.ensureVisible(lead);
      await tester.pumpAndSettle();
      await tester.tap(lead);
      await tester.pumpAndSettle();
      final reserve = find.byKey(const ValueKey('schedule-reservation'));
      await tester.ensureVisible(reserve);
      await tester.pumpAndSettle();
      await tester.tap(reserve);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-reservation')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
      'ticket visual ko dark=$dark',
      (tester) async {
        await show(
          tester,
          dark: dark,
          language: 'ko',
          size: const Size(390, 844),
        );
        Future<void> choose(String field, String code) async {
          await tester.tap(find.byKey(ValueKey(field)));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('timer-station-query')),
            code,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(ValueKey('timer-station-$code')));
          await tester.pumpAndSettle();
        }

        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-empty-ko-$dark.png'),
        );
        await tester.tap(find.text('지금 이후'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/alert-time-ko-$dark.png'),
        );
        await tester.tap(find.byTooltip('닫기'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mita-from')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-picker-ko-$dark.png'),
        );
        Navigator.of(tester.element(find.byType(TextField))).pop();
        await tester.pumpAndSettle();
        await choose('mita-from', 'I-04');
        await choose('mita-to', 'I-09');
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-search-ko-$dark.png'),
        );
        final train = find
            .byWidgetPredicate(
              (widget) =>
                  widget is ListTile &&
                  widget.key is ValueKey<String> &&
                  (widget.key! as ValueKey<String>).value.startsWith('train-'),
            )
            .first;
        expect(tester.getSize(train).height, inInclusiveRange(48, 100));
        await tester.ensureVisible(train);
        await tester.pumpAndSettle();
        await tester.tap(train);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('lead-30')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-booking-ko-$dark.png'),
        );
        final reserve = find.text('알림 예약');
        await tester.ensureVisible(reserve);
        await tester.pumpAndSettle();
        await tester.tap(reserve);
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold).first,
          matchesGoldenFile('goldens/alert-reserved-ko-$dark.png'),
        );
        expect(tester.takeException(), isNull);
      },
      skip: !const bool.fromEnvironment('ALERT_CAPTURE'),
    );
  }
}
