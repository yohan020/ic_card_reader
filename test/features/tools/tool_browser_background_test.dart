import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/coin_locker/domain/coin_locker_catalog.dart';
import 'package:ic_card_reader/src/features/coin_locker/presentation/coin_locker_page.dart';
import 'package:ic_card_reader/src/features/contactless/domain/contactless_catalog.dart';
import 'package:ic_card_reader/src/features/contactless/presentation/contactless_page.dart';
import 'package:ic_card_reader/src/features/station_maps/domain/station_map_catalog.dart';
import 'package:ic_card_reader/src/features/station_maps/presentation/station_map_page.dart';

void main() {
  final lockers = CoinLockerCatalog.fromJson(
    jsonDecode(File('assets/data/coin_locker/catalog.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final maps = StationMapCatalog.fromJson(
    jsonDecode(File('assets/data/station_maps/catalog.json').readAsStringSync())
        as Map<String, dynamic>,
    lockers,
  );
  final contactless = ContactlessCatalog.fromJson(
    jsonDecode(
          utf8.decode(
            gzip.decode(
              File('assets/data/contactless/catalog.bin').readAsBytesSync(),
            ),
          ),
        )
        as Map<String, dynamic>,
  );
  for (final dark in [false, true]) {
    for (final kind in ['contactless', 'lockers', 'maps']) {
      testWidgets('$kind surfaces match approved tool contract dark=$dark', (
        tester,
      ) async {
        final page = switch (kind) {
          'contactless' => ContactlessPage(load: () async => contactless),
          'lockers' => CoinLockerPage(load: () async => lockers),
          _ => StationMapPage(load: () async => maps),
        };
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ko'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: page,
          ),
        );
        await tester.pumpAndSettle();
        final surface = dark ? const Color(0xFF182229) : Colors.white;
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          surface,
        );
        expect(
          tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
          surface,
        );
        final filter = find.byKey(
          const ValueKey('station-guide-region-background'),
        );
        expect(tester.widget<ColoredBox>(filter).color, surface);
        final rect = tester.getRect(filter);
        expect(rect.width, tester.getSize(find.byType(Scaffold)).width);
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(
          rect.top,
          greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
