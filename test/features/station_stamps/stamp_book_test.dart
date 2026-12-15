import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ic_card_reader/src/features/station_stamps/data/stamp_collection_store.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import '../../../tool/station_stamp_archive/catalog.dart' show stampLines;
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_art.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';
import 'package:ic_card_reader/src/features/card_reader/presentation/card_reader_page.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_reader.dart';
import 'package:ic_card_reader/src/features/card_reader/domain/card_scan_result.dart';
import 'package:ic_card_reader/src/features/app_update/domain/app_update_service.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'stamp_test_support.dart' show app, showStampBookDiagram;
import 'stamp_persistence_test.dart' show MemoryStampStore;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('restored stamps stay visible and new stamps appear first', (
    tester,
  ) async {
    final store = MemoryStampStore()..ids = ['jr-east:tokyo'];
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    await tester.pumpWidget(
      app(
        StampBookPage(session: session, candidates: const {}, hasScan: false),
      ),
    );
    expect(find.text('모은 도장'), findsNothing);
    expect(find.text('최근 모은 도장'), findsOneWidget);
    session.collect(['jr-east:ueno', 'jr-east:tokyo']);
    await tester.pumpAndSettle();
    expect(find.text('최근 모은 도장'), findsOneWidget);
    expect(session.recentlyCollected, ['jr-east:ueno', 'jr-east:tokyo']);
    await tester.tap(find.byKey(const ValueKey('stamp-preview-jr-east:ueno')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    session.clear();
    session.collect(['jr-east:tokyo']);
    await tester.pumpAndSettle();
    expect(session.recentlyCollected, ['jr-east:tokyo']);
  });
  const preview = bool.fromEnvironment('STAMP_PREVIEW');
  setUpAll(() async {
    if (preview) {
      for (final font in {
        'Preview': 'C:/Windows/Fonts/malgun.ttf',
        'PreviewLatin': 'C:/Windows/Fonts/arial.ttf',
        'PreviewJapanese': 'C:/Windows/Fonts/YuGothM.ttc',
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
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('30 generated stamp assets decode independently', () async {
    expect(yamanoteStampAssetIds.length, 30);
    expect(yamanoteStampAssetIds.toSet().length, 30);
    for (final id in yamanoteStampAssetIds) {
      final data = await rootBundle.load(
        'assets/images/stamp_book_simple/$id.webp',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 512, reason: id);
      expect(frame.image.height, 344, reason: id);
      frame.image.dispose();
      codec.dispose();
    }
  });
  void size(WidgetTester tester, Size value) {
    tester.view.physicalSize = value;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test(
    '30 original motifs, 30 coordinate pairs from the existing CC0 asset',
    () async {
      expect(yamanoteStampMotifs.length, 30);
      expect(yamanoteStampMotifs.map((m) => m.path).toSet().length, 30);
      final asset =
          jsonDecode(
                await rootBundle.loadString(
                  'assets/data/stations/station_coordinates_by_code.json',
                ),
              )
              as Map;
      final records = asset['records'] as List;
      for (var i = 0; i < 30; i++) {
        final s = yamanoteStampStations[i], c = yamanoteStampCoordinates[i];
        expect(
          records.any(
            (r) =>
                r['name'] == s.japanese &&
                (r['lat'] as num).toDouble() == c.$1 &&
                (r['lon'] as num).toDouble() == c.$2,
          ),
          true,
          reason: s.japanese,
        );
      }
      final points = projectYamanote(const Size(390, 550));
      expect(points.length, 30);
      expect(points.toSet().length, 30);
      expect(points[0].dx, greaterThan(points[16].dx));
      expect(points[8].dy, lessThan(points[23].dy));
    },
  );

  testWidgets(
    'new collector shares persistence and restricts collection to Yamanote',
    (tester) async {
      size(tester, const Size(390, 844));
      final store = MemoryStampStore();
      final session = StationStampSession(store: store);
      await session.restore();
      addTearDown(session.dispose);
      final outside = stampLines
          .expand((l) => l.stations)
          .firstWhere((s) => !stampBookStationIds.contains(s.id));
      await tester.pumpWidget(
        app(
          StampBookPage(
            session: session,
            candidates: {'jr-east:tokyo', outside.id},
            hasScan: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stamp-book-collect')));
      await tester.pumpAndSettle();
      await session.pendingSave;
      expect(session.collected, {'jr-east:tokyo'});
      expect(store.ids, ['jr-east:tokyo']);
      expect(find.text('새 도장 1개를 모았어요!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('stamp-result-confirm')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('stamp-book-collect')),
            )
            .onPressed,
        isNull,
      );
      expect(session.countFor(yamanoteStampLine), 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('read failure cannot overwrite collection, retry restores it', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    final store = MemoryStampStore()
      ..ids = ['jr-east:tokyo']
      ..readFailure = true;
    final session = StationStampSession(store: store);
    await session.restore();
    addTearDown(session.dispose);
    await tester.pumpWidget(
      app(
        StampBookPage(
          session: session,
          candidates: const {'jr-east:ueno'},
          hasScan: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('stamp-book-collect')),
          )
          .onPressed,
      isNull,
    );
    expect(store.writes, isEmpty);
    store.readFailure = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(session.collected, {'jr-east:tokyo'});
    expect(store.writes, isEmpty);
  });

  testWidgets('stamp book opens from Home only; other tools remain', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PreferencesStampCollectionStore.key: ['jr-east:tokyo'],
    });
    size(tester, const Size(390, 844));
    await tester.pumpWidget(
      app(
        CardReaderPage(
          themeMode: ThemeMode.light,
          onThemeModeChanged: (_) {},
          stationNameDisplayMode: StationNameDisplayMode.korean,
          onStationNameDisplayModeChanged: (_) {},
          reader: _Reader(),
          appUpdateService: _Update(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-stamp-book')),
      200,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const ValueKey('home-stamp-book'))),
      alignment: .5,
    );
    await tester.pump(const Duration(milliseconds: 100));
    final homeTicketRect = tester.getRect(
      find.byKey(const ValueKey('home-stamp-book')),
    );
    final session = tester
        .widget<StampBookHomeCard>(find.byType(StampBookHomeCard))
        .session;
    expect(session.ready, isFalse);
    expect(session.collected, isEmpty);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-stamp-ticket-count')))
          .data,
      '1',
    );
    final recentHistory = tester.getRect(find.text('최근 이용내역'));
    expect(recentHistory.bottom, lessThan(homeTicketRect.top));
    expect(
      homeTicketRect.bottom,
      lessThan(tester.getRect(find.text('지원 카드')).top),
    );
    if (preview) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => _capture(tester, 'home-card'));
    }
    await tester.tap(find.byKey(const ValueKey('home-stamp-book')));
    await tester.pumpAndSettle();
    expect(find.byType(StampBookPage), findsOneWidget);
    expect(session.ready, isTrue);
    expect(session.collected, {'jr-east:tokyo'});
    expect(
      Navigator.of(tester.element(find.byType(StampBookPage))).canPop(),
      true,
    );
    Navigator.of(tester.element(find.byType(StampBookPage))).pop();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('도구').last);
    await tester.pumpAndSettle();
    expect(find.text('역 스탬프'), findsNothing);
    expect(find.byKey(const ValueKey('tools-station-stamps')), findsNothing);
    for (final tool in [
      'pass-comparison',
      'contactless',
      'coin-locker',
      'station-maps',
    ]) {
      expect(find.byKey(ValueKey('tools-$tool')), findsOneWidget);
    }
    expect(find.byType(StampBookPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('book stays visible while its collection is restored', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    final store = MemoryStampStore()
      ..ids = ['jr-east:tokyo']
      ..barrier = Completer<void>();
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await tester.pumpWidget(
      app(
        StampBookPage(
          session: session,
          candidates: const {'jr-east:ueno'},
          hasScan: true,
        ),
      ),
    );
    expect(find.text('수집 기록을 불러오는 중이에요.'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('stamp-book-browse')), findsOneWidget);
    final collect = find.byKey(const ValueKey('stamp-book-collect'));
    expect(tester.widget<FilledButton>(collect).onPressed, isNull);
    store.barrier!.complete();
    await tester.pumpAndSettle();
    expect(session.collected, {'jr-east:tokyo'});
    expect(find.text('수집 기록을 불러오는 중이에요.'), findsNothing);
    expect(tester.widget<FilledButton>(collect).onPressed, isNotNull);
  });

  for (final language in ['ko', 'en']) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('home ticket $language dark=$dark scale=$scale', (
          tester,
        ) async {
          size(tester, Size(scale == 1 ? 375 : 320, 812));
          final session = StationStampSession()
            ..collect(yamanoteStampStations.take(12).map((s) => s.id));
          addTearDown(session.dispose);
          var taps = 0;
          await tester.pumpWidget(
            app(
              Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    RepaintBoundary(
                      key: const ValueKey('ticket-native-preview'),
                      child: StampBookHomeCard(
                        session: session,
                        onTap: () => taps++,
                      ),
                    ),
                  ],
                ),
              ),
              language: language,
              dark: dark,
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(language == 'ko' ? '스탬프 수첩 열기' : 'Open stamp book'),
            findsOneWidget,
          );
          expect(
            find.text(language == 'ko' ? '야마노테선' : 'Yamanote Line'),
            findsNothing,
          );
          final count = tester.widget<Text>(
            find.byKey(const ValueKey('home-stamp-ticket-count')),
          );
          final total = tester.widget<Text>(
            find.byKey(const ValueKey('home-stamp-ticket-total')),
          );
          expect(count.data, '12');
          expect(total.data, '/ ${stampBookStationIds.length}');
          expect(
            count.style!.fontSize,
            greaterThan(total.style!.fontSize! * 2),
          );
          final card = tester.getRect(
            find.byKey(const ValueKey('home-stamp-book')),
          );
          final stub = tester.getRect(
            find.byKey(const ValueKey('home-stamp-ticket-stub')),
          );
          expect(stub.right, closeTo(card.right, .1));
          expect(
            stub.width,
            closeTo(card.width * (scale == 1 ? .25 : .36), .1),
          );
          await tester.tap(
            find.byKey(const ValueKey('home-stamp-ticket-action')),
          );
          await tester.pumpAndSettle();
          await tester.tapAt(stub.center);
          await tester.pumpAndSettle();
          expect(taps, 2);
          expect(session.countFor(yamanoteStampLine), 12);
          expect(tester.takeException(), isNull);
          if (preview && scale == 1) {
            await _readyForCapture(tester);
            await tester.runAsync(
              () => _capture(
                tester,
                'native-ticket-$language-$dark',
                directory: 'docs/design/station-stamps-ticket-2026-11-17',
                boundaryKey: 'ticket-native-preview',
              ),
            );
          }
          session.collect([yamanoteStampStations[12].id]);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<Text>(
                  find.byKey(const ValueKey('home-stamp-ticket-count')),
                )
                .data,
            '13',
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
  testWidgets(
    'ticket preserves unknown restore state, scope, and semantic action',
    (tester) async {
      size(tester, const Size(375, 812));
      final store = MemoryStampStore()..ids = ['jr-east:tokyo'];
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      var taps = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          Scaffold(
            body: StampBookHomeCard(session: session, onTap: () => taps++),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('home-stamp-ticket-count')))
            .data,
        '—',
      );
      await session.restore();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('home-stamp-ticket-count')))
            .data,
        '1',
      );
      final outside = stampLines
          .expand((l) => l.stations)
          .firstWhere((s) => !stampBookStationIds.contains(s.id));
      expect(session.collect([outside.id]), 0);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('home-stamp-ticket-count')))
            .data,
        '1',
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(
          '역 스탬프. 전체 ${stampBookStationIds.length}개 중 1개 역 수집. 스탬프 수첩 열기',
        ),
      );
      expect(node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isTrue);
      await tester.tap(find.byKey(const ValueKey('home-stamp-book')));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.takeException(), isNull);
      handle.dispose();
    },
  );

  for (final language in ['ko', 'en']) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('book and diagram $language dark=$dark scale=$scale', (
          tester,
        ) async {
          size(tester, const Size(375, 812));
          final session = StationStampSession()
            ..collect(yamanoteStampStations.take(3).map((s) => s.id));
          addTearDown(session.dispose);
          final mode = language == 'en'
              ? StationNameDisplayMode.japaneseEnglish
              : StationNameDisplayMode.korean;
          await tester.pumpWidget(
            app(
              StampBookPage(
                session: session,
                candidates: const {},
                hasScan: false,
              ),
              language: language,
              dark: dark,
              scale: scale,
              mode: mode,
            ),
          );
          await tester.pumpAndSettle();
          if (preview && scale == 1) {
            await _readyForCapture(tester);
            await tester.runAsync(
              () => _capture(tester, 'overview-$language-$dark'),
            );
          }
          final leftMetric = tester.getRect(
            find.byKey(const ValueKey('stamp-summary-collected')),
          );
          final rightMetric = tester.getRect(
            find.byKey(const ValueKey('stamp-summary-completed')),
          );
          final divider = tester.getRect(
            find.byKey(const ValueKey('stamp-summary-divider')),
          );
          expect(
            divider.center.dx,
            closeTo((leftMetric.left + rightMetric.right) / 2, .1),
          );
          expect(leftMetric.right, lessThan(divider.center.dx));
          expect(rightMetric.left, greaterThan(divider.center.dx));
          final completedLabel = find.text(
            language == 'en' ? 'Completed lines' : '완료 노선',
          );
          expect(
            tester.getRect(completedLabel).center.dx,
            greaterThan(divider.center.dx),
          );
          expect(
            tester.getRect(completedLabel).left,
            closeTo(rightMetric.left, .1),
          );
          final collection = find.byKey(
            const ValueKey('stamp-book-collection-toggle'),
          );
          await tester.ensureVisible(collection);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('stamp-book-yamanote')),
            findsOneWidget,
          );
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('stamp-book-yamanote')),
            150,
          );
          await Scrollable.ensureVisible(
            tester.element(find.byKey(const ValueKey('stamp-book-yamanote'))),
            alignment: .5,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('stamp-book-yamanote')));
          await tester.pumpAndSettle();
          expect(find.byType(YamanoteStampBookLinePage), findsOneWidget);
          expect(find.byType(StampBookSeal), findsNWidgets(30));
          expect(tester.takeException(), isNull);
          if (preview && scale == 1) {
            await _readyForCapture(tester);
            await tester.runAsync(
              () => _capture(tester, 'stamps-$language-$dark'),
            );
          }
          await tester.ensureVisible(
            find.byKey(const ValueKey('stamp-book-tab-list')),
          );
          await tester.tap(find.byKey(const ValueKey('stamp-book-tab-list')));
          await tester.pumpAndSettle();
          await showStampBookDiagram(tester);
          expect(find.byType(YamanoteStampMap), findsOneWidget);
          expect(tester.takeException(), isNull);
          if (preview && scale == 1) {
            await tester.runAsync(
              () => _capture(tester, 'map-$language-$dark'),
            );
          }
          await tester.scrollUntilVisible(
            find.byTooltip(language == 'en' ? 'Zoom in' : '확대'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await Scrollable.ensureVisible(
            tester.element(find.byTooltip(language == 'en' ? 'Zoom in' : '확대')),
            alignment: .5,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(language == 'en' ? 'Zoom in' : '확대'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
  testWidgets('landscape overview, home card, and seal responsive', (
    tester,
  ) async {
    size(tester, const Size(812, 375));
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(
      app(
        StampBookPage(session: session, candidates: const {}, hasScan: false),
        scale: 2,
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: StampBookHomeCard(session: session, onTap: () {}),
        ),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('normal small phone has four seals in each row', (tester) async {
    size(tester, const Size(375, 812));
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(app(YamanoteStampBookLinePage(session: session)));
    await tester.pumpAndSettle();
    final seals = find.byType(StampBookSeal);
    final first = tester.getRect(seals.at(0));
    for (var i = 1; i < 4; i++) {
      expect(tester.getRect(seals.at(i)).top, first.top);
      expect(tester.getRect(seals.at(i)).left, greaterThan(first.left));
    }
    expect(tester.getRect(seals.at(4)).top, greaterThan(first.bottom));
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'summary keeps right completion and divider at narrow 200 percent',
    (tester) async {
      size(tester, const Size(320, 700));
      final session = StationStampSession()
        ..collect(yamanoteStampStations.map((s) => s.id));
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookPage(session: session, candidates: const {}, hasScan: false),
          language: 'en',
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      final completed = find.byKey(const ValueKey('stamp-summary-completed'));
      final collected = find.byKey(const ValueKey('stamp-summary-collected'));
      expect(
        find.descendant(of: completed, matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: collected, matching: find.text('30')),
        findsOneWidget,
      );
      final divider = tester.widget<VerticalDivider>(
        find.byKey(const ValueKey('stamp-summary-divider')),
      );
      expect(divider.thickness, 1);
      expect(
        tester.getRect(completed).left,
        greaterThan(tester.getRect(collected).right),
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('all seal artwork moves down without moving Japanese lettering', (
    tester,
  ) async {
    size(tester, const Size(375, 812));
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(app(YamanoteStampBookLinePage(session: session)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 30; i++) {
      final seal = find.byType(StampBookSeal).at(i);
      final positions = tester
          .widgetList<Positioned>(
            find.descendant(of: seal, matching: find.byType(Positioned)),
          )
          .toList();
      final art = positions.firstWhere((p) => p.child is YamanoteStampArt);
      final label = positions.firstWhere((p) => p.child is Center);
      final side = tester.getSize(seal).width;
      expect(art.top, closeTo(side * .18, .001));
      expect(art.height, closeTo(side * .4, .001));
      expect(label.top, closeTo(side * .59, .001));
      expect(art.top! + art.height!, lessThan(label.top!));
    }
    expect(tester.takeException(), isNull);
  });
  testWidgets('only Takanawa lettering shrinks and stays inside the seal', (
    tester,
  ) async {
    size(tester, const Size(375, 812));
    for (final side in [64.0, 78.0, 120.0]) {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: const ValueKey('takanawa-preview'),
                child: SizedBox(
                  width: side,
                  child: const StampBookSeal(index: 25, collected: true),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final label = find.byKey(
        const ValueKey('stamp-japanese-jr-east:takanawa-gateway'),
      );
      final text = tester.widget<Text>(label);
      expect(text.data, '高輪\nゲートウェイ');
      expect(
        text.style!.fontSize,
        closeTo((side * .095).clamp(6.0, 16.0), .001),
      );
      final paragraph = tester.renderObject<RenderParagraph>(label);
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.data!.length),
      );
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout(maxWidth: paragraph.size.width);
      expect(painter.computeLineMetrics().length, 2);
      painter.dispose();
      final circle = tester.getRect(find.byType(AspectRatio));
      for (final box in boxes) {
        for (final point in [
          box.toRect().topLeft,
          box.toRect().topRight,
          box.toRect().bottomLeft,
          box.toRect().bottomRight,
        ]) {
          expect(
            (paragraph.localToGlobal(point) - circle.center).distance,
            lessThan(side / 2 - 1.6),
          );
        }
      }
      expect(tester.takeException(), isNull);
      if (preview && side == 78) {
        await _readyForCapture(tester);
        await tester.runAsync(
          () => _capture(
            tester,
            'takanawa-label-smaller',
            boundaryKey: 'takanawa-preview',
          ),
        );
      }
    }
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(app(YamanoteStampBookLinePage(session: session)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 30; i++) {
      if (i == 25) continue;
      final side = tester.getSize(find.byType(StampBookSeal).at(i)).width;
      final text = tester.widget<Text>(
        find.byKey(ValueKey('stamp-japanese-${yamanoteStampStations[i].id}')),
      );
      expect(
        text.style!.fontSize,
        closeTo((side * .135).clamp(10.0, 22.0), .001),
      );
    }
  });
  for (final mode in StationNameDisplayMode.values) {
    testWidgets('station settings and diagram selector $mode', (tester) async {
      size(tester, const Size(320, 700));
      final session = StationStampSession();
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(YamanoteStampBookLinePage(session: session), mode: mode),
      );
      await tester.pumpAndSettle();
      final name = stampStationName(yamanoteStampStations[1], mode);
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('stamp-caption-jr-east:kanda')),
            )
            .data,
        name,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('stamp-japanese-jr-east:kanda')),
            )
            .data,
        '神田',
      );
      await tester.tap(find.byKey(const ValueKey('stamp-book-tab-list')));
      await tester.pumpAndSettle();
      await showStampBookDiagram(tester);
      final selector = find.byKey(const ValueKey('stamp-book-station-picker'));
      await tester.scrollUntilVisible(selector, 200);
      await Scrollable.ensureVisible(tester.element(selector), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('stamp-book-station-option-1')),
      );
      await tester.pumpAndSettle();
      final map = tester.widget<YamanoteStampMap>(
        find.byType(YamanoteStampMap),
      );
      expect(map.selected, 1);
      expect(session.count, 0);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _capture(
  WidgetTester tester,
  String name, {
  String directory = 'docs/design/station-stamps-simple-2026-11-17',
  String boundaryKey = 'stamp-preview',
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(ValueKey(boundaryKey)),
  );
  final image = await boundary.toImage(pixelRatio: 3);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final dir = Directory(directory);
  await dir.create(recursive: true);
  await File('${dir.path}/$name.png').writeAsBytes(data!.buffer.asUint8List());
}

Future<void> _readyForCapture(WidgetTester tester) async {
  final images = tester.widgetList<Image>(find.byType(Image)).toList();
  final context = tester.element(find.byType(Scaffold).last);
  await tester.runAsync(
    () =>
        Future.wait(images.map((image) => precacheImage(image.image, context))),
  );
  await tester.pumpAndSettle();
}

class _Reader implements CardReader {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<CardReaderAvailability> checkAvailability() async =>
      CardReaderAvailability.enabled;
  @override
  Future<bool> openNfcSettings() async => true;
  @override
  Future<void> cancel() async {}
  @override
  Future<CardScanResult> scan({
    Duration timeout = const Duration(seconds: 30),
  }) async => throw UnimplementedError();
}

class _Update implements AppUpdateService {
  @override
  Future<AppUpdateStatus> checkForUpdate() async =>
      const AppUpdateStatus.unknown();
  @override
  Future<void> startUpdate(AppUpdateStatus status) async {}
}
