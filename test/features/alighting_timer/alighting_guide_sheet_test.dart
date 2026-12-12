import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_timetable_loader.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('ALIGHTING_GUIDE_CAPTURE');
  setUpAll(() async {
    if (capture && Platform.isWindows) {
      await (FontLoader('GuidePreview')..addFont(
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
  for (final locale in ['ko', 'en', 'ja']) {
    for (final variant in ['light', 'dark', 'large']) {
      testWidgets('guide readable and dismissible $locale $variant', (
        tester,
      ) async {
        final large = variant == 'large';
        tester.view.physicalSize = Size(large ? 320 : 360, large ? 700 : 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var loads = 0;
        final source = AlightingTimetableLoader(
          catalog: AlightingTimetableLoader.bundled().catalog,
          loadRoute: (_) async {
            loads++;
            throw StateError('Guide must not load timetables');
          },
        );
        final theme = variant == 'dark' ? AppTheme.dark : AppTheme.light;
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('guide-preview'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: theme.copyWith(
                appBarTheme: theme.appBarTheme.copyWith(
                  titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                    fontFamily: capture ? 'GuidePreview' : null,
                  ),
                ),
                textTheme: theme.textTheme.apply(
                  fontFamily: capture ? 'GuidePreview' : null,
                ),
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
                child: child!,
              ),
              home: MitaTimerPage(
                stationNameDisplayMode: StationNameDisplayMode.korean,
                timetableLoader: source,
                now: () => DateTime.utc(2026, 12, 10),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final open = find.byKey(const ValueKey('alighting-direct-help'));
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-guide-sheet')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('guide-nagoya')), findsOneWidget);
        expect(find.byKey(const ValueKey('guide-fukuoka')), findsOneWidget);
        expect(find.byKey(const ValueKey('guide-metro')), findsOneWidget);
        expect(
          find.textContaining(switch (locale) {
            'ko' => '실시간 지연과 운휴',
            'en' => 'Live delays and cancellations',
            _ => 'リアルタイムの遅延や運休',
          }),
          findsOneWidget,
        );
        if (capture && locale == 'ko' && !large) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('guide-preview')),
          );
          await tester.runAsync(() async {
            final img = await boundary.toImage(pixelRatio: 2);
            final png = await img.toByteData(format: ui.ImageByteFormat.png);
            await File(
              'test/features/alighting_timer/goldens/guide-$variant.png',
            ).writeAsBytes(png!.buffer.asUint8List());
            img.dispose();
          });
        }
        final close = find.byKey(const ValueKey('close-alighting-guide'));
        final closeY = tester.getTopLeft(close).dy;
        expect(tester.getSize(close).shortestSide, greaterThanOrEqualTo(48));
        await tester.drag(
          find.byKey(const ValueKey('alighting-guide-scroll')),
          const Offset(0, -5000),
        );
        await tester.pumpAndSettle();
        expect(close.hitTestable(), findsOneWidget);
        expect(tester.getTopLeft(close).dy, closeY);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('alighting-guide-terms')));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(close.hitTestable(), findsOneWidget);
        await tester.tap(close);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-guide-sheet')),
          findsNothing,
        );
        await tester.tap(open);
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(8, 30));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('alighting-guide-sheet')),
          findsNothing,
        );
        expect(loads, 0);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
