import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/app.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_brand_catalog.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/card_diagnostic_japanese.dart';
import 'package:ic_card_reader/src/features/coin_locker/domain/coin_locker_catalog.dart';
import 'package:ic_card_reader/src/features/coin_locker/presentation/coin_locker_page.dart';
import 'package:ic_card_reader/src/features/contactless/domain/contactless_catalog.dart';
import 'package:ic_card_reader/src/features/contactless/domain/contactless_japanese_details.dart';
import 'package:ic_card_reader/src/features/contactless/domain/contactless_japanese_names.dart';
import 'package:ic_card_reader/src/features/contactless/presentation/contactless_page.dart';
import 'package:ic_card_reader/src/features/pass_comparison/presentation/pass_selection_page.dart';
import 'package:ic_card_reader/src/features/pass_comparison/presentation/pass_strings.dart';
import 'package:ic_card_reader/src/features/settings/presentation/privacy_policy_page.dart';
import 'package:ic_card_reader/src/features/station_maps/domain/station_map_catalog.dart';
import 'package:ic_card_reader/src/features/station_maps/presentation/station_map_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/tools/presentation/tools_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Widget _app(Widget child, {double scale = 1, bool dark = false}) => MaterialApp(
  locale: const Locale('ja'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: dark ? ThemeData.dark() : ThemeData.light(),
  builder: (context, inner) => PassNameScope(
    mode: StationNameDisplayMode.english,
    child: MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
      child: inner!,
    ),
  ),
  home: child,
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Japanese diagnostic catalog localizes all card groups and names',
    (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      final context = tester.element(find.byType(SizedBox).last);
      final hangul = RegExp(r'[가-힣]');
      final names = <String>{};
      for (final brand in cardBrandCatalog) {
        final label = diagnosticBrandDisplay(context, brand);
        expect(label, isNotEmpty, reason: brand.id);
        expect(hangul.hasMatch(label), isFalse, reason: brand.id);
        expect(
          hangul.hasMatch(diagnosticCopy(context, brand.group)),
          isFalse,
          reason: brand.group,
        );
        expect(names.add(label), isTrue, reason: brand.id);
      }
    },
  );

  test(
    'Japanese ARB fully covers the Korean/English keys and placeholders',
    () {
      Map<String, dynamic> read(String locale) =>
          _json('lib/l10n/app_$locale.arb');
      Set<String> keys(Map<String, dynamic> map) =>
          map.keys.where((key) => !key.startsWith('@')).toSet();
      final ko = read('ko'), en = read('en'), ja = read('ja');
      expect(keys(ja), keys(ko));
      expect(keys(ja), keys(en));
      final fields = RegExp(r'\{([A-Za-z][A-Za-z0-9_]*)\s*[,}]');
      Set<String> arguments(String message) =>
          fields.allMatches(message).map((m) => m.group(1)!).toSet();
      for (final key in keys(ja)) {
        final text = ja[key] as String;
        expect(text, isNotEmpty, reason: key);
        expect(arguments(text), arguments(en[key] as String), reason: key);
      }
    },
  );

  final locker = CoinLockerCatalog.fromJson(
    _json('assets/data/coin_locker/catalog.json'),
  );
  final maps = StationMapCatalog.fromJson(
    _json('assets/data/station_maps/catalog.json'),
    locker,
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

  test(
    'Japanese contactless coverage includes every bundled operator and condition',
    () {
      final hangul = RegExp(r'[가-힣]');
      for (final line in contactless.lines) {
        expect(contactlessJapaneseOperators, contains(line.operatorId));
        expect(hangul.hasMatch(line.japaneseOperatorName), isFalse);
        expect(hangul.hasMatch(line.japaneseName), isFalse);
        for (final condition in line.strings('conditions')) {
          final ja = contactlessJapaneseCondition(condition);
          expect(ja, isNot('この条件は事業者の公式案内でご確認ください。'), reason: line.id);
          expect(hangul.hasMatch(ja), isFalse, reason: line.id);
        }
      }
    },
  );

  test(
    'Japanese locker label variants remain distinguishable within each source',
    () {
      final hangul = RegExp(r'[가-힣]');
      for (final place in locker.places) {
        for (final source in place.sources) {
          final labels = source.links
              .map((link) => source.japaneseLinkTitle(link, place))
              .toList();
          expect(labels.toSet(), hasLength(labels.length));
          for (final link in source.links) {
            expect(
              hangul.hasMatch(source.japaneseLinkTitle(link, place)),
              isFalse,
            );
            if (link.caution != null) {
              expect(link.japaneseCaution, isNot('案内の対象範囲と最新状況はリンク先でご確認ください。'));
            }
          }
        }
      }
    },
  );

  testWidgets('Japanese selection persists and leaves station language alone', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'appLanguage': 'english',
      'stationNameDisplayMode': 'english',
    });
    await tester.pumpWidget(const IcCardReaderApp());
    await tester.pump();
    await _tap(tester, find.text('Settings').last);
    await _tap(tester, find.text('App language'));
    await _tap(tester, find.text('日本語'));
    expect(find.text('アプリの言語'), findsOneWidget);
    expect(find.text('英語'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('appLanguage'), 'japanese');
    expect(prefs.getString('stationNameDisplayMode'), 'english');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const IcCardReaderApp());
    await tester.pump();
    expect(find.text('ICカードリーダー'), findsOneWidget);
    expect(find.text('利用履歴'), findsWidgets);
  });

  testWidgets('system setting resolves Japanese even with a region', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'appLanguage': 'system'});
    tester.binding.platformDispatcher.localesTestValue = const [
      Locale('ja', 'JP'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const IcCardReaderApp());
    await tester.pump();
    expect(find.text('ICカードリーダー'), findsOneWidget);
  });

  testWidgets(
    'Japanese pages: tools, privacy, pass catalog and dynamic fares',
    (tester) async {
      await tester.pumpWidget(
        _app(
          ToolsPage(
            onOpenPassComparison: () {},
            onOpenContactless: () {},
            onOpenCoinLocker: () {},
            onOpenStationMaps: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('コインロッカーを探す'), findsOneWidget);
      expect(find.text('駅構内図'), findsOneWidget);
      expect(find.text('タッチ決済対応路線'), findsOneWidget);
      await tester.pumpWidget(_app(const PrivacyPolicyPage()));
      await tester.pumpAndSettle();
      expect(find.text('プライバシーポリシー'), findsOneWidget);
      expect(find.textContaining('カード情報は原則として'), findsOneWidget);
      await tester.pumpWidget(_app(const PassSelectionPage()));
      await tester.pumpAndSettle();
      expect(find.text('関西'), findsOneWidget);
      final context = tester.element(find.byType(PassSelectionPage));
      expect(passText(context, '성인 일반 운임 ¥240'), '大人普通運賃 ¥240');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Japanese locker, station maps and contactless keep data language separate',
    (tester) async {
      await tester.pumpWidget(
        _app(
          CoinLockerPage(
            load: () async => locker,
            stationNameDisplayMode: StationNameDisplayMode.english,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('コインロッカーを探す'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('locker-toggle-tokyo')));
      expect(find.text('コインロッカーのしおり'), findsOneWidget);
      expect(find.text('JR東京駅'), findsOneWidget);
      await _tap(tester, find.byTooltip('閉じる'));
      await tester.pumpWidget(_app(StationMapPage(load: () async => maps)));
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('station-map-help')));
      expect(find.text('駅構内図のご案内'), findsOneWidget);
      expect(find.textContaining('元の言語'), findsOneWidget);
      await tester.pumpWidget(
        _app(ContactlessPage(load: () async => contactless)),
      );
      await tester.pumpAndSettle();
      expect(find.text('タッチ決済対応路線'), findsOneWidget);
      expect(find.text('全国'), findsOneWidget);
      expect(find.text('東日本旅客鉄道'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Japanese stamp detail keeps selected station-name setting', (
    tester,
  ) async {
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(
      _app(
        StampBookLinePage(session: session, line: jrHokkaidoAirportBookLine),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('エアポート'), findsOneWidget);
    expect(find.text('JR北海道'), findsOneWidget);
    expect(find.text('New Chitose Airport'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('stamp-book-tab-map')));
    expect(find.text('未収集'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
