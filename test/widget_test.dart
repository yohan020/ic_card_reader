import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart' show MethodChannel, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/app.dart';
import 'package:ic_card_reader/l10n/app_localizations_en.dart';
import 'package:ic_card_reader/src/core/localization/app_strings.dart';
import 'package:ic_card_reader/src/core/localization/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ic_card_reader/src/features/contactless/presentation/contactless_page.dart';
import 'package:ic_card_reader/src/features/coin_locker/presentation/coin_locker_page.dart';
import 'package:ic_card_reader/src/features/station_maps/presentation/station_map_page.dart';
import 'package:ic_card_reader/src/features/pass_comparison/presentation/pass_selection_page.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/core/widgets/main_page_header.dart';
import 'package:ic_card_reader/src/features/app_update/domain/app_update_service.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_reader.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_scan_result.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/current_gate_travel.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/raw_history_block.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/card_reader_page.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/scan_guidance.dart';
import 'package:ic_card_reader/src/features/settings/presentation/settings_page.dart';
import 'package:ic_card_reader/src/features/tools/presentation/tools_page.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/station_coordinate_repository.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_resolution.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'package:ic_card_reader/src/features/transaction_history/data/transit_history_parser.dart';
import 'package:ic_card_reader/src/features/transaction_history/presentation/history_pages.dart';

