import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/tools/presentation/tools_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const preview = bool.fromEnvironment('TOOLS_PREVIEW');
  if (preview) {
    setUpAll(() async {
      for (final font in {
        'ToolsPreview': 'C:/Windows/Fonts/NotoSansKR-VF.ttf',
        'ToolsPreviewJa': 'C:/Windows/Fonts/NotoSansJP-VF.ttf',
        'MaterialIcons':
            'C:/Users/yohan/Desktop/project/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(font.key)..addFont(
              Future.value(
                ByteData.sublistView(await File(font.value).readAsBytes()),
              ),
            ))
            .load();
      }
    });
  }
  for (final locale in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      for (final spec in [
        (const Size(360, 800), 1.0),
        (const Size(390, 844), 1.0),
        (const Size(375, 812), 1.0),
        (const Size(320, 740), 2.0),
        (const Size(844, 390), 1.0),
        (const Size(768, 1024), 1.0),
        (const Size(390, 844), 3.0),
      ]) {
        testWidgets(
          'platform A $locale dark=$dark size=${spec.$1} text=${spec.$2}',
          (tester) async {
            tester.view.physicalSize = spec.$1;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final semantics = tester.ensureSemantics();
            var pass = 0, contactless = 0, locker = 0, alighting = 0, maps = 0;
            final theme = dark ? AppTheme.dark : AppTheme.light;
            final labels = await AppLocalizations.delegate.load(Locale(locale));
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: preview
                    ? theme.copyWith(
                        textTheme: theme.textTheme.apply(
                          fontFamily: locale == 'ja'
                              ? 'ToolsPreviewJa'
                              : 'ToolsPreview',
                        ),
                      )
                    : theme,
                home: MediaQuery(
                  data: MediaQueryData(
                    textScaler: TextScaler.linear(spec.$2),
                    disableAnimations: true,
                  ),
                  child: RepaintBoundary(
                    key: const ValueKey('tools-preview'),
                    child: Scaffold(
                      body: SafeArea(
                        child: ToolsPage(
                          onOpenPassComparison: () => pass++,
                          onOpenContactless: () => contactless++,
                          onOpenCoinLocker: () => locker++,
                          onOpenStationMaps: () => maps++,
                          onOpenAlightingTimer: () => alighting++,
                        ),
                      ),
                      bottomNavigationBar: NavigationBar(
                        selectedIndex: 2,
                        destinations: [
                          NavigationDestination(
                            icon: const Icon(Icons.home_outlined),
                            label: labels.home,
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.receipt_long_outlined),
                            label: labels.history,
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.grid_view_rounded),
                            label: labels.tools,
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.settings_outlined),
                            label: labels.settings,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final first = find.byKey(const ValueKey('tools-pass-comparison'));
            final second = find.byKey(const ValueKey('tools-contactless'));
            final third = find.byKey(const ValueKey('tools-coin-locker'));
            final fourth = find.byKey(const ValueKey('tools-alighting-timer'));
            final stationMaps = find.byKey(
              const ValueKey('tools-station-maps'),
            );
            final alertTitle = switch (locale) {
              'ko' => '하차 알림',
              'en' => 'Alighting alerts',
              _ => '降車通知',
            };
            final alertDescription = switch (locale) {
              'ko' => '시간표 기준으로\n하차 알림을 예약해요',
              'en' => 'Set a reminder using\nthe train timetable',
              _ => '時刻表に合わせて\n降車通知を予約',
            };
            expect(find.text(alertTitle), findsOneWidget);
            expect(find.text(alertDescription), findsOneWidget);
            final alertSemantics = tester
                .getSemantics(fourth)
                .getSemanticsData();
            expect(alertSemantics.label, alertTitle);
            expect(alertSemantics.hint, alertDescription.replaceAll('\n', ' '));
            expect(alertSemantics.hasAction(ui.SemanticsAction.tap), isTrue);
            expect(tester.getSize(fourth).width, spec.$1.width - 40);
            expect(
              tester.getTopLeft(first).dy - tester.getBottomLeft(fourth).dy,
              closeTo(14, .01),
            );
            await tester.ensureVisible(first);
            await tester.pumpAndSettle();
            final firstSemantics = tester
                .getSemantics(first)
                .getSemanticsData();
            semantics.dispose();
            final l10n = AppLocalizations.of(tester.element(first))!;
            expect(firstSemantics.label, l10n.comparePasses);
            expect(
              firstSemantics.hint,
              l10n.comparePassesHint.replaceAll('\n', ' '),
            );
            expect(firstSemantics.hasAction(ui.SemanticsAction.tap), isTrue);
            expect(find.text(l10n.comparePasses), findsOneWidget);
            expect(find.text(l10n.contactlessRoutes), findsOneWidget);
            expect(find.text(l10n.findLockers), findsOneWidget);
            final symbols = find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.size == const Size.square(56) &&
                  widget.painter != null,
            );
            expect(symbols, findsNWidgets(4));
            final passArt = find.descendant(of: first, matching: symbols);
            expect(tester.getSize(passArt), const Size.square(56));
            expect(tester.getSize(first).height, greaterThanOrEqualTo(168));
            final title = find.text(l10n.comparePasses);
            expect(
              tester.getTopLeft(title).dx - tester.getTopLeft(first).dx,
              16,
            );
            expect(
              tester.getTopLeft(title).dy - tester.getBottomLeft(passArt).dy,
              closeTo(12, .01),
            );
            final oneColumn = spec.$1.width - 40 < 300 || spec.$2 > 1.4;
            if (oneColumn) {
              expect(
                tester.getTopLeft(second).dy,
                greaterThan(tester.getBottomLeft(first).dy),
              );
              expect(
                tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy,
                closeTo(12, .01),
              );
            } else {
              expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
              expect(
                tester.getTopLeft(title).dy,
                tester.getTopLeft(find.text(l10n.contactlessRoutes)).dy,
              );
              expect(
                tester.getSize(first).height,
                tester.getSize(second).height,
              );
              expect(
                tester.getTopLeft(second).dx - tester.getTopRight(first).dx,
                closeTo(12, .01),
              );
              expect(
                tester.getTopLeft(third).dy - tester.getBottomLeft(first).dy,
                closeTo(12, .01),
              );
            }
            for (final tile in [first, second, third, stationMaps, fourth]) {
              await Scrollable.ensureVisible(
                tester.element(tile),
                alignment: 0.2,
              );
              await tester.pumpAndSettle();
              expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
              expect(tester.getSize(tile).width, greaterThanOrEqualTo(48));
              await tester.tap(tile);
              await tester.pump();
            }
            expect(pass, 1);
            expect(contactless, 1);
            expect(locker, 1);
            expect(maps, 1);
            expect(alighting, 1);
            expect(tester.takeException(), isNull);
            if (preview && spec.$1.width != 768 && spec.$2 != 3) {
              final scroll = tester.state<ScrollableState>(
                find.byType(Scrollable).first,
              );
              scroll.position.jumpTo(0);
              await tester.pumpAndSettle();
              final boundary = tester.renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('tools-preview')),
              );
              await tester.runAsync(() async {
                final image = await boundary.toImage(pixelRatio: 1.5);
                final bytes = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                final dir = Directory('.dart_tool/platform-a/tools');
                await dir.create(recursive: true);
                await File(
                  '${dir.path}/$locale-${spec.$1.width.toInt()}-${spec.$2}-${dark ? 'dark' : 'light'}.png',
                ).writeAsBytes(bytes!.buffer.asUint8List());
                image.dispose();
              });
            }
          },
        );
      }
    }
  }
}
