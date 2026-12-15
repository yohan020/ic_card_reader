import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_timetable_loader.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_station_readings.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('SUPPORTED_LINES_CAPTURE');
  final catalog = AlightingTimetableLoader.bundled().catalog;
  test('every supported route has its own station dot color', () {
    expect(alightingLineColors.keys, unorderedEquals(catalog.routes));
    expect(
      alightingLineColors.values.toSet(),
      hasLength(catalog.routes.length),
    );
  });
  setUpAll(() async {
    if (capture && Platform.isWindows) {
      await (FontLoader('SupportedPreview')..addFont(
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
  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('supported-preview')),
    );
    await tester.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: 2);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      await File(
        'test/features/alighting_timer/goldens/$name.png',
      ).writeAsBytes(png!.buffer.asUint8List());
      img.dispose();
    });
  }

  for (final locale in ['ko', 'en', 'ja']) {
    for (final variant in ['light', 'dark', 'large', 'landscape', 'tablet']) {
      testWidgets('departure support sheet, arrival no help $locale $variant', (
        tester,
      ) async {
        final large = variant == 'large', dark = variant == 'dark';
        tester.view.physicalSize = switch (variant) {
          'landscape' => const Size(812, 375),
          'tablet' => const Size(1024, 768),
          _ => Size(large ? 320 : 360, large ? 700 : 800),
        };
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var loads = 0;
        final source = AlightingTimetableLoader(
          catalog: catalog,
          loadRoute: (_) async {
            loads++;
            throw StateError('No timetable required for catalog browsing');
          },
        );
        final theme = dark ? AppTheme.dark : AppTheme.light;
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('supported-preview'),
            child: MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              debugShowCheckedModeBanner: false,
              theme: theme.copyWith(
                appBarTheme: theme.appBarTheme.copyWith(
                  titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                    fontFamily: capture ? 'SupportedPreview' : null,
                  ),
                ),
                textTheme: theme.textTheme.apply(
                  fontFamily: capture ? 'SupportedPreview' : null,
                ),
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
                child: child!,
              ),
              home: MitaTimerPage(
                stationNameDisplayMode: switch (locale) {
                  'ko' => StationNameDisplayMode.korean,
                  'en' => StationNameDisplayMode.english,
                  _ => StationNameDisplayMode.japanese,
                },
                timetableLoader: source,
                now: () => DateTime.utc(2026, 12, 10),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-direct-help')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('mita-from')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-direct-help')),
          findsNothing,
        );
        final open = find.byKey(const ValueKey('alighting-supported-lines'));
        expect(open, findsOneWidget);
        final supportLabel = tester.widget<Text>(
          find.descendant(of: open, matching: find.byType(Text)),
        );
        expect(supportLabel.data!.replaceAll('\n', ' '), switch (locale) {
          'ko' => '지원 노선',
          'en' => 'Supported lines',
          _ => '対応路線',
        });
        expect(
          supportLabel.semanticsLabel,
          supportLabel.data!.replaceAll('\n', ' '),
        );
        expect(
          find.descendant(of: open, matching: find.byType(Icon)),
          findsOneWidget,
        );
        expect(tester.getSize(open).shortestSide, greaterThanOrEqualTo(48));
        final supportButton = tester.widget<TextButton>(open);
        expect(supportButton.style!.textStyle!.resolve({})!.fontSize, 15);
        final buttonContext = tester.element(open);
        final background = AppColors.toolRegionBackground(buttonContext);
        final foreground = supportButton.style!.foregroundColor!.resolve({})!;
        expect(supportButton.style!.backgroundColor?.resolve({}), isNull);
        final l1 = foreground.computeLuminance(),
            l2 = background.computeLuminance();
        expect(
          ((l1 > l2 ? l1 : l2) + .05) / ((l1 < l2 ? l1 : l2) + .05),
          greaterThanOrEqualTo(4.5),
        );
        expect(supportButton.style!.elevation!.resolve({}), 0);
        final supportRow = find.byKey(
          const ValueKey('alighting-supported-lines-row'),
        );
        expect(find.descendant(of: supportRow, matching: open), findsOneWidget);
        expect(
          find.descendant(of: find.byType(AppBar), matching: open),
          findsNothing,
        );
        expect(
          find.descendant(of: supportRow, matching: find.byType(Divider)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: supportRow,
            matching: find.byIcon(Icons.expand_more_rounded),
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(supportRow).dy,
          greaterThanOrEqualTo(
            tester
                .getBottomLeft(
                  find.byKey(const ValueKey('timer-station-query')),
                )
                .dy,
          ),
        );
        expect(
          tester.getBottomLeft(supportRow).dy,
          lessThanOrEqualTo(
            tester
                .getTopLeft(find.byKey(const ValueKey('timer-station-sheet')))
                .dy,
          ),
        );
        final stationList = tester.widget<ListView>(
          find.descendant(
            of: find.byKey(const ValueKey('timer-station-sheet')),
            matching: find.byType(ListView),
          ),
        );
        final delegate =
            stationList.childrenDelegate as SliverChildBuilderDelegate;
        final names = <String>[];
        for (var i = 0; i < delegate.childCount!; i++) {
          final tile = delegate.builder(tester.element(open), i)! as ListTile;
          names.add((tile.title! as Text).data!);
        }
        String sortKey(String value) => locale == 'ja'
            ? alightingStationReading(value)
            : value.toLowerCase();
        expect(
          names.map(sortKey).toList(),
          orderedEquals(names.map(sortKey).toList()..sort()),
        );
        if (capture &&
            locale == 'ko' &&
            (variant == 'light' || variant == 'dark' || large)) {
          await screenshot(tester, 'station-browse-$variant');
        }
        final query = find.byKey(const ValueKey('timer-station-query'));
        final origin = switch (locale) {
          'ko' => '스가모',
          'en' => 'Sugamo',
          _ => '巣鴨',
        };
        await tester.enterText(query, origin);
        await tester.pumpAndSettle();
        if (variant == 'landscape' || large) {
          tester.view.viewInsets = FakeViewPadding(bottom: large ? 310 : 200);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            tester
                .getSize(find.byKey(const ValueKey('timer-station-sheet')))
                .height,
            greaterThan(40),
          );
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
        }
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-supported-lines-sheet')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('alighting-supported-lines-sheet')),
            matching: find.text(switch (locale) {
              'ko' => '현재 지원하는 노선',
              'en' => 'Supported lines',
              _ => '現在の対応路線',
            }),
          ),
          findsOneWidget,
        );
        expect(
          loads,
          0,
        ); // Opening the list must not decrypt/read timetable assets.
        for (final route in catalog.routes) {
          expect(find.byKey(ValueKey('supported-line-$route')), findsNothing);
        }
        if (locale == 'ko' && (variant == 'light' || variant == 'dark')) {
          await screenshot(tester, 'supported-lines-A-collapsed-$variant');
        }
        expect(catalog.routes.length, 18);
        expect(
          find.text(switch (locale) {
            'ko' => '5개 운영사 · 18개 노선',
            'en' => '5 operators · 18 lines',
            _ => '5事業者・18路線',
          }),
          findsOneWidget,
        );
        for (final (operator, count) in [
          ('Toei', 4),
          ('TokyoMetro', 9),
          ('TWR', 1),
          ('Nagoya', 1),
          ('Fukuoka', 3),
        ]) {
          expect(
            tester
                .widget<Text>(
                  find.byKey(ValueKey('supported-operator-count-$operator')),
                )
                .data,
            switch (locale) {
              'ko' => '$count개 노선',
              'en' => '$count ${count == 1 ? 'line' : 'lines'}',
              _ => '$count路線',
            },
          );
          final toggle = find.byKey(
            ValueKey('supported-operator-toggle-$operator'),
          );
          await tester.ensureVisible(toggle);
          await tester.pumpAndSettle();
          expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
          // Ahem at 200% can make the long English operator header taller
          // than the scroll viewport. Tap its visible leading edge, not its
          // off-screen center; the whole header is the same touch target.
          await tester.tapAt(tester.getTopLeft(toggle) + const Offset(12, 12));
          await tester.pumpAndSettle();
        }
        // All companies can remain expanded independently.
        for (final route in catalog.routes) {
          expect(find.byKey(ValueKey('supported-line-$route')), findsOneWidget);
        }
        final metro = find.byKey(
          const ValueKey('supported-operator-toggle-TokyoMetro'),
        );
        await tester.ensureVisible(metro);
        await tester.pumpAndSettle();
        await tester.tap(metro);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('supported-line-TokyoMetro.Ginza')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('supported-line-Toei.Mita')),
          findsOneWidget,
        );
        await tester.tap(metro);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('supported-line-TokyoMetro.Ginza')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('supported-line-TWR.Rinkai')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('supported-line-JR-East.Yamanote')),
          findsNothing,
        );
        if (locale == 'ko' && (variant == 'light' || variant == 'dark')) {
          await screenshot(tester, 'supported-lines-A-expanded-$variant');
        }
        final close = find.byKey(const ValueKey('close-supported-lines'));
        expect(tester.getSize(close).shortestSide, greaterThanOrEqualTo(48));
        await tester.drag(
          find.byKey(const ValueKey('supported-lines-scroll')),
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        expect(close.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(close);
        await tester.pumpAndSettle();
        // System back closes only the sheet, not the departure picker.
        await tester.tap(open);
        await tester.pumpAndSettle();
        for (final route in catalog.routes) {
          expect(find.byKey(ValueKey('supported-line-$route')), findsNothing);
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-supported-lines-sheet')),
          findsNothing,
        );
        expect(open, findsOneWidget);
        expect(
          tester.widget<TextField>(query).controller?.text ??
              tester
                  .widget<EditableText>(find.byType(EditableText))
                  .controller
                  .text,
          origin,
        );
        // Search remains intact, and arrival still restricts to the same lines.
        await tester.tap(find.text(origin).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mita-to')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-direct-help')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('alighting-supported-lines')),
          findsNothing,
        );
        await tester.enterText(query, switch (locale) {
          'ko' => '미타',
          'en' => 'Mita',
          _ => '三田',
        });
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('timer-station-I-04')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('timer-station-R-08')), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        // The main-page guide remains available; only picker help was replaced.
        expect(
          find.byKey(const ValueKey('alighting-direct-help')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
