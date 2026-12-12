import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/hanzomon_metadata.g.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/protected_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/settings/presentation/timetable_terms_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

// Synthetic service, not a copy of any complete operator timetable.
String synthetic({String route = 'TokyoMetro.Hanzomon'}) => jsonEncode({
  'schema': 1,
  'route': route,
  'timezone': 'Asia/Tokyo',
  'version': 'synthetic',
  'sourceSha256': 'test',
  'from': 20260919,
  'to': 20270312,
  'stations': [
    for (var i = 1; i <= 14; i++)
      [
        'Z-${i.toString().padLeft(2, '0')}',
        [
          '渋谷',
          '表参道',
          '青山一丁目',
          '永田町',
          '半蔵門',
          '九段下',
          '神保町',
          '大手町',
          '三越前',
          '水天宮前',
          '清澄白河',
          '住吉',
          '錦糸町',
          '押上',
        ][i - 1],
      ],
  ],
  'calendar': [
    ['0', 20260919, 20270312, 127],
  ],
  'exceptions': [],
  'unverified': [20261229],
  'trips': [
    [
      'synthetic',
      '0',
      0,
      '押上',
      0,
      [
        for (var i = 0; i < 14; i++) ...[
          540 + i * 2,
          540 + i * 2,
          i == 0
              ? 1
              : i == 13
              ? 2
              : 3,
        ],
      ],
    ],
  ],
});

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const capture = bool.fromEnvironment('ODPT_CAPTURE');
  setUpAll(() async {
    if (capture && Platform.isWindows) {
      await (FontLoader('OdptPreview')..addFont(
            File(
              'C:/Windows/Fonts/malgun.ttf',
            ).readAsBytes().then(ByteData.sublistView),
          ))
          .load();
    }
  });
  tearDown(
    () => messenger.setMockMethodCallHandler(
      ProtectedTimetableRepository.channel,
      null,
    ),
  );

  test('protected load is memory-cached, fixed-method and lazy', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(ProtectedTimetableRepository.channel, (
      call,
    ) async {
      calls++;
      expect(call.method, 'hanzomon');
      expect(call.arguments, isNull);
      return synthetic();
    });
    final repository = ProtectedTimetableRepository();
    expect(calls, 0);
    expect(repository.load(), same(repository.load()));
    final t = await repository.load();
    expect(calls, 1);
    expect(t.stations.length, 14);
    expect(await repository.load(), same(t));
  });

  test(
    'failed authentication, null and wrong route fail closed and allow retry',
    () async {
      var attempt = 0;
      messenger.setMockMethodCallHandler(ProtectedTimetableRepository.channel, (
        _,
      ) async {
        return switch (attempt++) {
          0 => throw PlatformException(code: 'TIMETABLE_UNAVAILABLE'),
          1 => null,
          2 => synthetic(route: 'Toei.Mita'),
          _ => synthetic(),
        };
      });
      final r = ProtectedTimetableRepository();
      await expectLater(r.load(), throwsA(isA<PlatformException>()));
      await expectLater(r.load(), throwsFormatException);
      await expectLater(r.load(), throwsFormatException);
      expect((await r.load()).route, 'TokyoMetro.Hanzomon');
    },
  );

  test(
    'Metro interchange canonicalization still excludes transfer journeys',
    () async {
      final mita = await MitaTimetableRepository().load();
      final shinjuku = await MitaTimetableRepository(
        path: MitaTimetableRepository.shinjukuAssetPath,
      ).load();
      final network = ToeiAlertTimetables([
        mita,
        shinjuku,
        MitaTimetable.fromJson(synthetic()),
      ]);
      for (final id in ['I-10', 'I-09', 'S-05', 'S-13']) {
        expect(
          network.stationLines(id).map((e) => e.route),
          contains('TokyoMetro.Hanzomon'),
        );
        expect(network.destinationsFrom(id), contains('Z-01'));
      }
      expect(network.destinationsFrom('Z-01'), isNot(contains('I-01')));
      expect(network.stations.where((s) => s.japanese == '神保町').length, 1);
    },
  );

  final hasLocalSource = File(
    'tool/.cache/alighting_timer/hanzomon/source.json',
  ).existsSync();
  test(
    'real GTFS: both directions, holiday, midnight, date gates and arrival-by',
    () {
      final result = Process.runSync('python', [
        '-X',
        'utf8',
        'tool/build_hanzomon_model.py',
      ], stdoutEncoding: utf8);
      expect(result.exitCode, 0);
      final raw = jsonDecode(result.stdout as String) as Map<String, dynamic>;
      final t = MitaTimetable.fromJson(result.stdout as String);
      DateTime jst(int d, int h, int m) => DateTime.utc(2026, 12, d, h - 9, m);
      for (final day in [9, 12, 23]) {
        for (final pair in [('Z-01', 'Z-14'), ('Z-14', 'Z-01')]) {
          final found = t.search(
            fromCode: pair.$1,
            toCode: pair.$2,
            notBefore: jst(day, 9, 0),
          );
          expect(found.journeys, isNotEmpty);
          for (final journey in found.journeys) {
            expect(journey.arrivalUtc.isAfter(journey.departureUtc), isTrue);
          }
          final by = t.search(
            fromCode: pair.$1,
            toCode: pair.$2,
            notBefore: jst(day, 12, 0),
            arriveBy: true,
          );
          expect(by.journeys, isNotEmpty);
          expect(
            by.journeys.every((j) => !j.arrivalUtc.isAfter(jst(day, 12, 0))),
            isTrue,
          );
        }
      }
      expect(
        t
            .search(fromCode: 'Z-01', toCode: 'Z-14', notBefore: jst(29, 9, 0))
            .status,
        MitaSearchStatus.unverifiedDate,
      );
      expect(
        t
            .search(
              fromCode: 'Z-01',
              toCode: 'Z-14',
              notBefore: DateTime.utc(
                t.validThroughJst ~/ 10000,
                (t.validThroughJst ~/ 100) % 100,
                t.validThroughJst % 100 + 1,
              ),
            )
            .status,
        MitaSearchStatus.outsideFeed,
      );
      final afterMidnight = (raw['trips'] as List).cast<List>().firstWhere(
        (r) => (r[5] as List).first >= 1440,
      );
      final times = (afterMidnight[5] as List).cast<int>();
      final first = afterMidnight[4] as int,
          delta = afterMidnight[2] == 0 ? 1 : -1;
      final date = afterMidnight[1] == '0' ? 9 : 13;
      final found = t.search(
        fromCode: t.stations[first].code,
        toCode: t.stations[first + delta].code,
        notBefore: jst(date, 0, times[1] - 1440),
      );
      expect(
        found.journeys.any(
          (j) =>
              j.tripId == afterMidnight[0] &&
              j.serviceDateJst == 20261200 + date - 1,
        ),
        isTrue,
      );
    },
    skip: !hasLocalSource,
  );

  for (final locale in ['ko', 'en', 'ja']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'terms $locale $brightness large text is scrollable and scoped',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme:
                  (brightness == Brightness.light
                          ? AppTheme.light
                          : AppTheme.dark)
                      .copyWith(
                        appBarTheme:
                            (brightness == Brightness.light
                                    ? AppTheme.light
                                    : AppTheme.dark)
                                .appBarTheme
                                .copyWith(
                                  titleTextStyle:
                                      (brightness == Brightness.light
                                              ? AppTheme.light
                                              : AppTheme.dark)
                                          .appBarTheme
                                          .titleTextStyle
                                          ?.copyWith(
                                            fontFamily: capture
                                                ? 'OdptPreview'
                                                : null,
                                          ),
                                ),
                        textTheme:
                            (brightness == Brightness.light
                                    ? AppTheme.light
                                    : AppTheme.dark)
                                .textTheme
                                .apply(
                                  fontFamily: capture ? 'OdptPreview' : null,
                                ),
                      ),
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: child!,
              ),
              home: const TimetableTermsPage(),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(SelectableText), findsWidgets);
          if (capture && locale == 'ko') {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byType(RepaintBoundary).first,
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage(pixelRatio: 2);
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File(
                'test/features/alighting_timer/goldens/odpt-terms-${brightness.name}.png',
              ).writeAsBytes(png!.buffer.asUint8List());
              image.dispose();
            });
          }
          Finder paragraph(String value) => find.byWidgetPredicate((w) {
            if (w is! SelectableText || !(w.data?.contains(value) ?? false)) {
              return false;
            }
            final data = w.data!;
            return value == hanzomonValidThrough
                ? data.startsWith('시간표 변경') ||
                      data.startsWith('Timetable changes') ||
                      data.startsWith('時刻表の変更')
                : data.contains('한조몬선 GTFS') ||
                      data.contains('Hanzomon GTFS') ||
                      data.contains('半蔵門線GTFS');
          });
          await tester.scrollUntilVisible(
            paragraph(hanzomonRetrievedAtJst),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(paragraph(hanzomonRetrievedAtJst), findsWidgets);
          expect(paragraph(hanzomonFeedVersion), findsWidgets);
          await tester.scrollUntilVisible(
            paragraph(hanzomonValidThrough),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(paragraph(hanzomonValidThrough), findsWidgets);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -2500),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
    testWidgets('Hanzomon station setting and train selection $locale', (
      tester,
    ) async {
      messenger.setMockMethodCallHandler(
        MitaTimerPage.alarmChannel,
        (_) async => {'reservations': []},
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          MitaTimerPage.alarmChannel,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MitaTimerPage(
            stationNameDisplayMode: switch (locale) {
              'ko' => StationNameDisplayMode.korean,
              'en' => StationNameDisplayMode.english,
              _ => StationNameDisplayMode.japanese,
            },
            loadTimetables: () async => [MitaTimetable.fromJson(synthetic())],
            now: () => DateTime.utc(2026, 12, 9, 0),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Open departure picker, verifying localized names rather than Japanese fallback.
      await tester.tap(find.byKey(const ValueKey('mita-from')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Alphabetic browsing need not initially build the Shibuya row.
      await tester.enterText(
        find.byKey(const ValueKey('timer-station-query')),
        switch (locale) {
          'ko' => '시부야',
          'en' => 'Shibuya',
          _ => '渋谷',
        },
      );
      await tester.pumpAndSettle();
      expect(
        find.text(switch (locale) {
          'ko' => '시부야',
          'en' => 'Shibuya',
          _ => '渋谷',
        }),
        findsWidgets,
      );
      await tester.tap(
        find.text(switch (locale) {
          'ko' => '시부야',
          'en' => 'Shibuya',
          _ => '渋谷',
        }).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mita-to')));
      await tester.pumpAndSettle();
      final destination = switch (locale) {
        'ko' => '아오야마잇초메',
        'en' => 'Aoyama-itchome',
        _ => '青山一丁目',
      };
      await tester.enterText(
        find.byKey(const ValueKey('timer-station-query')),
        destination,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(destination).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('09:00').first);
      await tester.tap(find.text('09:00').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lead-30')), findsOneWidget);
      expect(
        find.text(switch (locale) {
          'ko' => '한조몬선',
          'en' => 'Hanzomon Line',
          _ => '半蔵門線',
        }),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
