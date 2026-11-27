import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_resolution.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';

import 'stamp_persistence_test.dart' show MemoryStampStore;
import 'stamp_test_support.dart' show app, preview, showStampBookDiagram;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const line = meitetsuAirportBookLine;
  final ids = line.stations.map((s) => s.id).toSet();
  final mainIds = meitetsuNagoyaMainBookStations.map((s) => s.id).toSet();
  final shared = ids.intersection(mainIds);

  setUpAll(() async {
    if (!preview) return;
    for (final entry in {
      'Preview': 'C:/Windows/Fonts/malgun.ttf',
      'PreviewLatin': 'C:/Windows/Fonts/arial.ttf',
      'PreviewJapanese': 'C:/Windows/Fonts/YuGothM.ttc',
      if (Platform.environment['FLUTTER_ROOT'] case final String flutterRoot)
        'MaterialIcons':
            '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final bytes = ByteData.sublistView(await File(entry.value).readAsBytes());
      await (FontLoader(entry.key)..addFont(Future.value(bytes))).load();
    }
  });

  test('official order, exact codes, shared identity and persistence', () async {
    final ledger =
        jsonDecode(
              File(
                'docs/design/stamp-book-meitetsu-airport-2026-11-24/corridor-stations.json',
              ).readAsStringSync(),
            )
            as Map;
    final rows = (ledger['stations'] as List).cast<Map>();
    expect(line.stations.map((s) => s.id), rows.map((r) => r['id']));
    expect(
      line.stations.map((s) => s.japanese),
      rows.map((r) => r['japanese']),
    );
    expect(
      meitetsuAirportBookCoordinates.map((p) => [p.$1, p.$2]),
      rows.map((r) => [r['coordinate']['lat'], r['coordinate']['lon']]),
    );
    expect(ids, hasLength(28));
    expect(shared, line.stations.take(4).map((s) => s.id).toSet());
    expect(stampBookLines, contains(line));
    expect(stampBookStationIds, containsAll(ids));
    expect(rows.expand((r) => r['cardCodes'] as List), hasLength(31));
    final db = AssetStationDatabase.fromCsv(
      File(AssetStationDatabase.assetPath).readAsStringSync(),
      overrideCsv: File(
        AssetStationDatabase.overrideAssetPath,
      ).readAsStringSync(),
    );
    Set<String> award(String key) {
      final c = key.split('/').map(int.parse).toList();
      final station = db.resolve(
        StationCode(regionCode: c[0], lineCode: c[1], stationCode: c[2]),
      );
      return StationStampSession.candidates([
        ResolvedStationPair(boarding: station, alighting: station),
      ]).intersection(ids);
    }

    final store = MemoryStampStore();
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    for (final row in rows.take(4)) {
      for (final code in (row['cardCodes'] as List).cast<String>()) {
        expect(award(code), {row['id']}, reason: code);
        session.collect(award(code));
      }
    }
    expect(session.countFor(line), 4);
    expect(session.countFor(meitetsuNagoyaMainBookLine), 4);
    expect(stampBookCollectedCount(session), 4);
    for (final row in rows.skip(4)) {
      for (final code in (row['cardCodes'] as List).cast<String>()) {
        final awards = award(code);
        expect(awards, {row['id']}, reason: code);
        session.collect(awards);
      }
    }
    for (final code in [
      '0/1/144',
      '0/128/182',
      '1/129/58',
      '1/173/10',
      '1/174/10',
    ]) {
      expect(award(code), isEmpty, reason: code);
    }
    expect(session.completeFor(line), isTrue);
    expect(stampBookCollectedCount(session), 28);
    await session.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.completeFor(line), isTrue);
    expect(restored.countFor(meitetsuNagoyaMainBookLine), 4);
  });

  test(
    'all 28 stamps are bundled, including the four existing Main Line motifs',
    () async {
      expect(
        meitetsuAirportBookArt.map((art) => art.id).toSet(),
        ids.difference(shared),
      );
      for (final id in ids) {
        final art = stampBookArtByStation[id]!;
        final bytes = await rootBundle.load(
          'assets/images/stamp_book_simple/${art.asset}.webp',
        );
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        expect((frame.image.width, frame.image.height), (512, 344));
        expect(
          art.asset.startsWith('meitetsu-nagoya-main-'),
          shared.contains(id),
        );
        frame.image.dispose();
        codec.dispose();
      }
    },
  );

  for (final (size, dark) in [
    (const Size(375, 812), false),
    (const Size(812, 375), true),
  ]) {
    testWidgets('station list first and one full open diagram at $size', (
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
          StampBookLinePage(session: session, line: line),
          language: dark ? 'en' : 'ko',
          mode: dark
              ? StationNameDisplayMode.english
              : StationNameDisplayMode.korean,
          dark: dark,
          scale: dark ? 2 : 1,
        ),
      );
      final mapTab = find.byKey(const ValueKey('stamp-book-tab-map'));
      await tester.ensureVisible(mapTab);
      await tester.tap(mapTab);
      await tester.pumpAndSettle();
      expect(find.byType(YamanoteStampMap), findsNothing);
      await showStampBookDiagram(tester);
      final paintFinder = find.descendant(
        of: find.byType(YamanoteStampMap),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is YamanoteStampMapPainter,
        ),
      );
      final canvas = TestRecordingCanvas();
      final painter =
          tester.widget<CustomPaint>(paintFinder).painter!
              as YamanoteStampMapPainter;
      final sizeOfCanvas = tester.getSize(paintFinder);
      painter.paint(canvas, sizeOfCanvas);
      final profile = StampBookDiagramKind.forLine(line);
      expect(profile.usesSectionOverview, isFalse);
      expect(profile.project(sizeOfCanvas).toSet(), hasLength(28));
      final calls = canvas.invocations.map((c) => c.invocation);
      final path = calls.singleWhere((c) => c.memberName == #drawPath);
      expect(
        (path.positionalArguments.first as Path)
            .computeMetrics()
            .single
            .isClosed,
        isFalse,
      );
      expect(calls.where((c) => c.memberName == #drawLine), isEmpty);
      expect(tester.takeException(), isNull);
      if (preview && !dark) {
        await tester.ensureVisible(find.byType(YamanoteStampMap));
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('stamp-preview')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          image.dispose();
          await File('.dart_tool/meitetsu-airport-diagram.png').writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
        });
      }
    });
  }
}
