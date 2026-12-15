import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import '../../../tool/station_stamp_archive/catalog.dart' show stampLines;
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_station_picker.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_art.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/two_finger_diagram.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'stamp_persistence_test.dart' show MemoryStampStore;
import 'stamp_test_support.dart' show app, showStampBookDiagram;

const preview = bool.fromEnvironment('STAMP_PREVIEW');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!preview) {
      return;
    }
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
  });
  void size(WidgetTester tester, Size s) {
    tester.view.physicalSize = s;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test(
    'book reuses 39 ordered eligible identities, 3 shared seals, 66 unique stations',
    () {
      expect(chuoSobuBookLine.stations.length, 39);
      expect(
        chuoSobuBookLine.stations.map((s) => s.id),
        stampLines
            .firstWhere((l) => l.id == chuoSobuBookLine.id)
            .stations
            .map((s) => s.id),
      );
      expect(chuoSobuBookLine.excludedStations, isEmpty);
      expect(chuoSobuBookLine.stations.first.japanese, '三鷹');
      expect(chuoSobuBookLine.stations.last.japanese, '千葉');
      final doc =
          jsonDecode(
                File(
                  'docs/design/stamp-book-chuo-sobu-2026-11-17/stations.json',
                ).readAsStringSync(),
              )
              as Map;
      expect(
        chuoSobuBookLine.stations.map((s) => s.id),
        (doc['rows'] as List).map((s) => s['id']),
      );
      expect(
        stampBookLines,
        containsAll([yamanoteStampLine, chuoSobuBookLine]),
      );
      expect({
        ...yamanoteStampStations.map((s) => s.id),
        ...chuoSobuBookStations.map((s) => s.id),
      }, hasLength(66));
      final shared = chuoSobuBookLine.stations.where(
        (s) => yamanoteStampStations.any((y) => y.id == s.id),
      );
      expect(shared.map((s) => s.japanese).toSet(), {'新宿', '代々木', '秋葉原'});
      expect(chuoSobuBookArt.length, 36);
      expect(chuoSobuBookArt.map((a) => a.asset).toSet().length, 36);
      expect(
        chuoSobuBookArtByStation.keys.toSet(),
        chuoSobuBookLine.stations
            .map((s) => s.id)
            .toSet()
            .difference(shared.map((s) => s.id).toSet()),
      );
      expect(stampBookLineKorean(chuoSobuBookLine), '주오·소부선');
      expect(
        chuoSobuBookLine.korean,
        '주오·소부선 각역정차',
        reason: 'nationwide catalog label is unchanged',
      );
    },
  );
  test(
    '39 coordinates preserve existing station code identity and projection',
    () async {
      final doc =
          jsonDecode(
                File(
                  'docs/design/stamp-book-chuo-sobu-2026-11-17/stations.json',
                ).readAsStringSync(),
              )
              as Map;
      final coordinates =
          jsonDecode(
                await rootBundle.loadString(
                  'assets/data/stations/station_coordinates_by_code.json',
                ),
              )
              as Map;
      for (var i = 0; i < 39; i++) {
        final r = doc['rows'][i];
        expect(
          (coordinates['records'] as List).any(
            (e) =>
                e['name'] == r['coordinateName'] &&
                e['code'].toString() == r['coordinateCode'].toString() &&
                e['operator'] == '東日本旅客鉄道' &&
                e['lat'] == chuoSobuBookCoordinates[i].$1 &&
                e['lon'] == chuoSobuBookCoordinates[i].$2,
          ),
          true,
          reason: r['ja'],
        );
      }
      final points = projectChuoSobu(const Size(2800, 1000));
      expect(points.length, 39);
      expect(points.toSet().length, 39);
      expect(points.first.dx, lessThan(points.last.dx));
      expect(
        points.every(
          (p) => p.dx >= 0 && p.dx <= 2800 && p.dy >= 0 && p.dy <= 1000,
        ),
        true,
      );
    },
  );
  test('36 image-generated transparent assets decode at 512 by 344', () async {
    for (final art in chuoSobuBookArt) {
      final data = await rootBundle.load(
        'assets/images/stamp_book_simple/${art.asset}.webp',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 512);
      expect(frame.image.height, 344);
      frame.image.dispose();
      codec.dispose();
    }
  });
  testWidgets(
    'collection extends to supported 66, shared progress and persistence without raw history',
    (tester) async {
      size(tester, const Size(390, 844));
      final store = MemoryStampStore();
      final session = StationStampSession(store: store);
      await session.restore();
      addTearDown(session.dispose);
      final mitaka = chuoSobuBookLine.stations.first.id;
      final outside = stampLines
          .expand((l) => l.stations)
          .firstWhere((s) => !stampBookStationIds.contains(s.id))
          .id;
      await tester.pumpWidget(
        app(
          StampBookPage(
            session: session,
            candidates: {mitaka, 'jr-east:shinjuku', outside},
            hasScan: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stamp-book-collect')));
      await tester.pumpAndSettle();
      await session.pendingSave;
      expect(session.collected, {mitaka, 'jr-east:shinjuku'});
      expect(store.ids.toSet(), session.collected);
      expect(session.countFor(yamanoteStampLine), 1);
      expect(session.countFor(chuoSobuBookLine), 2);
      expect(stampBookCollectedCount(session), 2);
      session.collect(chuoSobuBookLine.stations.map((s) => s.id));
      expect(stampBookCompletedCount(session), 1);
      expect(stampBookCollectedCount(session), 39);
      session.collect(yamanoteStampStations.map((s) => s.id));
      await session.pendingSave;
      expect(stampBookCompletedCount(session), 2);
      expect(stampBookCollectedCount(session), 66);
      expect(store.ids.length, 66);
      final restored = StationStampSession(store: store);
      addTearDown(restored.dispose);
      await restored.restore();
      expect(stampBookCollectedCount(restored), 66);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['ko', 'en']) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Chuo-Sobu seals and open geographic diagram $language dark=$dark scale=$scale',
          (tester) async {
            size(tester, Size(scale == 1 ? 375 : 320, 812));
            final session = StationStampSession()
              ..collect(chuoSobuBookLine.stations.take(3).map((s) => s.id));
            addTearDown(session.dispose);
            await tester.pumpWidget(
              app(
                StampBookLinePage(session: session, line: chuoSobuBookLine),
                language: language,
                dark: dark,
                scale: scale,
                mode: language == 'en'
                    ? StationNameDisplayMode.japaneseEnglish
                    : StationNameDisplayMode.korean,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(StampBookSeal), findsNWidgets(39));
            expect(
              find.text(language == 'ko' ? '주오·소부선' : 'Chuo-Sobu Line'),
              findsOneWidget,
            );
            expect(
              find.text(
                language == 'ko'
                    ? '각역정차 · 미타카–치바'
                    : 'Local service · Mitaka–Chiba',
              ),
              findsOneWidget,
            );
            expect(
              find.textContaining('3 / 39', findRichText: true),
              findsOneWidget,
            );
            if (preview && scale == 1) {
              await capture(tester, 'seals-$language-$dark');
            }
            await tester.tap(find.byKey(const ValueKey('stamp-book-tab-list')));
            await tester.pumpAndSettle();
            await showStampBookDiagram(tester);
            final map = tester.widget<YamanoteStampMap>(
              find.byType(YamanoteStampMap),
            );
            expect(map.kind, StampBookDiagramKind.chuoSobu);
            final diagram = tester.widget<TwoFingerDiagram>(
              find.byType(TwoFingerDiagram),
            );
            expect(diagram.minimumScale, .02);
            if (preview && scale == 1) {
              await capture(tester, 'diagram-$language-$dark');
            }
            await tester.scrollUntilVisible(
              find.byType(StampBookStationPicker),
              200,
              scrollable: find.byType(Scrollable).first,
            );
            expect(
              tester
                  .widget<StampBookStationPicker>(
                    find.byType(StampBookStationPicker),
                  )
                  .names
                  .length,
              39,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets('shared station uses exact original generated Yamanote asset', (
    tester,
  ) async {
    size(tester, const Size(375, 812));
    final shinjuku = chuoSobuBookLine.stations.firstWhere(
      (s) => s.id == 'jr-east:shinjuku',
    );
    await tester.pumpWidget(
      app(
        Scaffold(
          body: SizedBox(
            width: 80,
            child: StampBookSeal.station(station: shinjuku, collected: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<YamanoteStampArt>(find.byType(YamanoteStampArt)).index,
      16,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Chuo-Sobu starts with overview and can browse the last section',
    (tester) async {
      size(tester, const Size(375, 812));
      final session = StationStampSession();
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(StampBookLinePage(session: session, line: chuoSobuBookLine)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stamp-book-tab-list')));
      await tester.pumpAndSettle();
      await showStampBookDiagram(tester);
      var map = tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap));
      await tester.ensureVisible(find.byType(YamanoteStampMap));
      await tester.pumpAndSettle();
      expect(map.fitWhole, true);
      expect(map.controller.value.entry(0, 0), 1);
      final hint = find.text('역을 골라 구간 보기');
      final picker = find.byKey(const ValueKey('stamp-book-station-picker'));
      expect(
        tester.getBottomLeft(hint).dy,
        lessThan(tester.getTopLeft(picker).dy),
      );
      await tester.scrollUntilVisible(
        picker,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(picker);
      await tester.pumpAndSettle();
      final last = find.byKey(const ValueKey('stamp-book-station-option-38'));
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(YamanoteStampMap));
      await tester.pumpAndSettle();
      map = tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap));
      expect(map.selected, 38);
      expect(map.fitWhole, false);
      expect(map.kind!.sectionStationIndices(map.selected, overview: false), [
        34,
        35,
        36,
        37,
        38,
      ]);
      expect(find.textContaining(' – 지바 · 5개 역'), findsOneWidget);
      final next = find.byKey(const ValueKey('stamp-book-section-next'));
      expect(tester.widget<TextButton>(next).onPressed, isNull);
      final overview = find.byKey(
        const ValueKey('stamp-book-section-overview'),
      );
      await tester.ensureVisible(overview);
      await tester.pumpAndSettle();
      await tester.tap(overview);
      await tester.pumpAndSettle();
      expect(
        tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap)).fitWhole,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('short aliases and shared station searches reveal both lines', (
    tester,
  ) async {
    size(tester, const Size(375, 812));
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(app(StampBookBrowsePage(session: session)));
    await tester.pumpAndSettle();
    for (final query in ['주오소부선', 'Chuo Sobu', '中央総武', '千葉', '미타카']) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('stamp-book-chuo-sobu')),
        findsOneWidget,
        reason: query,
      );
      expect(
        find.byKey(const ValueKey('stamp-book-yamanote')),
        findsNothing,
        reason: query,
      );
    }
    await tester.enterText(find.byType(TextField), '新宿');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stamp-book-chuo-sobu')), findsOneWidget);
    expect(find.byKey(const ValueKey('stamp-book-yamanote')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('book caption omits encyclopedia qualifier without changing source', () {
    final station = chuoSobuBookLine.stations.firstWhere(
      (s) => s.japanese == '中野',
    );
    expect(station.korean, '나카노 역 (도쿄 도)');
    expect(stampStationName(station, StationNameDisplayMode.korean), '나카노');
  });
}

Future<void> capture(WidgetTester tester, String name) async {
  final images = tester.widgetList<Image>(find.byType(Image)).toList(),
      context = tester.element(find.byType(Scaffold).last);
  await tester.runAsync(
    () => Future.wait(images.map((i) => precacheImage(i.image, context))),
  );
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('stamp-preview')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await File(
      'docs/design/stamp-book-chuo-sobu-2026-11-17/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
