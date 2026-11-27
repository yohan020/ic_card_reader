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
  const line = jrKansaiAirportBookLine;
  const ledgerDir = 'docs/design/stamp-book-jr-kansai-airport-2026-11-25';
  final ids = line.stations.map((s) => s.id).toSet();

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

  test('21 stops, 24 exact JR codes, and 10 shared stamp identities', () async {
    final ledger =
        jsonDecode(File('$ledgerDir/stations.json').readAsStringSync()) as Map;
    final rows = (ledger['stations'] as List).cast<Map>();
    final loopIds = osakaLoopBookLine.stations.map((s) => s.id).toSet();
    final nankaiIds = nankaiAirportBookLine.stations.map((s) => s.id).toSet();
    expect(stampBookLines, contains(line));
    expect(stampBookStationIds, containsAll(ids));
    expect(ids, hasLength(21));
    expect(ids.intersection(loopIds), hasLength(10));
    expect(ids.intersection(nankaiIds), isEmpty);
    expect(line.stations.map((s) => s.id), rows.map((r) => r['id']));
    expect(
      line.stations.map((s) => s.japanese),
      rows.map((r) => r['japanese']),
    );
    expect(
      jrKansaiAirportBookCoordinates.map((p) => [p.$1, p.$2]),
      rows.map((r) => [r['coordinate']['lat'], r['coordinate']['lon']]),
    );
    final routes = (ledger['routes'] as Map);
    final [shared, rapid, haruka] = jrKansaiAirportBookSegments;
    Iterable<String> stationIds(Iterable<int> offsets) =>
        offsets.map((i) => line.stations[i].id);
    expect(stationIds([...shared, ...rapid.skip(1)]), routes['rapid']);
    expect(
      stationIds([
        for (final i in shared)
          if ((rows[i]['services'] as List).any(
            (s) => s == 'haruka' || s == 'haruka-some',
          ))
            i,
        ...haruka.skip(1),
      ]),
      routes['haruka'],
    );
    expect(
      jrKansaiAirportHarukaLimitedIndices.map((i) => line.stations[i].japanese),
      ['日根野', '和泉府中'],
    );

    final database = AssetStationDatabase.fromCsv(
      File(AssetStationDatabase.assetPath).readAsStringSync(),
      overrideCsv: File(
        AssetStationDatabase.overrideAssetPath,
      ).readAsStringSync(),
    );
    Set<String> award(String key) {
      final c = key.split('/').map(int.parse).toList();
      final station = database.resolve(
        StationCode(regionCode: c[0], lineCode: c[1], stationCode: c[2]),
      );
      return StationStampSession.candidates([
        ResolvedStationPair(boarding: station, alighting: station),
      ]);
    }

    final store = MemoryStampStore();
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    expect(
      rows.expand((row) => row['cardCodes'] as List).toSet(),
      hasLength(24),
    );
    for (final row in rows) {
      for (final code in (row['cardCodes'] as List).cast<String>()) {
        final found = award(code);
        expect(found, {row['id']}, reason: code);
        session.collect(found);
      }
    }
    for (final code in [
      '2/183/3',
      '2/183/5',
      '2/178/25',
      '2/129/23',
      '2/138/165',
      '2/233/1',
      '0/70/41',
      '0/70/45',
      '0/0/250',
      '0/91/3',
      '0/99/36',
      '0/128/36',
      '0/128/40',
      '0/128/45',
      '0/128/88',
    ]) {
      expect(award(code).intersection(ids), isEmpty, reason: code);
    }
    expect(session.completeFor(line), isTrue);
    expect(session.countFor(osakaLoopBookLine), 10);
    expect(session.countFor(nankaiAirportBookLine), 0);
    expect(stampBookCollectedCount(session), 21);
    await session.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.completeFor(line), isTrue);
    expect(restored.countFor(osakaLoopBookLine), 10);
  });

  test('11 new WebPs and 10 approved shared art entries are bundled', () async {
    final checks =
        (jsonDecode(File('$ledgerDir/asset-check.json').readAsStringSync())
                as List)
            .cast<Map>();
    final newArt = jrKansaiAirportBookArt.map((a) => a.id).toSet();
    expect(newArt, hasLength(11));
    for (final row in checks) {
      final id = row['id'] as String;
      final art = stampBookArtByStation[id]!;
      expect(newArt.contains(id), row['reused'] == false);
      expect((row['asset'] as String).split('/').last, '${art.asset}.webp');
      final bytes = await rootBundle.load(
        'assets/images/stamp_book_simple/${art.asset}.webp',
      );
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(
        (frame.image.width, frame.image.height),
        (row['width'], row['height']),
      );
      frame.image.dispose();
      codec.dispose();
    }
  });

  for (final (size, dark) in [
    (const Size(375, 812), false),
    (const Size(812, 375), true),
  ]) {
    testWidgets('lists first, then three open route traces at $size', (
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
      expect(
        find.byKey(const ValueKey('stamp-book-station-list')),
        findsOneWidget,
      );
      expect(find.byType(YamanoteStampMap), findsNothing);
      expect(
        find.text(dark ? 'Some Haruka trains stop here' : '하루카 일부 편 정차'),
        findsNWidgets(2),
      );
      await showStampBookDiagram(tester);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('jr-kansai-service-legend')),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                w.textSpan?.toPlainText(includePlaceholders: false) ==
                    (dark ? 'Shared corridor' : '공통 구간'),
          ),
        ),
        findsOneWidget,
      );
      final finder = find.descendant(
        of: find.byType(YamanoteStampMap),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is YamanoteStampMapPainter,
        ),
      );
      final canvas = _StationLabelCanvas();
      final painter =
          tester.widget<CustomPaint>(finder).painter!
              as YamanoteStampMapPainter;
      expect(painter.labelDetail, 1);
      final canvasSize = tester.getSize(finder);
      painter.paint(canvas, canvasSize);
      final kind = StampBookDiagramKind.forLine(line);
      expect(kind.usesSectionOverview, isFalse);
      final points = kind.project(canvasSize);
      expect(points.toSet(), hasLength(21));
      expect(canvas.labels.length, inInclusiveRange(12, 21));
      for (final (index, rect) in canvas.labels.indexed) {
        expect(canvas.labels.skip(index + 1).any(rect.overlaps), isFalse);
      }
      final paths = canvas.invocations
          .map((c) => c.invocation)
          .where((c) => c.memberName == #drawPath)
          .toList();
      expect(paths, hasLength(3));
      expect(
        paths.map((c) => (c.positionalArguments[1] as Paint).color).toSet(),
        hasLength(3),
      );
      for (final path in paths) {
        expect(
          (path.positionalArguments.first as Path)
              .computeMetrics()
              .single
              .isClosed,
          isFalse,
        );
      }
      expect(
        canvas.invocations.where((c) => c.invocation.memberName == #drawLine),
        isEmpty,
      );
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
          await File('.dart_tool/jr-kansai-airport-diagram.png').writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
        });
      }
      final controller = tester
          .widget<YamanoteStampMap>(find.byType(YamanoteStampMap))
          .controller;
      controller.value = controller.value.clone()
        ..scaleByDouble(3.6, 3.6, 1, 1);
      await tester.pump();
      final zoomed = _StationLabelCanvas();
      final zoomedPainter =
          tester.widget<CustomPaint>(finder).painter!
              as YamanoteStampMapPainter;
      expect(zoomedPainter.labelDetail, 2.7);
      zoomedPainter.paint(zoomed, canvasSize);
      expect(zoomed.labels.length, greaterThanOrEqualTo(canvas.labels.length));
      if (preview && !dark) {
        expect(zoomed.labels.length, greaterThan(canvas.labels.length));
      }
    });
  }
}

class _StationLabelCanvas extends TestRecordingCanvas {
  final labels = <Rect>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    labels.add(offset & Size(paragraph.longestLine, paragraph.height));
  }
}
