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
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_style.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';

import 'stamp_persistence_test.dart' show MemoryStampStore;
import 'stamp_test_support.dart' show app, preview, showStampBookDiagram;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!preview) return;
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

  test(
    'ten unique stops, shared JR awards, exact company codes and restore',
    () async {
      final line = naritaExpressBookLine;
      final ids = line.stations.map((s) => s.id).toSet();
      expect(stampBookLines, contains(line));
      expect(ids, hasLength(10));
      expect(stampBookStationIds, containsAll(ids));
      expect(ids.intersection(yamanoteStampStations.map((s) => s.id).toSet()), {
        'jr-east:tokyo',
        'jr-east:shinagawa',
        'jr-east:shibuya',
        'jr-east:shinjuku',
      });
      expect(
        naritaExpressBookSegments.map(
          (segment) => segment.map((i) => line.stations[i].japanese).toList(),
        ),
        [
          ['成田空港', '空港第2ビル', '東京', '品川'],
          ['品川', '渋谷', '新宿'],
          ['品川', '武蔵小杉', '横浜', '戸塚', '大船'],
        ],
      );
      final db = AssetStationDatabase.fromCsv(
        File(AssetStationDatabase.assetPath).readAsStringSync(),
        overrideCsv: File(
          AssetStationDatabase.overrideAssetPath,
        ).readAsStringSync(),
      );
      Set<String> award(int lineCode, int stationCode) {
        final station = db.resolve(
          StationCode(
            regionCode: 0,
            lineCode: lineCode,
            stationCode: stationCode,
          ),
        );
        return StationStampSession.candidates([
          ResolvedStationPair(boarding: station, alighting: station),
        ]).intersection(ids);
      }

      final store = MemoryStampStore();
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      for (final (index, lineCode, stationCode) in [
        (0, 58, 22),
        (1, 58, 20),
        (2, 1, 1),
        (3, 1, 7),
        (6, 42, 12),
        (6, 24, 8),
        (7, 1, 18),
        (8, 1, 22),
        (9, 1, 24),
      ]) {
        final actual = award(lineCode, stationCode);
        expect(actual, {
          line.stations[index].id,
        }, reason: '$lineCode/$stationCode');
        session.collect(actual);
      }
      for (final (lineCode, stationCode) in [
        (174, 7),
        (174, 9),
        (179, 4),
        (179, 5),
        (206, 20),
        (206, 5),
        (151, 26),
        (251, 1),
      ]) {
        expect(award(lineCode, stationCode), isEmpty);
      }
      expect(session.countFor(line), 8);
      expect(session.collect(['jr-east:shibuya', 'jr-east:shinjuku']), 2);
      expect(session.completeFor(line), isTrue);
      expect(stampBookCollectedCount(session), 10);
      await session.pendingSave;
      final restored = StationStampSession(store: store);
      addTearDown(restored.dispose);
      await restored.restore();
      expect(restored.completeFor(line), isTrue);
    },
  );

  test('six new bundled WebP stamps decode', () async {
    final art = naritaExpressBookArt;
    expect(art.map((a) => a.asset).toSet(), hasLength(6));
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

  testWidgets('compact English dark station groups and true branched path', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = StationStampSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(
      app(
        StampBookLinePage(session: session, line: naritaExpressBookLine),
        language: 'en',
        mode: StationNameDisplayMode.english,
        dark: true,
        scale: 2,
      ),
    );
    final tab = find.byKey(const ValueKey('stamp-book-tab-list'));
    await tester.ensureVisible(tab);
    await tester.pumpAndSettle();
    await tester.tap(tab);
    await tester.pumpAndSettle();
    expect(find.text('Shared stops'), findsOneWidget);
    expect(find.text('Toward Shinjuku'), findsOneWidget);
    expect(find.text('Toward Ofuna'), findsOneWidget);
    expect(find.text('Shinagawa'), findsOneWidget);
    await showStampBookDiagram(tester);
    final painterFinder = find.descendant(
      of: find.byType(YamanoteStampMap),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is YamanoteStampMapPainter,
      ),
    );
    final canvas = TestRecordingCanvas();
    tester
        .widget<CustomPaint>(painterFinder)
        .painter!
        .paint(canvas, tester.getSize(painterFinder));
    final draws = canvas.invocations.map((c) => c.invocation).toList();
    final pathDraw = draws.singleWhere((c) => c.memberName == #drawPath);
    expect(
      (pathDraw.positionalArguments.first as Path).computeMetrics(),
      hasLength(3),
    );
    expect(
      (pathDraw.positionalArguments[1] as Paint).color.toARGB32(),
      StampBookRouteColors.naritaExpress.toARGB32(),
    );
    expect(draws.where((c) => c.memberName == #drawLine), isEmpty);
    expect(tester.takeException(), isNull);
    if (preview) {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('stamp-preview')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        await File(
          '.dart_tool/narita-express-map-en-320-dark-200.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      });
    }
  });
}
