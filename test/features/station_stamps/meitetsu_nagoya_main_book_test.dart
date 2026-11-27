import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_resolution.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_style.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';

import 'stamp_persistence_test.dart' show MemoryStampStore;
import 'stamp_test_support.dart' show app, showStampBookDiagram;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('NH01–NH60, operator-scoped card codes, progress and restore', () async {
    final report =
        jsonDecode(
              File(
                'docs/design/stamp-book-meitetsu-nagoya-main-2026-11-20/stations.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final db = AssetStationDatabase.fromCsv(
      File(AssetStationDatabase.assetPath).readAsStringSync(),
      overrideCsv: File(
        AssetStationDatabase.overrideAssetPath,
      ).readAsStringSync(),
    );
    Set<String> collectCode(String key) {
      final c = key.split('/').map(int.parse).toList();
      final resolved = db.resolve(
        StationCode(regionCode: c[0], lineCode: c[1], stationCode: c[2]),
      );
      return StationStampSession.candidates([
        ResolvedStationPair(boarding: resolved, alighting: resolved),
      ]);
    }

    final rows = (report['rows'] as List).cast<Map<String, dynamic>>();
    expect(rows, hasLength(60));
    expect(
      stampBookStationIds,
      containsAll(meitetsuNagoyaMainBookStations.map((s) => s.id)),
    );
    expect(
      meitetsuNagoyaMainBookStations.map((s) => s.id),
      rows.map((r) => r['id']),
    );
    expect(meitetsuNagoyaMainBookStations.first.japanese, '豊橋');
    expect(meitetsuNagoyaMainBookStations.last.japanese, '名鉄岐阜');
    final store = MemoryStampStore();
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    for (final row in rows) {
      for (final code in (row['cardCodes'] as List).cast<String>()) {
        final award = collectCode(code);
        expect(award, {row['id']}, reason: code);
        session.collect(award);
      }
    }
    final mainIds = meitetsuNagoyaMainBookStations.map((s) => s.id).toSet();
    expect(stampBookLines, contains(meitetsuNagoyaMainBookLine));
    expect(rows.expand((row) => row['cardCodes'] as List), hasLength(70));
    expect(collectCode('1/165/50'), {meitetsuNagoyaMainBookStations.first.id});
    expect(collectCode('0/1/112'), isEmpty);
    expect(collectCode('1/129/58'), isNotEmpty);
    for (final code in (report['excludedCodes'] as List).cast<String>()) {
      expect(collectCode(code).intersection(mainIds), isEmpty, reason: code);
    }
    expect(session.completeFor(meitetsuNagoyaMainBookLine), isTrue);
    expect(stampBookCollectedCount(session), 60);
    await session.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.completeFor(meitetsuNagoyaMainBookLine), isTrue);
  });

  test('60 bundled stamps match the Nagoya Main Line stations', () async {
    final assets = meitetsuNagoyaMainBookArt.map((art) => art.asset).toSet();
    expect(assets, hasLength(60));
    expect(
      meitetsuNagoyaMainBookArt.map((art) => art.id),
      unorderedEquals(
        meitetsuNagoyaMainBookStations.map((station) => station.id),
      ),
    );
    for (final asset in assets) {
      final bytes = await rootBundle.load(
        'assets/images/stamp_book_simple/$asset.webp',
      );
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect((frame.image.width, frame.image.height), (512, 344));
      frame.image.dispose();
      codec.dispose();
    }
  });

  testWidgets('Chubu browse opens list first and the complete red diagram', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(app(StampBookBrowsePage(session: session)));
    Future<void> tap(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap('stamp-book-region-chubu');
    final line = 'stamp-book-line-${meitetsuNagoyaMainBookLine.id}';
    expect(find.byKey(ValueKey(line)), findsNothing);
    await tap('stamp-book-company-名古屋鉄道');
    await tap(line);
    await tap('stamp-book-tab-map');
    expect(
      find.byKey(const ValueKey('stamp-book-station-list')),
      findsOneWidget,
    );
    await showStampBookDiagram(tester);
    final map = tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap));
    final diagram = map.kind!;
    expect(diagram, StampBookDiagramKind.meitetsuNagoyaMain);
    expect(diagram.color, StampBookRouteColors.meitetsuNagoyaMain);
    expect(diagram.closed, isFalse);
    expect(diagram.usesSectionOverview, isTrue);
    expect(diagram.project(const Size(480, 682)).toSet(), hasLength(60));
    expect(diagram.sectionStationIndices(0, overview: true), hasLength(60));
    expect(map.fitWhole, isTrue);
    expect(find.text('주요 4역만 표시 · 역을 골라 구간 보기'), findsOneWidget);

    final mapFinder = find.byType(YamanoteStampMap);
    YamanoteStampMap currentMap() => tester.widget<YamanoteStampMap>(mapFinder);
    TestRecordingCanvas recordMap() {
      final paint = find.descendant(
        of: mapFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter is YamanoteStampMapPainter,
        ),
      );
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(paint)
          .painter!
          .paint(canvas, tester.getSize(paint));
      return canvas;
    }

    Set<Object?> markerCenters(TestRecordingCanvas canvas) => canvas.invocations
        .map((call) => call.invocation)
        .where((call) => call.memberName == #drawCircle)
        .map((call) => call.positionalArguments.first)
        .toSet();
    final overview = recordMap();
    expect(markerCenters(overview), hasLength(4));
    expect(
      overview.invocations.where(
        (call) => call.invocation.memberName == #drawPath,
      ),
      hasLength(1),
    );
    final overviewSemantics = tester
        .widget<Semantics>(
          find.descendant(
            of: mapFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  (widget.properties.label?.startsWith('도요하시:') ?? false),
            ),
          ),
        )
        .properties
        .label!;
    expect(overviewSemantics.split(', '), [
      '도요하시: 미수집',
      '히가시오카자키: 미수집',
      '메이테쓰나고야: 미수집',
      '메이테쓰기후: 미수집',
    ]);
    await tap('stamp-book-station-picker');
    expect(
      find.byKey(const ValueKey('stamp-book-station-option-59')),
      findsOneWidget,
    );
    await tap('stamp-book-station-option-35');
    expect(currentMap().fitWhole, isFalse);
    expect(markerCenters(recordMap()), hasLength(5));
    expect(currentMap().selected, 35);
    expect(diagram.sectionStationIndices(35, overview: false), [
      33,
      34,
      35,
      36,
      37,
    ]);
    expect(find.textContaining(' · 5개 역'), findsOneWidget);
    await tap('stamp-book-section-next');
    expect(currentMap().selected, 38);
    await tap('stamp-book-section-previous');
    expect(currentMap().selected, 35);
    await tap('stamp-book-section-overview');
    expect(currentMap().fitWhole, isTrue);
    expect(markerCenters(recordMap()), hasLength(4));
    expect(find.byKey(const ValueKey('stamp-book-section-next')), findsNothing);
    await tap('stamp-book-toggle-station-list');
    expect(
      find.byKey(const ValueKey('stamp-book-station-list')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(320, 740), const Size(812, 375)]) {
    testWidgets('Nagoya Main Line termini with large type at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = StationStampSession();
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookLinePage(session: session, line: meitetsuNagoyaMainBookLine),
          language: 'en',
          mode: StationNameDisplayMode.english,
          dark: true,
          scale: 2,
        ),
      );
      Future<void> tap(String key) async {
        final finder = find.byKey(ValueKey(key));
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap('stamp-book-tab-map');
      await showStampBookDiagram(tester);
      expect(
        find.text('4 key stations shown · Choose a station to view a section'),
        findsOneWidget,
      );
      final diagram = StampBookDiagramKind.meitetsuNagoyaMain;
      expect(diagram.sectionStationIndices(0, overview: false), [
        0,
        1,
        2,
        3,
        4,
      ]);
      expect(diagram.sectionStationIndices(59, overview: false), [
        55,
        56,
        57,
        58,
        59,
      ]);
      await tap('stamp-book-station-picker');
      await tap('stamp-book-station-option-0');
      final previous = find.byKey(
        const ValueKey('stamp-book-section-previous'),
      );
      expect(tester.widget<TextButton>(previous).onPressed, isNull);
      await tap('stamp-book-station-picker');
      await tap('stamp-book-station-option-59');
      final next = find.byKey(const ValueKey('stamp-book-section-next'));
      expect(tester.widget<TextButton>(next).onPressed, isNull);
      await tap('stamp-book-section-overview');
      final painter = tester.widget<YamanoteStampMap>(
        find.byType(YamanoteStampMap),
      );
      expect(painter.fitWhole, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
