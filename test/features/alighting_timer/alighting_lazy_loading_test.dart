import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_station_catalog.g.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_timetable_loader.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

MitaTimetable synthetic(
  String route,
  List<List<String>> stops, {
  bool metadata = false,
}) => MitaTimetable.fromJson(
  jsonEncode({
    'schema': 1,
    'route': route,
    'timezone': 'Asia/Tokyo',
    'version': 'synthetic',
    'sourceSha256': 'test',
    'from': 20260101,
    'to': 20271231,
    'stations': stops,
    'calendar': [
      ['all', 20260101, 20271231, 127],
    ],
    'exceptions': [],
    'unverified': [],
    'trips': metadata
        ? []
        : [
            [
              'synthetic-$route',
              'all',
              0,
              stops.last[1],
              0,
              [
                for (var i = 0; i < stops.length; i++) ...[
                  540 + 4 * i,
                  540 + 4 * i,
                  i == 0
                      ? 1
                      : i == stops.length - 1
                      ? 2
                      : 3,
                ],
              ],
            ],
          ],
  }),
);
const mitaStops = [
  ['I-09', '大手町'],
  ['I-10', '神保町'],
  ['I-11', '水道橋'],
];
const hanzomonStops = [
  ['Z-07', '神保町'],
  ['Z-08', '大手町'],
  ['Z-09', '三越前'],
];
const asakusaStops = [
  ['A-01', '西馬込'],
  ['A-02', '馬込'],
];

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('ALIGHTING_LAZY_CAPTURE');
  final mita = synthetic('Toei.Mita', mitaStops);
  final hanzomon = synthetic('TokyoMetro.Hanzomon', hanzomonStops);
  final asakusa = synthetic('Toei.Asakusa', asakusaStops);
  final catalog = ToeiAlertTimetables([
    synthetic('Toei.Mita', mitaStops, metadata: true),
    synthetic('TokyoMetro.Hanzomon', hanzomonStops, metadata: true),
    synthetic('Toei.Asakusa', asakusaStops, metadata: true),
  ]);
  setUpAll(() async {
    if (capture && Platform.isWindows) {
      await (FontLoader('LazyPreview')..addFont(
            File(
              'C:/Windows/Fonts/malgun.ttf',
            ).readAsBytes().then(ByteData.sublistView),
          ))
          .load();
      await (FontLoader('MaterialIcons')..addFont(
            File(
              'C:/Users/yohan/Desktop/project/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
            ).readAsBytes().then(ByteData.sublistView),
          ))
          .load();
    }
  });
  setUp(
    () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MitaTimerPage.alarmChannel,
      (_) async => {'reservations': []},
    ),
  );
  tearDown(
    () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MitaTimerPage.alarmChannel,
      null,
    ),
  );

  test(
    'bundled catalog is small, contains all 18 routes but no timetable/calendar rows',
    () {
      final clock = Stopwatch()..start();
      final source = AlightingTimetableLoader.bundled();
      final metadataTime = clock.elapsedMicroseconds;
      expect(alightingStationCatalogJson.length, 18);
      expect(alightingStationCatalogJson.join().length, lessThan(50000));
      for (final row in alightingStationCatalogJson) {
        final decoded = jsonDecode(row) as Map;
        for (final key in ['trips', 'calendar', 'exceptions']) {
          expect(decoded[key], isEmpty);
        }
        expect(row, isNot(contains('ODPT_ACCESS_TOKEN')));
      }
      expect(source.catalog.stations, isNotEmpty);
      expect(source.catalog.destinationsFrom('I-10'), contains('Z-01'));
      // A reproducible host measurement, not a claim about Android frame latency.
      // ignore: avoid_print
      print(
        'Picker metadata construction: $metadataTime us; initial timetable reads: 0',
      );
    },
  );
  test(
    'origin-only prefetch; pair joins only shared route and does not wait for unrelated prefetch',
    () async {
      final pendingMita = Completer<MitaTimetable>(),
          pendingH = Completer<MitaTimetable>();
      final calls = <String>[];
      final source = AlightingTimetableLoader(
        catalog: catalog,
        loadRoute: (route) {
          calls.add(route);
          return route == 'Toei.Mita' ? pendingMita.future : pendingH.future;
        },
      );
      expect(calls, isEmpty);
      final prefetch = source.prefetchFrom('I-10');
      expect(calls, unorderedEquals(['Toei.Mita', 'TokyoMetro.Hanzomon']));
      final selected = source.loadPair('I-10', 'I-11');
      pendingMita.complete(mita);
      final result = await selected;
      expect(result.stationLines('I-10').map((l) => l.route), ['Toei.Mita']);
      expect(pendingH.isCompleted, isFalse);
      expect(calls.length, 2);
      pendingH.complete(hanzomon);
      await prefetch;
      await source.loadPair('I-09', 'I-11');
      expect(calls.length, 2);
    },
  );
  test(
    'partial failure keeps usable common line, retries only failed route; unsupported pairs do no I/O',
    () async {
      final calls = <String, int>{};
      var ready = false;
      final source = AlightingTimetableLoader(
        catalog: catalog,
        loadRoute: (route) async {
          calls[route] = (calls[route] ?? 0) + 1;
          if (route == 'TokyoMetro.Hanzomon' && !ready) {
            throw StateError('synthetic failure');
          }
          return route == 'Toei.Mita' ? mita : hanzomon;
        },
      );
      final result = await source.loadPair('I-09', 'I-10');
      expect(result.unavailableRoutes, {'TokyoMetro.Hanzomon'});
      expect(
        result
            .search(
              fromCode: 'I-09',
              toCode: 'I-10',
              notBefore: DateTime.utc(2026, 12, 10),
            )
            .journeys,
        isNotEmpty,
      );
      ready = true;
      final retry = await source.loadPair('I-09', 'I-10');
      expect(retry.unavailableRoutes, isEmpty);
      expect(calls, {'Toei.Mita': 1, 'TokyoMetro.Hanzomon': 2});
      await expectLater(source.loadPair('I-09', 'A-01'), throwsArgumentError);
      expect(calls.length, 2);
    },
  );
  test(
    'prefetch failure is handled, complete failure can retry and wrong route never gets cached',
    () async {
      var attempt = 0;
      final source = AlightingTimetableLoader(
        catalog: catalog,
        loadRoute: (_) async {
          attempt++;
          if (attempt < 3) throw StateError('synthetic failure');
          return attempt == 3 ? asakusa : mita;
        },
      );
      await source.prefetchFrom('I-11');
      await expectLater(source.loadPair('I-09', 'I-11'), throwsStateError);
      await expectLater(source.loadPair('I-09', 'I-11'), throwsStateError);
      expect(
        (await source.loadPair('I-09', 'I-11')).unavailableRoutes,
        isEmpty,
      );
      expect(attempt, 4);
    },
  );

  Future<void> choose(
    WidgetTester tester,
    String key,
    String label, {
    bool pending = false,
  }) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('timer-station-query')),
      label,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    if (pending) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    } else {
      await tester.pumpAndSettle();
    }
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('lazy-preview')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        'test/features/alighting_timer/goldens/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final dark in [false, true]) {
    for (final locale in ['ko', 'en', 'ja']) {
      testWidgets('immediate shell and scoped loading $locale dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final pending = Completer<MitaTimetable>(), calls = <String>[];
        final source = AlightingTimetableLoader(
          catalog: catalog,
          loadRoute: (route) {
            calls.add(route);
            return pending.future;
          },
        );
        final theme = dark ? AppTheme.dark : AppTheme.light;
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: theme.copyWith(
              textTheme: theme.textTheme.apply(
                fontFamily: capture ? 'LazyPreview' : null,
              ),
              appBarTheme: theme.appBarTheme.copyWith(
                titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                  fontFamily: capture ? 'LazyPreview' : null,
                ),
              ),
            ),
            home: RepaintBoundary(
              key: const ValueKey('lazy-preview'),
              child: MitaTimerPage(
                timetableLoader: source,
                stationNameDisplayMode: switch (locale) {
                  'ko' => StationNameDisplayMode.korean,
                  'en' => StationNameDisplayMode.english,
                  _ => StationNameDisplayMode.japanese,
                },
                now: () => DateTime.utc(2026, 12, 10),
              ),
            ),
          ),
        );
        // The shell must be present in the FIRST frame, not after a timetable future.
        expect(find.byKey(const ValueKey('mita-from')), findsOneWidget);
        expect(find.byKey(const ValueKey('mita-to')), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(calls, isEmpty);
        await tester.pumpAndSettle();
        if (locale == 'ko') {
          await screenshot(tester, 'lazy-entry-${dark ? 'dark' : 'light'}');
        }
        final origin = switch (locale) {
          'ko' => '스이도바시',
          'en' => 'Suidobashi',
          _ => '水道橋',
        };
        final destination = switch (locale) {
          'ko' => '오테마치',
          'en' => 'Otemachi',
          _ => '大手町',
        };
        await choose(tester, 'mita-from', origin);
        expect(calls, ['Toei.Mita']);
        expect(pending.isCompleted, isFalse);
        expect(
          find.byKey(const ValueKey('selected-timetable-loading')),
          findsNothing,
        );
        await choose(tester, 'mita-to', destination, pending: true);
        expect(
          find.byKey(const ValueKey('selected-timetable-loading')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('mita-from')), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(calls.length, 1);
        if (locale == 'ko') {
          await screenshot(tester, 'lazy-selected-${dark ? 'dark' : 'light'}');
        }
        final revised = switch (locale) {
          'ko' => '진보초',
          'en' => 'Jimbocho',
          _ => '神保町',
        };
        // Changing a pair while its cached route is pending must retain the
        // latest selection, rather than reverting when the older future ends.
        await choose(tester, 'mita-to', revised, pending: true);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('mita-to')),
            matching: find.text(revised),
          ),
          findsOneWidget,
        );
        expect(calls.length, 1);
        if (dark && locale == 'ja') {
          await tester.pumpWidget(const SizedBox());
          pending.complete(mita);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          return;
        }
        pending.complete(mita);
        await tester.pumpAndSettle();
        expect(find.text(revised), findsOneWidget);
        expect(
          find.byKey(const ValueKey('selected-timetable-loading')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
