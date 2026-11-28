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
  const line = keiseiAirportBookLine;
  final ids = line.stations.map((s) => s.id).toSet();
  setUpAll(() async {
    if (!preview) return;
    for (final font in {
      'Preview': 'C:/Windows/Fonts/malgun.ttf',
      'PreviewLatin': 'C:/Windows/Fonts/arial.ttf',
      'PreviewJapanese': 'C:/Windows/Fonts/YuGothM.ttc',
      if (Platform.environment['FLUTTER_ROOT'] case final String flutterRoot)
        'MaterialIcons':
            '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      await (FontLoader(font.key)..addFont(
            Future.value(
              ByteData.sublistView(await File(font.value).readAsBytes()),
            ),
          ))
          .load();
    }
  });
  test(
    '12 unique stations and the audited route-only codes survive restore',
    () async {
      final ledger =
          jsonDecode(
                File(
                  'docs/design/stamp-book-keisei-airport-2026-11-24/stations.json',
                ).readAsStringSync(),
              )
              as Map;
      final rows = (ledger['stations'] as List).cast<Map>();
      expect(ids, hasLength(12));
      expect(stampBookLines, contains(line));
      expect(stampBookStationIds, containsAll(ids));
      expect(line.stations.map((s) => s.id), rows.map((s) => s['archiveId']));
      expect(
        keiseiAirportBookCoordinates.map((p) => [p.$1, p.$2]),
        rows.map((s) => s['coordinate']),
      );
      expect(
        ids.intersection(naritaExpressBookStations.map((s) => s.id).toSet()),
        isEmpty,
      );
      final codes = AssetStationDatabase.fromCsv(
        File(AssetStationDatabase.assetPath).readAsStringSync(),
        overrideCsv: File(
          AssetStationDatabase.overrideAssetPath,
        ).readAsStringSync(),
      );
      Set<String> award(String key) {
        final c = key.split('/').map(int.parse).toList();
        final result = codes.resolve(
          StationCode(regionCode: c[0], lineCode: c[1], stationCode: c[2]),
        );
        return StationStampSession.candidates([
          ResolvedStationPair(boarding: result, alighting: result),
        ]).intersection(ids);
      }

      final store = MemoryStampStore();
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      for (final row in rows) {
        for (final code in (row['candidateCardCodes'] as List).cast<String>()) {
          final got = award(code);
          expect(got, {row['archiveId']}, reason: code);
          session.collect(got);
        }
      }
      expect(
        rows.expand((row) => row['candidateCardCodes'] as List),
        hasLength(13),
      );
      for (final code in [
        '0/239/1',
        '0/230/53',
        '0/168/3',
        '0/2/8',
        '0/41/40',
        '0/165/41',
        '0/182/12',
        '0/185/33',
        '0/185/1',
        '0/58/20',
        '0/58/22',
        '0/179/4',
        '0/179/5',
        '0/177/1',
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

  test('all 12 distinct prepared artworks are bundled', () async {
    final art = keiseiAirportBookArt;
    expect(art.map((a) => a.id).toSet(), ids);
    expect(art.map((a) => a.asset).toSet(), hasLength(12));
    for (final item in art) {
      final bytes = await rootBundle.load(
        'assets/images/stamp_book_simple/${item.asset}.webp',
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

  for (final (size, dark) in [
    (const Size(375, 812), false),
    (const Size(812, 375), true),
  ]) {
    testWidgets('Keisei groups, conditional stops, two real approaches $size', (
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
      final longName = find.byKey(
        ValueKey('stamp-japanese-${line.stations[7].id}'),
      );
      expect(tester.widget<Text>(longName).data, '千葉ニュータウン\n中央');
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
      expect(find.text(dark ? 'Oshiage branch' : '오시아게 방면'), findsOneWidget);
      expect(
        find.text(dark ? 'Shared route to the airport' : '공항 방면 공통 경로'),
        findsOneWidget,
      );
      expect(
        find.text(dark ? 'Some Skyliner trains stop here' : '스카이라이너 일부 편 정차'),
        findsNWidgets(2),
      );
      await showStampBookDiagram(tester);
      final painter = find.descendant(
        of: find.byType(YamanoteStampMap),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is YamanoteStampMapPainter,
        ),
      );
      final canvas = _KeiseiRecordingCanvas();
      tester
          .widget<CustomPaint>(painter)
          .painter!
          .paint(canvas, tester.getSize(painter));
      final invocations = canvas.invocations.map((c) => c.invocation);
      final route = invocations.singleWhere((c) => c.memberName == #drawPath);
      expect(
        (route.positionalArguments.first as Path).computeMetrics(),
        hasLength(3),
      );
      expect(keiseiAirportBookSegments, [
        [0, 1, 3],
        [2, 3],
        [3, 4, 5, 6, 7, 8, 9, 10, 11],
      ]);
      final points = StampBookDiagramKind.keiseiAirport.project(
        tester.getSize(painter),
      );
      final leaders = invocations.where((c) => c.memberName == #drawLine);
      expect(
        leaders.map((call) => (call.positionalArguments.first as Offset).dx),
        unorderedEquals(points.skip(2).map((point) => point.dx)),
      );
      final corridors = <Rect>[];
      for (final call in leaders) {
        final start = call.positionalArguments.first as Offset;
        final end = call.positionalArguments[1] as Offset;
        expect(start.dx, end.dx);
        final corridor = Rect.fromPoints(start, end).inflate(.9);
        expect(canvas.labels.any(corridor.overlaps), isFalse);
        expect(corridors.any(corridor.overlaps), isFalse);
        corridors.add(corridor);
      }
      expect(canvas.labels, hasLength(12));
      expect(tester.takeException(), isNull);
      if (preview && !dark) await _capture(tester, 'diagram');
    });
  }
}

class _KeiseiRecordingCanvas extends TestRecordingCanvas {
  final labels = <Rect>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    labels.add(offset & Size(paragraph.longestLine, paragraph.height));
  }
}

Future<void> _capture(WidgetTester tester, String view) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('stamp-preview')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await File(
      '.dart_tool/keisei-airport-$view.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
