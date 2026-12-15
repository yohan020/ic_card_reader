import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/core/localization/app_strings.dart';
import 'package:ic_card_reader/src/features/settings/presentation/settings_page.dart';
import 'package:ic_card_reader/src/features/settings/presentation/theme_landscape.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  const preview = bool.fromEnvironment('SETTINGS_WEIGHT_PREVIEW');
  if (preview) {
    setUpAll(() async {
      for (final font in {
        'SettingsPreview': 'C:/Windows/Fonts/malgun.ttf',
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
  for (final language in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 390.0]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets(
            'settings A layout $language dark=$dark width=$width scale=$scale',
            (tester) async {
              tester.view.physicalSize = Size(width, 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              ThemeMode? theme;
              await tester.pumpWidget(
                MaterialApp(
                  theme: preview
                      ? (dark ? AppTheme.dark : AppTheme.light).copyWith(
                          textTheme: (dark ? AppTheme.dark : AppTheme.light)
                              .textTheme
                              .apply(fontFamily: 'SettingsPreview'),
                        )
                      : dark
                      ? AppTheme.dark
                      : AppTheme.light,
                  locale: Locale(language),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: RepaintBoundary(
                      key: const ValueKey('settings-weight-preview'),
                      child: preview ? Scaffold(body: child!) : child!,
                    ),
                  ),
                  home: SettingsPage(
                    themeMode: ThemeMode.system,
                    onThemeModeChanged: (value) => theme = value,
                    onClearSession: () {},
                    stationNameDisplayMode: StationNameDisplayMode.english,
                    onStationNameDisplayModeChanged: (_) {},
                    onAppLanguageChanged: (_) {},
                  ),
                ),
              );
              await tester.pumpAndSettle();
              if (preview && width == 390 && scale == 1) {
                final boundary = tester.renderObject<RenderRepaintBoundary>(
                  find.byKey(const ValueKey('settings-weight-preview')),
                );
                await tester.runAsync(() async {
                  final image = await boundary.toImage(pixelRatio: 1.5);
                  try {
                    final data = await image.toByteData(
                      format: ui.ImageByteFormat.png,
                    );
                    final directory = Directory(
                      '.dart_tool/settings-title-weight-preview',
                    );
                    await directory.create(recursive: true);
                    await File(
                      '${directory.path}/$language-${dark ? 'dark' : 'light'}.png',
                    ).writeAsBytes(data!.buffer.asUint8List());
                  } finally {
                    image.dispose();
                  }
                });
              }
              final group = find.byKey(
                const ValueKey('settings-language-group'),
              );
              expect(
                find.descendant(of: group, matching: find.byType(Card)),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: group,
                  matching: find.byKey(const ValueKey('theme-mode-selector')),
                ),
                findsOneWidget,
              );
              expect(find.byType(ThemeLandscape), findsNWidgets(3));
              expect(
                find.byKey(const ValueKey('settings-theme-check-system')),
                findsOneWidget,
              );
              final first = tester.getRect(
                find.byKey(const ValueKey('settings-theme-system')),
              );
              final last = tester.getRect(
                find.byKey(const ValueKey('settings-theme-dark')),
              );
              if (scale == 1) {
                expect(first.height, greaterThanOrEqualTo(80));
                expect(first.top, last.top);
                expect(first.right, lessThan(last.left));
              } else {
                expect(first.left, last.left);
                expect(first.bottom, lessThan(last.top));
              }
              final context = tester.element(group);
              final l10n = strings(context);
              final languageTitle = l10n.appLanguage;
              final stationTitle = l10n.stationNames;
              final heading = tester.widget<Text>(find.text(l10n.theme));
              expect(heading.style?.fontSize, 14);
              expect(heading.style?.fontWeight, FontWeight.w700);
              for (final label in [languageTitle, stationTitle]) {
                final text = tester.widget<Text>(find.text(label));
                expect(text.style?.fontSize, 15);
                expect(text.style?.fontWeight, FontWeight.w700);
              }
              expect(
                find.descendant(of: group, matching: find.text(languageTitle)),
                findsOneWidget,
              );
              expect(
                find.descendant(of: group, matching: find.text(stationTitle)),
                findsOneWidget,
              );
              for (final mode in ThemeMode.values) {
                final option = find.byKey(
                  ValueKey('settings-theme-${mode.name}'),
                );
                expect(tester.getSize(option).height, greaterThanOrEqualTo(48));
                final fill = find.byKey(
                  ValueKey('settings-theme-fill-${mode.name}'),
                );
                expect(tester.getRect(fill), tester.getRect(option));
                expect(
                  tester.widget<Material>(fill).color,
                  mode == ThemeMode.system ? Colors.white : Colors.transparent,
                );
                await tester.tap(option);
                expect(theme, mode == ThemeMode.system ? isNull : mode);
              }
              theme = null;
              final darkOption = find.byKey(
                const ValueKey('settings-theme-dark'),
              );
              await tester.tapAt(
                tester.getTopLeft(darkOption) + const Offset(10, 2),
              );
              expect(theme, ThemeMode.dark);
              expect(tester.takeException(), isNull);
              final info = find.text(DataLicensesPage.title(context));
              await tester.scrollUntilVisible(info, 160);
              await tester.ensureVisible(info);
              await tester.pumpAndSettle();
              final icon = tester.widget<Icon>(
                find.byIcon(Icons.description_outlined),
              );
              expect(icon.size, 20);
              final title = tester.widget<Text>(info);
              expect(title.style?.fontSize, 15);
              expect(title.style?.fontWeight, FontWeight.w700);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
