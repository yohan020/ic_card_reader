import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/core/localization/app_strings.dart';
import 'package:ic_card_reader/src/features/settings/presentation/settings_page.dart';
import 'package:ic_card_reader/src/features/settings/domain/installed_app_version.dart';
import 'package:ic_card_reader/src/features/settings/presentation/pass_data_sources_page.dart';
import 'package:ic_card_reader/src/features/settings/presentation/timetable_terms_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('DATA_LICENSES_CAPTURE');
  const channel = MethodChannel('app.iccardreader/app_info');
  setUpAll(() async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => '3.2.1 (99)',
    );
    // Resolve the app-wide cached metadata outside individual fake-async zones.
    await InstalledAppVersion.current;
    if (capture && Platform.isWindows) {
      await (FontLoader('InfoPreview')..addFont(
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
      channel,
      (_) async => '3.2.1 (99)',
    ),
  );
  tearDown(
    () =>
        binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
  );
  for (final locale in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      for (final large in [false, true]) {
        testWidgets(
          'data and license group preserves links $locale dark=$dark large=$large',
          (tester) async {
            tester.view.physicalSize = Size(large ? 320 : 360, 800);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final theme = dark ? AppTheme.dark : AppTheme.light;
            await tester.pumpWidget(
              RepaintBoundary(
                key: const ValueKey('info-preview'),
                child: MaterialApp(
                  locale: Locale(locale),
                  debugShowCheckedModeBanner: false,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  theme: theme.copyWith(
                    textTheme: theme.textTheme.apply(
                      fontFamily: capture ? 'InfoPreview' : null,
                    ),
                    appBarTheme: theme.appBarTheme.copyWith(
                      titleTextStyle: theme.appBarTheme.titleTextStyle
                          ?.copyWith(
                            fontFamily: capture ? 'InfoPreview' : null,
                          ),
                    ),
                  ),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: SettingsPage(
                      themeMode: ThemeMode.system,
                      onThemeModeChanged: (_) {},
                      onClearSession: () {},
                      stationNameDisplayMode: StationNameDisplayMode.japanese,
                      onStationNameDisplayModeChanged: (_) {},
                    ),
                  ),
                ),
              ),
            );
            await tester.runAsync(() async {
              await InstalledAppVersion.current;
            });
            await tester.pumpAndSettle();
            final entry = find.byKey(const ValueKey('data-licenses-entry'));
            // With large type, the app-info group can be outside the ListView
            // cache. Scroll until it is built before looking up its context.
            await tester.scrollUntilVisible(
              entry,
              160,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            final context = tester.element(entry),
                l10n = strings(tester.element(entry));
            final group = find.byKey(const ValueKey('settings-app-info'));
            expect(
              find.descendant(of: group, matching: find.byType(ListTile)),
              findsNWidgets(3),
            );
            expect(find.text(l10n.appVersion), findsOneWidget);
            expect(find.text(l10n.appUpdate), findsOneWidget);
            expect(find.text(l10n.dataSources), findsNothing);
            expect(find.text(l10n.openSource), findsNothing);
            expect(find.text(TimetableTermsPage.title(context)), findsNothing);
            expect(find.text(DataLicensesPage.title(context)), findsOneWidget);
            for (final tile in tester.widgetList<ListTile>(
              find.byType(ListTile),
            )) {
              expect((tile.title! as Text).style?.fontSize, 15);
              if (tile.subtitle case final Padding padding) {
                expect((padding.child! as Text).style?.fontSize, 12);
              }
            }
            expect(tester.takeException(), isNull);
            final settingsRow = tester.getRect(entry);
            final surface = Theme.of(context).colorScheme.surface;
            await tester.tap(entry);
            await tester.pumpAndSettle();
            expect(find.byType(DataLicensesPage), findsOneWidget);
            expect(
              tester
                  .widget<DataLicensesPage>(find.byType(DataLicensesPage))
                  .installedVersion,
              '3.2.1 (99)',
            );
            expect(find.byType(ListTile), findsNWidgets(3));
            expect(
              tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
              surface,
            );
            expect(
              tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
              surface,
            );
            for (final row in find.byType(ListTile).evaluate()) {
              final rect = tester.getRect(find.byWidget(row.widget));
              expect(rect.left, settingsRow.left);
              expect(rect.right, settingsRow.right);
            }
            for (final tile in tester.widgetList<ListTile>(
              find.byType(ListTile),
            )) {
              expect((tile.title! as Text).style?.fontSize, 15);
              if (tile.subtitle case final Padding padding) {
                expect((padding.child! as Text).style?.fontSize, 12);
              }
            }
            if (capture && locale == 'ko' && !large) {
              final boundary = tester.renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('info-preview')),
              );
              await tester.runAsync(() async {
                final img = await boundary.toImage(pixelRatio: 2);
                final bytes = await img.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                await File(
                  'test/features/settings/data-licenses-${dark ? 'dark' : 'light'}.png',
                ).writeAsBytes(bytes!.buffer.asUint8List());
                img.dispose();
              });
            }
            for (final (key, type) in [
              ('data-sources-entry', PassDataSourcesPage),
              ('timetable-terms-entry', TimetableTermsPage),
              ('open-source-entry', LicensePage),
            ]) {
              final link = find.byKey(ValueKey(key));
              await tester.ensureVisible(link);
              await tester.pumpAndSettle();
              await tester.tap(link);
              await tester.pumpAndSettle();
              expect(find.byType(type), findsOneWidget);
              if (type == PassDataSourcesPage) {
                final passes = find.byType(ListTile);
                expect(passes, findsNWidgets(17));
                expect(tester.getRect(passes.first).left, settingsRow.left);
                await tester.ensureVisible(passes.first);
                await tester.pumpAndSettle();
                await tester.tap(passes.first);
                await tester.pumpAndSettle();
                expect(find.byType(SelectionArea), findsOneWidget);
                expect(find.byType(SelectableText), findsWidgets);
                expect(
                  tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
                  surface,
                );
                await tester.binding.handlePopRoute();
                await tester.pumpAndSettle();
              }
              if (type == LicensePage) {
                final theme = Theme.of(
                  tester.element(find.byType(LicensePage)),
                );
                expect(theme.cardColor, surface);
                expect(theme.appBarTheme.backgroundColor, surface);
                expect(
                  tester
                      .widget<LicensePage>(find.byType(LicensePage))
                      .applicationVersion,
                  '3.2.1 (99)',
                );
              } else {
                expect(
                  tester
                      .widget<Scaffold>(find.byType(Scaffold))
                      .backgroundColor,
                  surface,
                );
                expect(
                  tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
                  surface,
                );
              }
              expect(tester.takeException(), isNull);
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              expect(find.byType(DataLicensesPage), findsOneWidget);
            }
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(entry, findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
