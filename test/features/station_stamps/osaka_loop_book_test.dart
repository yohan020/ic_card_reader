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
    'collects each verified JR code and keeps Metro Tennoji separate',
    () async {
      final report =
          jsonDecode(
                File(
                  'docs/design/stamp-book-osaka-loop-2026-11-19/stations.json',
                ).readAsStringSync(),
              )
              as Map;
      final rows = (report['rows'] as List).cast<Map>();
      final database = AssetStationDatabase.fromCsv(
        File(AssetStationDatabase.assetPath).readAsStringSync(),
        overrideCsv: File(
          AssetStationDatabase.overrideAssetPath,
        ).readAsStringSync(),
      );
      Set<String> collectCode(String key) {
        final code = key.split('/').map(int.parse).toList();
        final resolved = database.resolve(
          StationCode(
            regionCode: code[0],
            lineCode: code[1],
            stationCode: code[2],
          ),
        );
        return StationStampSession.candidates([
          ResolvedStationPair(boarding: resolved, alighting: resolved),
        ]);
      }

      expect(stampBookLines, contains(osakaLoopBookLine));
      expect(osakaLoopBookStations.map((s) => s.id), rows.map((r) => r['id']));
      expect(osakaLoopBookStations.first.japanese, '大阪');
      expect(osakaLoopBookStations.last.japanese, '天満');
      for (final row in rows) {
        for (final key in (row['cardCodes'] as List).cast<String>()) {
          expect(collectCode(key), {row['id']}, reason: key);
        }
      }

      final jr = collectCode('0/12/12').single;
      final metro = collectCode('2/129/42').single;
      expect(collectCode('2/130/42'), {metro});
      expect(jr, isNot(metro));
      expect(
        stampBookArtByStation[jr]?.asset,
        stampBookArtByStation[metro]?.asset,
      );
      final store = MemoryStampStore()..ids = [metro, 'jr-east:tokyo'];
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      expect(session.countFor(midosujiBookLine), 1);
      expect(session.countFor(osakaLoopBookLine), 0);
      session.collect([jr]);
      expect(session.countFor(osakaLoopBookLine), 1);
      expect(session.countFor(midosujiBookLine), 1);
      expect(session.countFor(yamanoteStampLine), 1);
    },
  );

  test('all JR WebPs decode and the diagram closes the orange loop', () async {
    expect(osakaLoopBookArt.map((a) => a.asset).toSet(), hasLength(19));
    expect(
      osakaLoopBookArt.map((a) => a.asset),
      contains('osaka-loop-nishikujo-v2'),
    );
    for (final art in osakaLoopBookArt) {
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
    final profile = StampBookDiagramKind.forLine(osakaLoopBookLine);
    expect(profile.closed, isTrue);
    expect(profile.color, StampBookRouteColors.osakaLoop);
    expect(profile.project(const Size(360, 520)).toSet(), hasLength(19));
  });

  for (final size in [
    const Size(375, 812),
    const Size(320, 740),
    const Size(812, 375),
  ]) {
    testWidgets('Kansai JR West shows the loop and station list at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final english = size.width != 375;
      final session = StationStampSession();
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookBrowsePage(session: session),
          language: english ? 'en' : 'ko',
          dark: english,
          scale: english ? 2 : 1,
          mode: english
              ? StationNameDisplayMode.english
              : StationNameDisplayMode.korean,
        ),
      );
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('stamp-book-region-kansai');
      final line = 'stamp-book-line-${osakaLoopBookLine.id}';
      expect(find.byKey(ValueKey(line)), findsNothing);
      await tap('stamp-book-company-西日本旅客鉄道');
      await tap(line);
      expect(find.text('0 / 19'), findsOneWidget);
      if (preview && !english) {
        final context = tester.element(find.byType(Scaffold).last);
        final images = tester.widgetList<Image>(find.byType(Image)).toList();
        await tester.runAsync(
          () => Future.wait(
            images.map((image) => precacheImage(image.image, context)),
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, 'seals-ko');
      }
      await tap('stamp-book-tab-map');
      await showStampBookDiagram(tester);
      expect(
        tester.widget<YamanoteStampMap>(find.byType(YamanoteStampMap)).kind,
        StampBookDiagramKind.osakaLoop,
      );
      if (preview && size.width < size.height) {
        await _capture(tester, 'diagram-${english ? 'en' : 'ko'}');
      }
      await tap('stamp-book-toggle-station-list');
      expect(
        find.byKey(
          ValueKey('stamp-book-list-${osakaLoopBookStations.first.id}'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final canvas = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('stamp-preview')),
  );
  await tester.runAsync(() async {
    final image = await canvas.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await File(
      'docs/design/stamp-book-osaka-loop-2026-11-19/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