void main() {
  const mapsChannel = MethodChannel('app.iccardreader/maps');
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Native Maps configuration is outside this app-navigation test's scope.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapsChannel, (_) async => false);
  });

  testWidgets(
    'startup loads only Home and preserves a tab after its first visit',
    (tester) async {
      await tester.pumpWidget(const IcCardReaderApp());
      await tester.pump();
      final history = find.byType(HistoryListPage, skipOffstage: false);
      final tools = find.byType(ToolsPage, skipOffstage: false);
      final settings = find.byType(SettingsPage, skipOffstage: false);
      expect(history, findsNothing);
      expect(tools, findsNothing);
      expect(settings, findsNothing);

      Future<void> select(int index) async {
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .onDestinationSelected!(index);
        await tester.pump();
      }

      await select(1);
      expect(history, findsOneWidget);
      final historyState = tester.state(history);
      expect(tools, findsNothing);
      expect(settings, findsNothing);
      await select(2);
      expect(tools, findsOneWidget);
      expect(settings, findsNothing);
      await select(3);
      expect(settings, findsOneWidget);
      await select(1);
      expect(tester.state(history), same(historyState));
    },
  );

  testWidgets('app root requires confirmation before Android exit', (
    tester,
  ) async {
    var exits = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(const IcCardReaderApp());
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(exits, 0);
    expect(find.byKey(const ValueKey('double-back-exit-hint')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('default language preferences do not rebuild the app shell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'appLanguage': 'system',
      'stationNameDisplayMode': 'japanese',
    });
    await tester.pumpWidget(const IcCardReaderApp());
    final firstApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)),
      same(firstApp),
    );
    expect(AppTheme.light, same(AppTheme.light));
    expect(AppTheme.dark, same(AppTheme.dark));
  });

  for (final (legacy, expected) in [
    ('both', StationNameDisplayMode.korean),
    ('japaneseEnglish', StationNameDisplayMode.english),
  ]) {
    testWidgets('migrates the retired station name preference $legacy', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'appLanguage': 'korean',
        'stationNameDisplayMode': legacy,
      });
      await tester.pumpWidget(const IcCardReaderApp());
      await tester.pump();
      expect(
        tester
            .widget<CardReaderPage>(find.byType(CardReaderPage))
            .stationNameDisplayMode,
        expected,
      );
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('stationNameDisplayMode'), expected.name);
      expect(preferences.getString('appLanguage'), 'korean');
    });
  }

  testWidgets('Play update starts after Home builds and does not block it', (
    tester,
  ) async {
    final update = Completer<AppUpdateStatus>();
    final phases = <SchedulerPhase>[];
    final service = _DeferredAppUpdateService(() {
      phases.add(tester.binding.schedulerPhase);
      return update.future;
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CardReaderPage(
          reader: _FakeCardReader(),
          appUpdateService: service,
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.japanese,
          onStationNameDisplayModeChanged: (_) {},
        ),
      ),
    );
    expect(phases, [SchedulerPhase.postFrameCallbacks]);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey('home-update-banner')), findsNothing);
    update.complete(
      const AppUpdateStatus.available(AppUpdateInstallMode.immediate),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('home-update-banner')), findsOneWidget);
    expect(phases, hasLength(1));
  });

  testWidgets(
    'developer settings offer a one-off stamp tour and consent-gated diagnostics',
    (tester) async {
      tester.binding.platformDispatcher.localesTestValue = const [Locale('ko')];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      tester.view.physicalSize = const Size(420, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const IcCardReaderApp());
      await tester.pump();
      Future<void> finishNavigation() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
      }

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('설정'),
        ),
      );
      await finishNavigation();
      final launch = find.text('수첩 튜토리얼 1회 실행');
      final settingsScroll = find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(launch, 260, scrollable: settingsScroll);
      final coach = find.byKey(const ValueKey('stamp-book-coach'));
      final preferences = await SharedPreferences.getInstance();
      const seenKey = 'stamp_book_tutorial_seen_v1';
      for (final seen in [null, true]) {
        if (seen != null) await preferences.setBool(seenKey, seen);
        await tester.ensureVisible(launch);
        await tester.pump();
        await tester.tap(launch);
        await finishNavigation();
        expect(coach, findsOneWidget);
        expect(find.text('1 / 3'), findsOneWidget);
        expect(preferences.getBool(seenKey), seen);
        await tester.binding.handlePopRoute();
        await finishNavigation();
        expect(coach, findsNothing);
        await tester.binding.handlePopRoute();
        await finishNavigation();
        expect(launch, findsOneWidget);
      }
      final diagnostics = find.text('카드 브랜드 진단');
      await tester.ensureVisible(diagnostics);
      await tester.pump();
      await tester.tap(diagnostics);
      await finishNavigation();
      expect(find.text('카드 브랜드 진단 (개발용)'), findsOneWidget);
      final scan = find.widgetWithText(FilledButton, '카드 스캔 및 판별 테스트');
      expect(tester.widget<FilledButton>(scan).onPressed, isNull);
    },
  );

  testWidgets(
    'app language and station names switch and persist independently',
    (tester) async {
      tester.view.physicalSize = const Size(420, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.platformDispatcher.localesTestValue = const [
        Locale('en', 'US'),
      ];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      const english = Locale('en');
      expect(AppLocalizationsEn().comparingCount(1), '1 card in comparison');
      expect(AppLocalizationsEn().comparingCount(3), '3 cards in comparison');
      await tester.pumpWidget(const IcCardReaderApp());
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        isNull,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('App language'), findsOneWidget);
      final themeY = tester
          .getTopLeft(find.byKey(const ValueKey('theme-mode-selector')))
          .dy;
      final appLanguageY = tester.getTopLeft(find.text('App language')).dy;
      final stationNamesY = tester.getTopLeft(find.text('Station names')).dy;
      expect(themeY, lessThan(appLanguageY));
      expect(appLanguageY, lessThan(stationNamesY));
      await tester.tap(find.text('Station names'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final stationChoice = find.byKey(
        const ValueKey(StationNameDisplayMode.japanese),
      );
      expect(stationChoice.hitTestable(), findsOneWidget);
      expect(tester.widget<ListTile>(stationChoice).selected, isTrue);
      final stationEnglish = find.byKey(
        const ValueKey(StationNameDisplayMode.english),
      );
      expect(stationEnglish.hitTestable(), findsOneWidget);
      await tester.tap(stationEnglish);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('App language'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final appKorean = find.byKey(const ValueKey(AppLanguage.korean));
      expect(appKorean.hitTestable(), findsOneWidget);
      await tester.tap(appKorean);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('ko'),
      );
      expect(
        tester
            .widget<CardReaderPage>(find.byType(CardReaderPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.english,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const IcCardReaderApp());
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('ko'),
      );
      expect(
        tester
            .widget<CardReaderPage>(find.byType(CardReaderPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.english,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('설정'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('앱 언어'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final appEnglish = find.byKey(const ValueKey(AppLanguage.english));
      expect(appEnglish.hitTestable(), findsOneWidget);
      await tester.tap(appEnglish);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        english,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'English station names require a supplied label and otherwise use Japanese',
    () {
      String display(String? english) => displayStationName(
        japanese: '新宿',
        korean: '신주쿠',
        english: english,
        mode: StationNameDisplayMode.english,
      );
      expect(display(null), '新宿');
      expect(display('  '), '新宿');
      expect(display('Shinjuku'), 'Shinjuku');
    },
  );

  testWidgets('English settings and scan failure fit 320dp with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.localesTestValue = const [Locale('en')];
    dispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(dispatcher.clearLocalesTestValue);
    addTearDown(dispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const IcCardReaderApp());
    await tester.pump();
    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.text('Station names'),
      130,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Station names'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showScanFailure(
                context,
                kind: CardScanFailureKind.tagLost,
                availability: CardReaderAvailability.enabled,
              ),
              child: const Text('Show failure'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show failure'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The card connection was interrupted'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Scan again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'English scan and history show readable labels and the same balance',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CardReaderPage(
            reader: _FakeCardReader(),
            stationDatabase: AssetStationDatabase.fromCsv(
              '지역,노선,역,사업자,노선명,역명,비고\n',
            ),
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
            stationNameDisplayMode: StationNameDisplayMode.japanese,
            onStationNameDisplayModeChanged: (_) {},
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text('Scan IC card'), 120);
      await Scrollable.ensureVisible(
        tester.element(find.text('Scan IC card')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Scan IC card'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Current card balance'), findsOneWidget);
      expect(find.text('¥994'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('View transactions'), 150);
      await Scrollable.ensureVisible(
        tester.element(find.text('View transactions')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('View transactions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Current card balance'), findsOneWidget);
      expect(find.text('¥994'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Train ride'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Train ride'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapsChannel, null);
  });
  testWidgets('shows the privacy notice and scan action', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ko')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const IcCardReaderApp());

    await tester.scrollUntilVisible(find.text('IC 카드 스캔'), 120);
    expect(find.text('IC 카드 스캔'), findsOneWidget);
    expect(find.text('베타 · 실기기 검증 중'), findsNothing);
    expect(find.text('NFC 사용 가능'), findsNothing);
    await tester.scrollUntilVisible(find.text('카드 데이터는 이 기기에서만 처리합니다'), 200);
    expect(find.text('카드 데이터는 이 기기에서만 처리합니다'), findsOneWidget);
  });

  testWidgets(
    'tools tab opens features and preserves four tabs and station setting',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: CardReaderPage(
            reader: _FakeCardReader(),
            appUpdateService: _FakeAppUpdateService(
              const AppUpdateStatus.latest(),
            ),
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
            stationNameDisplayMode: StationNameDisplayMode.korean,
            onStationNameDisplayModeChanged: (_) {},
          ),
        ),
      );
      await tester.pump();
      final headerTop = tester.getTopLeft(find.byType(MainPageHeader)).dy;
      void expectHeader(String title) {
        final finder = find.byType(MainPageHeader);
        expect(finder, findsOneWidget);
        expect(tester.widget<MainPageHeader>(finder).title, title);
        expect(tester.getTopLeft(finder).dy, headerTop);
      }

      expectHeader('IC 카드 리더');
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('이용내역'),
        ),
      );
      await tester.pumpAndSettle();
      expectHeader('이용내역');
      expect(find.byTooltip('IC 카드 스캔'), findsNothing);
      expect(find.byKey(const ValueKey('history-export')), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('홈'),
        ),
      );
      await tester.pump();
      expect(find.text('컨택리스 노선'), findsNothing);
      expect(find.text('교통패스 비교'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('여러 카드 잔액 비교'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('여러 카드 잔액 비교'), findsOneWidget);
      final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(nav.destinations.length, 4);
      expect(nav.selectedIndex, 0);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('도구'),
        ),
      );
      await tester.pumpAndSettle();
      expectHeader('도구');
      final timerTile = find.byKey(const ValueKey('tools-alighting-timer'));
      expect(
        tester.widget<ToolsPage>(find.byType(ToolsPage)).onOpenAlightingTimer,
        isNotNull,
      );
      await tester.ensureVisible(timerTile);
      await tester.pumpAndSettle();
      await tester.tap(timerTile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MitaTimerPage), findsOneWidget);
      expect(
        tester
            .widget<MitaTimerPage>(find.byType(MitaTimerPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.korean,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('교통패스 비교'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      expect(find.text('교통패스 비교'), findsOneWidget);
      await tester.tap(find.text('교통패스 비교'));
      await tester.pumpAndSettle();
      expect(find.byType(PassSelectionPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('tools-station-maps')),
      );
      await tester.tap(find.byKey(const ValueKey('tools-station-maps')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(StationMapPage), findsOneWidget);
      expect(
        tester
            .widget<StationMapPage>(find.byType(StationMapPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.korean,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await tester.tap(find.text('컨택리스 노선'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ContactlessPage), findsOneWidget);
      expect(
        tester
            .widget<ContactlessPage>(find.byType(ContactlessPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.korean,
      );
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byType(CardReaderPage), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.ensureVisible(find.text('코인락커 찾기'));
      await tester.tap(find.text('코인락커 찾기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CoinLockerPage), findsOneWidget);
      expect(
        tester
            .widget<CoinLockerPage>(find.byType(CoinLockerPage))
            .stationNameDisplayMode,
        StationNameDisplayMode.korean,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('설정'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      expectHeader('설정');
      await tester.scrollUntilVisible(find.text('역명 표기'), 150);
      expect(find.text('역명 표기'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('홈'),
        ),
      );
      // The home card has a continuous illustration animation.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // The additional stamp card extends the lazy home list. Returning from
      // Settings may restore a scroll offset; find the scan action by scrolling.
      await tester.scrollUntilVisible(find.text('IC 카드 스캔'), -150);
      expect(find.text('IC 카드 스캔'), findsOneWidget);
      expect(find.text('컨택리스 노선'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('checks for a Play update on home and exposes it in settings', (
    tester,
  ) async {
    final updateService = _FakeAppUpdateService(
      const AppUpdateStatus.available(AppUpdateInstallMode.flexible),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CardReaderPage(
          reader: _FakeCardReader(),
          appUpdateService: updateService,
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.japanese,
          onStationNameDisplayModeChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.byKey(const ValueKey('home-update-banner')), findsOneWidget);
    expect(find.text('새 버전이 있어요'), findsOneWidget);
    // A canceled (normally completed) Play flow must permit another attempt.
    await tester.tap(find.text('업데이트'));
    await tester.pump();
    expect(updateService.startCount, 1);
    expect(find.text('여는 중'), findsNothing);
    updateService.failNext = true;
    await tester.tap(find.text('업데이트'));
    await tester.pump();
    expect(updateService.startCount, 2);
    expect(find.text('여는 중'), findsNothing);
    expect(find.text('업데이트를 시작하지 못했습니다. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    await tester.tap(find.text('업데이트'));
    await tester.pump();
    expect(updateService.startCount, 3);
    expect(find.text('여는 중'), findsNothing);

    await tester.tap(find.text('설정'));
    await tester.pump();
    expect(find.text('새 버전이 홈 화면에 안내됩니다.'), findsOneWidget);
    expect(find.text('업데이트 시작'), findsNothing);
  });

  testWidgets('shows the scan result and opens parsed history', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CardReaderPage(
          reader: _FakeCardReader(),
          stationDatabase: AssetStationDatabase.fromCsv(
            '지역,노선,역,사업자,노선명,역명,비고\n',
          ),
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.japanese,
          onStationNameDisplayModeChanged: (_) {},
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('IC 카드 스캔'), 120);
    await tester.pump();
    await tester.tap(find.text('IC 카드 스캔'));
    await tester.pumpAndSettle();

    expect(find.text('현재 카드 잔액'), findsOneWidget);
    expect(find.text('¥994'), findsOneWidget);
    expect(find.text('읽은 블록'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('scan-details')));
    await tester.pumpAndSettle();
    expect(find.text('읽은 블록'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('이용내역 보기'), 200);
    expect(find.text('이용내역 보기'), findsOneWidget);

    await tester.tap(find.text('이용내역 보기'));
    await tester.pump();

    expect(find.text('최근 스캔 · 1개 기록'), findsNothing);
    expect(
      tester.widget<HistoryListPage>(find.byType(HistoryListPage)).histories,
      hasLength(1),
    );
    expect(find.text('현재 카드 잔액'), findsOneWidget);
    expect(find.text('가장 최근 기록 기준'), findsOneWidget);
    expect(find.text('¥994'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('계산 불가'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('계산 불가'), findsOneWidget);

    await Scrollable.ensureVisible(
      tester.element(find.text('계산 불가')),
      alignment: 0.5,
    );
    await tester.pump();
    expect(find.text('계산 불가').hitTestable(), findsOneWidget);
    await tester.tap(find.text('계산 불가'));
    await tester.pumpAndSettle();

    expect(find.text('금액을 계산할 수 없습니다'), findsOneWidget);
    expect(find.text('거래 유형'), findsNothing);
    expect(find.text('기술 정보'), findsNothing);
    expect(find.text('단말 / 처리 코드'), findsNothing);
    expect(find.textContaining('그보다 오래된 잔액 기록이 없어'), findsOneWidget);
    final routeNames = tester.widgetList<Text>(find.text('역 정보 미등록'));
    expect(routeNames, hasLength(2));
    expect(routeNames.every((text) => text.style?.fontSize == 18), isTrue);
    expect(
      routeNames.every((text) => text.style?.fontWeight == FontWeight.w700),
      isTrue,
    );

    await tester.dragUntilVisible(
      find.text('이 내역의 오류 제보하기'),
      find.byKey(const ValueKey('receipt-scroll')),
      const Offset(0, -200),
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('이 내역의 오류 제보하기')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 내역의 오류 제보하기'));
    await tester.pumpAndSettle();

    expect(find.text('선택한 이용내역'), findsOneWidget);
    expect(find.text('01-A5-78 → 01-AC-38'), findsOneWidget);
    expect(find.text('1/3 단계'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('report-progress-segment-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('report-progress-segment-2')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.text('어떤 정보가 잘못되었나요?')).style?.fontWeight,
      FontWeight.w700,
    );
    expect(
      tester.widget<Text>(find.text('역 정보가 없거나 잘못됨')).style?.fontWeight,
      FontWeight.w500,
    );
  });

  testWidgets('shows the current journey after a verified entry scan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CardReaderPage(
          reader: _CurrentGateTravelReader(),
          stationDatabase: AssetStationDatabase.fromCsv(
            'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n'
            '0,227,88,00,E3,58,東京地下鉄,千代田線,赤坂\n',
          ),
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.japanese,
          onStationNameDisplayModeChanged: (_) {},
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('IC 카드 스캔'), 120);
    await tester.pump();
    await tester.tap(find.text('IC 카드 스캔'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.text('현재 카드 잔액'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();

    expect(find.text('IC 카드 리더'), findsOneWidget);
    expect(find.textContaining('최근 스캔'), findsNothing);
    await tester.scrollUntilVisible(find.text('현재 이동 중'), 200);
    expect(find.text('현재 이동 중'), findsOneWidget);
    expect(find.text('赤坂에서 입장하여 이동 중입니다.'), findsOneWidget);
    expect(find.text('東京地下鉄 · 千代田線'), findsOneWidget);
  });

  testWidgets('keeps the scan countdown independent from disabled animations', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final reader = _PendingCardReader();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CardReaderPage(
          reader: reader,
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.japanese,
          onStationNameDisplayModeChanged: (_) {},
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('IC 카드 스캔'), 120);
    await tester.pump();
    await tester.tap(find.text('IC 카드 스캔'));
    await tester.pump();

    expect(find.text('스캔 대기 시간 · 남은 시간 30초'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('스캔 대기 시간 · 남은 시간 0초'), findsNothing);
    expect(find.text('스캔 대기 시간 · 남은 시간 28초'), findsOneWidget);

    await tester.tap(find.byTooltip('스캔 취소'));
    await tester.pump();
    expect(reader.cancelled, isTrue);
  });

  testWidgets('keeps an unverified bus signature unidentified', (tester) async {
    const parser = TransitHistoryParser();
    final histories = parser.parse([
      _rawBlock(0, '050D000F34E30D2B0000B60700012740'),
      _rawBlock(1, 'C849000034E378CAC0CE880800012600'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: const {},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('버스 회사 미확인'), findsOneWidget);
    await _tapHistoryItem(tester, find.text('버스 회사 미확인'));
    await tester.pumpAndSettle();

    expect(find.text('버스 회사'), findsOneWidget);
    expect(find.text('버스 회사 확인 불가'), findsOneWidget);
  });

  testWidgets('shows the physical simple-gate rail route', (tester) async {
    const parser = TransitHistoryParser();
    final histories = parser.parse([
      _rawBlock(0, '1701000234DE44244428EC0400000300'),
    ]);
    final database = AssetStationDatabase.fromCsv(
      'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n'
      '0,68,36,00,44,24,東海旅客鉄道,高山線,高山\n'
      '0,68,40,00,44,28,東海旅客鉄道,高山線,飛騨古川\n',
    );
    final stations = database.resolvePair(
      boardingCode: const StationCode(
        regionCode: 0x00,
        lineCode: 0x44,
        stationCode: 0x24,
      ),
      alightingCode: const StationCode(
        regionCode: 0x00,
        lineCode: 0x44,
        stationCode: 0x28,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: {0: stations},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('철도 이용'), findsOneWidget);
    expect(find.text('高山  →  飛騨古川'), findsOneWidget);
  });

  testWidgets('shows CA 46 only as a purchase without a guessed place', (
    tester,
  ) async {
    const parser = TransitHistoryParser();
    final histories = parser.parse([
      _rawBlock(0, 'CA46000034E35DA49B0AE60000000900'),
      _rawBlock(1, '1701000234DE44244428EC0400000800'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: const {},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('history-row-0')),
        matching: find.text('물품 구매'),
      ),
      findsOneWidget,
    );
    expect(find.text('-¥1030'), findsOneWidget);
    expect(find.textContaining('9B-0A'), findsNothing);
    expect(find.textContaining('편의점'), findsNothing);
    expect(find.textContaining('자판기'), findsNothing);
  });

  testWidgets('uses green for a charge amount', (tester) async {
    const parser = TransitHistoryParser();
    final histories = parser.parse([
      _rawBlock(0, 'C849000034E378CAC0CE880800012600'),
      _rawBlock(1, '050D000F34E30D2A0000B80000012540'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: const {},
            onScan: () {},
          ),
        ),
      ),
    );

    final amount = tester.widget<Text>(find.text('+¥2000'));
    expect(amount.style?.color, AppColors.success);
    expect(find.text('매장에서 충전'), findsOneWidget);
    expect(find.textContaining('편의점'), findsNothing);

    await _tapHistoryItem(tester, find.text('+¥2000'));
    await tester.pumpAndSettle();

    final detailAmount = tester.widget<Text>(find.text('+¥2,000'));
    expect(detailAmount.style?.color, AppColors.success);
    expect(find.text('매장 단말'), findsOneWidget);
    expect(find.text('확인할 수 없음'), findsOneWidget);
  });

  testWidgets('shows the station for a ticket-machine charge', (tester) async {
    const parser = TransitHistoryParser();
    final histories = parser.parse([
      _rawBlock(0, '0802000030F6E91F0000A60400000FC0'),
    ]);
    final database = AssetStationDatabase.fromCsv(
      'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n'
      '3,233,31,03,E9,1F,福岡市交通局,3号線(七隈線),天神南\n',
    );
    final location = database.resolve(
      const StationCode(regionCode: 0x03, lineCode: 0xE9, stationCode: 0x1F),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: const {},
            transactionLocations: {0: location},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('자동발권기에서 충전 · 天神南'), findsOneWidget);
    await _tapHistoryItem(tester, find.text('자동발권기에서 충전 · 天神南'));
    await tester.pumpAndSettle();

    expect(find.text('충전 방식'), findsOneWidget);
    expect(find.text('자동발권기'), findsOneWidget);
    expect(find.text('충전 장소'), findsOneWidget);
    expect(find.text('天神南 · 3号線(七隈線)'), findsOneWidget);
  });

  testWidgets('shows a balance from an initialization-only card', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: const [],
            currentBalance: 500,
            stationPairs: const {},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('초기 잔액 기록 기준'), findsOneWidget);
    expect(find.text('¥500'), findsOneWidget);
    expect(find.text('이 카드에는 표시할 이용내역이 없습니다'), findsOneWidget);
    expect(find.text('초기 잔액 기록만 확인되었습니다.'), findsOneWidget);
  });

  testWidgets('shows 21 02 as a station-terminal charge without a place', (
    tester,
  ) async {
    final history = const TransitHistoryParser().parse([
      _rawBlock(0, '21020000350DAC3800007B1700005E40'),
    ]).single;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HistoryDetailPage(history: history),
      ),
    );

    expect(find.text('충전'), findsWidgets);
    expect(find.text('역 단말'), findsOneWidget);
    expect(find.text('확인할 수 없음'), findsWidgets);
    expect(find.textContaining('中部国際空港'), findsNothing);
    expect(find.textContaining('자동발권기'), findsNothing);
  });

  testWidgets('shows the two verified Iyotetsu Takahama line routes', (
    tester,
  ) async {
    // compute/asset IO needs real time; pumpAndSettle only advances fake frames.
    await tester.runAsync(StationCoordinateRepository.load);
    const overrideCsv =
        'region_code,line_code,station_code,operator_name,line_name,station_name,evidence,source_note\n'
        '3,197,23,伊予鉄道,高浜線,松山市,verified_fixture,test\n'
        '3,197,27,伊予鉄道,高浜線,古町,verified_fixture,test\n'
        '3,197,39,伊予鉄道,高浜線,梅津寺,verified_fixture,test\n';
    final database = AssetStationDatabase.fromCsv(
      'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n',
      overrideCsv: overrideCsv,
    );
    final histories = const TransitHistoryParser().parse([
      _rawBlock(0, '1601000234FEC51BC5275F0600005AF0'),
      _rawBlock(1, '1601000234FEC527C517A70400005CF0'),
    ]);
    final firstPair = database.resolvePair(
      boardingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x1B,
      ),
      alightingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x27,
      ),
    );
    final secondPair = database.resolvePair(
      boardingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x27,
      ),
      alightingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x17,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: {0: firstPair, 1: secondPair},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('古町  →  梅津寺'), findsOneWidget);
    expect(find.text('梅津寺  →  松山市'), findsOneWidget);
    expect(find.textContaining('聖蹟桜ヶ丘'), findsNothing);
    expect(find.textContaining('東府中'), findsNothing);

    await _tapHistoryItem(tester, find.text('古町  →  梅津寺'));
    // Finish route animation, then let native/asset callbacks use real time.
    await tester.pump(const Duration(milliseconds: 350));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('古町'), findsOneWidget);
    expect(find.text('梅津寺'), findsOneWidget);
    expect(find.textContaining('伊予鉄道'), findsWidgets);
    expect(find.textContaining('高浜線'), findsWidgets);
  });

  testWidgets('shows Iyotetsu without choosing bus or tram', (tester) async {
    final history = const TransitHistoryParser().parse([
      _rawBlock(0, '050D000F34FC0F3D00002F0700004FC0'),
    ]).single;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: [history],
            currentBalance: history.balance,
            stationPairs: const {},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('버스·노면전차 이용'), findsOneWidget);
    expect(find.text('伊予鉄道'), findsOneWidget);
    expect(find.text('버스 이용'), findsNothing);
    expect(find.text('노면전차 이용'), findsNothing);
    expect(find.textContaining('市内電車'), findsNothing);
    expect(find.textContaining('伊予鉄バス'), findsNothing);

    await _tapHistoryItem(tester, find.text('伊予鉄道'));
    await tester.pumpAndSettle();
    expect(find.text('버스·노면전차 이용'), findsWidgets);
    expect(find.text('버스 회사'), findsOneWidget);
    expect(find.text('伊予鉄道'), findsOneWidget);
    expect(find.text('승차역'), findsNothing);
    expect(find.text('하차역'), findsNothing);
  });

  testWidgets('shows the Iyotetsu Gunchu route with adjacent balance amount', (
    tester,
  ) async {
    await tester.runAsync(StationCoordinateRepository.load);
    const overrideCsv =
        'region_code,line_code,station_code,operator_name,line_name,station_name,evidence,source_note\n'
        '3,197,1,伊予鉄道,郡中線,郡中港,verified_fixture,test\n'
        '3,197,23,伊予鉄道,伊予鉄道郊外電車,松山市,verified_fixture,test\n';
    final database = AssetStationDatabase.fromCsv(
      'region,line,station,region_hex,line_hex,station_hex,operator,line_name,station_name\n',
      overrideCsv: overrideCsv,
    );
    final histories = const TransitHistoryParser().parse([
      _rawBlock(0, '1601000234FCC501C517FF04000051F0'),
      _rawBlock(1, '050D000F34FC0F3D00002F0700004FC0'),
    ]);
    final pair = database.resolvePair(
      boardingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x01,
      ),
      alightingCode: const StationCode(
        regionCode: 3,
        lineCode: 0xC5,
        stationCode: 0x17,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryListPage(
            histories: histories,
            currentBalance: histories.first.balance,
            stationPairs: {0: pair},
            onScan: () {},
          ),
        ),
      ),
    );

    expect(find.text('郡中港  →  松山市'), findsOneWidget);
    expect(find.text('-¥560'), findsOneWidget);
    expect(find.textContaining('高浜線'), findsNothing);
    expect(find.textContaining('京王線'), findsNothing);

    await _tapHistoryItem(tester, find.text('郡中港  →  松山市'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('伊予鉄道 · 郡中線'), findsNWidgets(2));
    expect(find.text('郡中港'), findsOneWidget);
    expect(find.text('松山市'), findsOneWidget);
    expect(find.text('-¥560'), findsOneWidget);
    expect(find.textContaining('高浜線'), findsNothing);
  });
}

Future<void> _tapHistoryItem(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pump();
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
}

RawHistoryBlock _rawBlock(int index, String hexadecimal) => RawHistoryBlock(
  index: index,
  bytes: Uint8List.fromList([
    for (var offset = 0; offset < hexadecimal.length; offset += 2)
      int.parse(hexadecimal.substring(offset, offset + 2), radix: 16),
  ]),
);

class _FakeCardReader implements CardReader {
  @override
  Future<CardReaderAvailability> checkAvailability() async =>
      CardReaderAvailability.enabled;

  @override
  Future<bool> openNfcSettings() async => true;

  @override
  Future<void> cancel() async {}

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<CardScanResult> scan({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    return CardScanResult(
      scannedAt: DateTime(2026, 8, 9, 12, 30),
      blocks: [
        RawHistoryBlock(
          index: 0,
          bytes: Uint8List.fromList(const [
            0x16,
            0x01,
            0x00,
            0x02,
            0x34,
            0xE4,
            0xA5,
            0x78,
            0xAC,
            0x38,
            0xE2,
            0x03,
            0x00,
            0x01,
            0x29,
            0x50,
          ]),
        ),
      ],
    );
  }
}

class _CurrentGateTravelReader extends _FakeCardReader {
  @override
  Future<CardScanResult> scan({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final result = await super.scan(timeout: timeout);
    return CardScanResult(
      scannedAt: result.scannedAt,
      blocks: const [],
      currentGateTravel: const CurrentGateTravel(
        entryLineCode: 0xE3,
        entryStationCode: 0x58,
      ),
    );
  }
}

class _PendingCardReader implements CardReader {
  @override
  Future<CardReaderAvailability> checkAvailability() async =>
      CardReaderAvailability.enabled;

  @override
  Future<bool> openNfcSettings() async => true;

  final Completer<CardScanResult> _result = Completer<CardScanResult>();
  bool cancelled = false;

  @override
  Future<void> cancel() async {
    cancelled = true;
    if (!_result.isCompleted) {
      _result.completeError(
        const CardScanException(CardScanFailureKind.cancelled, '스캔을 취소했습니다.'),
      );
    }
  }

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<CardScanResult> scan({
    Duration timeout = const Duration(seconds: 30),
  }) => _result.future;
}

class _FakeAppUpdateService implements AppUpdateService {
  _FakeAppUpdateService(this.status);

  final AppUpdateStatus status;
  int startCount = 0;
  bool failNext = false;

  @override
  Future<AppUpdateStatus> checkForUpdate() async => status;

  @override
  Future<void> startUpdate(AppUpdateStatus status) async {
    startCount += 1;
    if (failNext) {
      failNext = false;
      throw StateError('Play update failed');
    }
  }
}

class _DeferredAppUpdateService implements AppUpdateService {
  _DeferredAppUpdateService(this.checkForUpdateCallback);

  final Future<AppUpdateStatus> Function() checkForUpdateCallback;

  @override
  Future<AppUpdateStatus> checkForUpdate() => checkForUpdateCallback();

  @override
  Future<void> startUpdate(AppUpdateStatus status) async {}
}
