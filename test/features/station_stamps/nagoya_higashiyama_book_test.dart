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

  test('H01–H22, operator-scoped card codes, progress and restore', () async {
    final report =
        jsonDecode(
              File(
                'docs/design/stamp-book-nagoya-higashiyama-2026-11-20/stations.json',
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
    expect(rows, hasLength(22));
    expect(
      stampBookStationIds,
      containsAll(nagoyaHigashiyamaBookStations.map((s) => s.id)),
    );
    expect(
      nagoyaHigashiyamaBookStations.map((s) => s.id),
      rows.map((r) => r['id']),
    );
    expect(nagoyaHigashiyamaBookStations.first.japanese, '高畑');
    expect(nagoyaHigashiyamaBookStations.last.japanese, '藤が丘');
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
    for (final code in (report['excludedCodes'] as List).cast<String>()) {
      expect(collectCode(code), isEmpty, reason: code);
    }
    expect(session.completeFor(nagoyaHigashiyamaBookLine), isTrue);
    expect(stampBookCollectedCount(session), 22);
    await session.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.completeFor(nagoyaHigashiyamaBookLine), isTrue);
  });

  test('22 bundled stamps include all three revised assets', () async {
    final assets = nagoyaHigashiyamaBookArt.map((art) => art.asset).toSet();
    expect(assets, hasLength(22));
    expect(
      assets.where((asset) => asset.endsWith('-v2')),
      unorderedEquals([
        'nagoya-higashiyama-issha-v2',
        'nagoya-higashiyama-kamiyashiro-v2',
        'nagoya-higashiyama-hongo-v2',
      ]),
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

  testWidgets('Chubu browse opens list first and the complete yellow diagram', (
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
    final line = 'stamp-book-line-${nagoyaHigashiyamaBookLine.id}';
    expect(find.byKey(ValueKey(line)), findsNothing);
    await tap('stamp-book-company-名古屋市交通局');
    await tap(line);
    await tap('stamp-book-tab-map');
    expect(
      find.byKey(const ValueKey('stamp-book-station-list')),
      findsOneWidget,
    );
    await showStampBookDiagram(tester);
    final map = tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap));
    final diagram = map.kind!;
    expect(diagram, StampBookDiagramKind.nagoyaHigashiyama);
    expect(diagram.color, StampBookRouteColors.nagoyaHigashiyama);
    expect(diagram.closed, isFalse);
    expect(diagram.usesSectionOverview, isTrue);
    expect(diagram.project(const Size(480, 682)).toSet(), hasLength(22));
    expect(diagram.sectionStationIndices(0, overview: true), hasLength(22));
    expect(map.fitWhole, isTrue);
    expect(find.text('역을 골라 구간 보기'), findsOneWidget);

    final mapFinder = find.byType(YamanoteStampMap);
    YamanoteStampMap currentMap() => tester.widget<YamanoteStampMap>(mapFinder);
    await tap('stamp-book-station-picker');
    await tap('stamp-book-station-option-10');
    expect(currentMap().fitWhole, isFalse);
    expect(currentMap().selected, 10);
    expect(diagram.sectionStationIndices(10, overview: false), [
      8,
      9,
      10,
      11,
      12,
    ]);
    expect(find.textContaining(' · 5개 역'), findsOneWidget);
    await tap('stamp-book-section-next');
    expect(currentMap().selected, 13);
    await tap('stamp-book-section-previous');
    expect(currentMap().selected, 10);
    await tap('stamp-book-section-overview');
    expect(currentMap().fitWhole, isTrue);
    expect(find.byKey(const ValueKey('stamp-book-section-next')), findsNothing);
    await tap('stamp-book-toggle-station-list');
    expect(
      find.byKey(const ValueKey('stamp-book-station-list')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(320, 740), const Size(812, 375)]) {
    testWidgets('Higashiyama termini with large type at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = StationStampSession();
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookLinePage(session: session, line: nagoyaHigashiyamaBookLine),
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
      final diagram = StampBookDiagramKind.nagoyaHigashiyama;
      expect(diagram.sectionStationIndices(0, overview: false), [
        0,
        1,
        2,
        3,
        4,
      ]);
      expect(diagram.sectionStationIndices(21, overview: false), [
        17,
        18,
        19,
        20,
        21,
      ]);
      await tap('stamp-book-station-picker');
      await tap('stamp-book-station-option-0');
      final previous = find.byKey(
        const ValueKey('stamp-book-section-previous'),
      );
      expect(tester.widget<TextButton>(previous).onPressed, isNull);
      await tap('stamp-book-section-overview');
      final painter = tester.widget<YamanoteStampMap>(
        find.byType(YamanoteStampMap),
      );
      expect(painter.fitWhole, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
