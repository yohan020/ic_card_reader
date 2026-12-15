import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/app_update/domain/app_update_service.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_brand_identity.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_reader.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_scan_result.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/raw_history_block.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/card_reader_page.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/widgets/card_brand_icon.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/widgets/reader_illustration.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_home_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final (size, scale, dark, brand) in [
      (const Size(360, 800), 1.0, false, CardBrandIdentity.suicaFamily),
      (const Size(375, 812), 1.0, true, CardBrandIdentity.suicaFamily),
      (const Size(320, 740), 2.0, true, CardBrandIdentity.suicaFamily),
      (const Size(800, 375), 1.0, false, CardBrandIdentity.suicaFamily),
      (const Size(768, 1024), 1.5, false, CardBrandIdentity.suicaFamily),
      if (locale.languageCode == 'ko')
        for (final identity in CardBrandIdentity.values.skip(1))
          (const Size(360, 800), 1.0, false, identity),
    ]) {
      testWidgets(
        'Platform home and scanned brand ${brand.name} $locale $size $scale dark=$dark',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final theme = dark ? AppTheme.dark : AppTheme.light;
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: const EdgeInsets.only(top: 28, bottom: 24),
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: CardReaderPage(
                reader: _SyntheticCard(brand),
                onAppLanguageChanged: (_) {},
                stationDatabase: AssetStationDatabase.fromCsv(
                  'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n'
                  '0,1,2,00,01,02,サンプル,試験線,上野\n'
                  '0,1,3,00,01,03,サンプル,試験線,東京\n',
                ),
                appUpdateService: _Updates(),
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                onThemeModeChanged: (_) {},
                stationNameDisplayMode: StationNameDisplayMode.japanese,
                onStationNameDisplayModeChanged: (_) {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l = AppLocalizations.of(
            tester.element(find.byType(CardReaderPage)),
          )!;
          final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
          expect(
            nav.destinations.cast<NavigationDestination>().map((d) => d.label),
            [l.home, l.history, l.tools, l.settings],
          );
          expect(find.byType(ReaderIllustration), findsOneWidget);
          Future<void> expectTicketAfterHistory(String content) async {
            final ticket = find.byType(StampBookHomeCard);
            await tester.scrollUntilVisible(
              ticket,
              120,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            expect(ticket, findsOneWidget);
            final record = tester.getRect(find.text(content));
            final card = tester.getRect(ticket);
            expect(
              tester.getRect(find.text(l.recentHistory)).bottom,
              lessThan(record.top),
            );
            expect(record.bottom, lessThan(card.top));
            expect(
              card.bottom,
              lessThan(tester.getRect(find.text(l.supportedCards)).top),
            );
          }

          await expectTicketAfterHistory(l.noScannedCard);
          final scan = find.widgetWithText(FilledButton, l.scanCard);
          await tester.scrollUntilVisible(
            scan,
            -150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(scan).height, greaterThanOrEqualTo(48));
          final style = tester.widget<FilledButton>(scan).style!;
          expect(style.backgroundColor!.resolve({}), Colors.white);
          expect(style.foregroundColor!.resolve({}), AppColors.skyDark);
          await tester.tap(scan);
          await tester.pumpAndSettle();
          void expectBrand() {
            final icon = tester.widget<CardBrandIcon>(
              find.byType(CardBrandIcon),
            );
            expect(icon.identity, brand);
            expect(icon.prominent, isTrue);
          }

          expectBrand();
          await tester.tap(find.byIcon(Icons.close_rounded));
          await tester.pumpAndSettle();
          expectBrand();
          expect(find.text('¥2,480'), findsOneWidget);
          expect(find.byType(ReaderIllustration), findsNothing);
          await expectTicketAfterHistory('-¥180');
          expect(
            tester.getRect(find.text('¥2480')).bottom,
            lessThan(tester.getRect(find.byType(StampBookHomeCard)).top),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

class _SyntheticCard implements CardReader {
  const _SyntheticCard(this.brand);
  final CardBrandIdentity brand;

  @override
  Future<CardScanResult> scan({
    Duration timeout = const Duration(seconds: 30),
  }) async => CardScanResult(
    scannedAt: DateTime(2026, 6, 12, 9, 41),
    brandIdentity: brand,
    blocks: [
      for (final (index, amount) in [2480, 2660, 2980, 980].indexed)
        RawHistoryBlock(
          index: index,
          bytes: Uint8List.fromList([
            index == 1 ? 0xc8 : 0x16,
            index == 1
                ? 0x46
                : index == 2
                ? 0x02
                : 1,
            0,
            0,
            0x34,
            index == 3 ? 0xcb : 0xcc,
            1,
            2,
            1,
            3,
            amount & 255,
            amount >> 8,
            0,
            0,
            4 - index,
            0,
          ]),
        ),
    ],
  );
  @override
  Future<CardReaderAvailability> checkAvailability() async =>
      CardReaderAvailability.enabled;
  @override
  Future<void> cancel() async {}
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<bool> openNfcSettings() async => false;
}

class _Updates implements AppUpdateService {
  @override
  Future<AppUpdateStatus> checkForUpdate() async =>
      const AppUpdateStatus.latest();
  @override
  Future<void> startUpdate(AppUpdateStatus status) async {}
}
