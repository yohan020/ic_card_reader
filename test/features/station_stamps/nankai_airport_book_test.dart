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
  const line = nankaiAirportBookLine;
  final ids = line.stations.map((s) => s.id).toSet();
  const ledgerDir = 'docs/design/stamp-book-nankai-airport-2026-11-25';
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

  test(
    '12 Airport Express stations collect only by audited Nankai codes',
    () async {
      final ledger =
          jsonDecode(File('$ledgerDir/stations.json').readAsStringSync())
              as Map;
      final allRows = (ledger['stations'] as List).cast<Map>();
      final rows = allRows
          .where((row) => row['scope'] == 'airport-service')
          .toList();
      expect(line.stations.map((s) => s.id), rows.map((r) => r['id']));
      expect(
        line.stations.map((s) => s.japanese),
        rows.map((r) => r['japanese']),
      );
      expect(
        nankaiAirportBookCoordinates.map((p) => [p.$1, p.$2]),
        rows.map((r) => [r['lat'], r['lon']]),
      );
      expect(ids, hasLength(12));
      expect(stampBookLines, contains(line));
      expect(stampBookStationIds, containsAll(ids));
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
      for (final row in rows) {
        final code = (row['cardCodes'] as List).single as String;
        final awarded = award(code);
        expect(awarded, {row['id']}, reason: code);
        session.collect(awarded);
      }
      for (final code in [
        '0/91/11',
        '0/112/34',
        '0/112/36',
        '2/129/36',
        '0/128/36',
        '0/128/40',
        '0/128/45',
        '0/128/88',
        ...allRows
            .where((r) => r['scope'] != 'airport-service')
            .expand((r) => (r['cardCodes'] as List).cast<String>()),
      ]) {
        expect(award(code), isEmpty, reason: code);
      }
      expect(session.completeFor(line), isTrue);
      expect(stampBookCollectedCount(session), 12);
      await session.pendingSave;
      final restored = StationStampSession(store: store);
      addTearDown(restored.dispose);
      await restored.restore();
      expect(restored.completeFor(line), isTrue);
    },
  );

  test(
    'all assets decode and the airport uses the control tower revision',
    () async {
      expect(nankaiAirportBookArt.map((art) => art.id).toSet(), ids);
      expect(
        stampBookArtByStation[line.stations.last.id]?.asset,
        'nankai-airport-kansai-airport-v3',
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
        frame.image.dispose();
        codec.dispose();
      }
    },
  );

  for (final (size, dark) in [
    (const Size(375, 812), false),
    (const Size(812, 375), true),
  ]) {
    testWidgets('station list first and single open diagram at $size', (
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
      if (preview && !dark) {
        await tester.runAsync(() async {
          final context = tester.element(find.byType(Scaffold));
          await Future.wait(
            tester
                .widgetList<Image>(find.byType(Image))
                .map((image) => precacheImage(image.image, context)),
          );
        });
        await tester.pumpAndSettle();
        await _capture(tester, 'stamps');
      }
      final mapTab = find.byKey(const ValueKey('stamp-book-tab-map'));
      await tester.ensureVisible(mapTab);
      await tester.tap(mapTab);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('stamp-book-station-list')),
        findsOneWidget,
      );
      expect(find.byType(YamanoteStampMap), findsNothing);
      await showStampBookDiagram(tester);
      final finder = find.descendant(
        of: find.byType(YamanoteStampMap),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is YamanoteStampMapPainter,
        ),
      );
      final canvas = _NankaiRecordingCanvas();
      final draw = tester.widget<CustomPaint>(finder).painter!;
      final canvasSize = tester.getSize(finder);
      draw.paint(canvas, canvasSize);
      final kind = StampBookDiagramKind.forLine(line);
      expect(kind.usesSectionOverview, isFalse);
      final points = kind.project(canvasSize);
      expect(points.toSet(), hasLength(12));
      expect(canvas.labels, hasLength(12));
      expect(canvas.labels.last.bottom, lessThan(points.last.dy));
      for (var i = 1; i < points.length; i++) {
        for (var step = 0; step <= 40; step++) {
          final onRoute = Offset.lerp(points[i - 1], points[i], step / 40)!;
          expect(
            canvas.labels.any((label) => label.contains(onRoute)),
            isFalse,
          );
        }
      }
      final calls = canvas.invocations.map((call) => call.invocation);
      final path =
          calls
                  .singleWhere((call) => call.memberName == #drawPath)
                  .positionalArguments
                  .first
              as Path;
      expect(path.computeMetrics().single.isClosed, isFalse);
      expect(calls.where((call) => call.memberName == #drawLine), isEmpty);
      expect(tester.takeException(), isNull);
      if (preview && !dark) {
        await tester.ensureVisible(find.byType(YamanoteStampMap));
        await tester.pumpAndSettle();
        await _capture(tester, 'diagram');
      }
    });
  }
}

class _NankaiRecordingCanvas extends TestRecordingCanvas {
  final labels = <Rect>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    labels.add(offset & Size(paragraph.longestLine, paragraph.height));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('stamp-preview')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    image.dispose();
    await File('.dart_tool/nankai-airport-$name.png').writeAsBytes(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
  });
}
