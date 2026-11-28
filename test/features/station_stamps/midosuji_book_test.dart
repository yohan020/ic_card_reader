import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_resolution.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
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
    '20 official stations resolve and previously saved metro IDs survive',
    () async {
      final database = AssetStationDatabase.fromCsv(
        File(AssetStationDatabase.assetPath).readAsStringSync(),
        overrideCsv: File(
          AssetStationDatabase.overrideAssetPath,
        ).readAsStringSync(),
      );
      final report =
          jsonDecode(
                File(
                  'docs/design/stamp-book-midosuji-2026-11-18/stations.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final rows = (report['rows'] as List).cast<Map<String, dynamic>>();
      expect(stampBookLines, contains(midosujiBookLine));
      expect(midosujiBookStations.map((s) => s.id), rows.map((r) => r['id']));
      expect(
        midosujiBookStations.map((s) => s.japanese),
        containsAll(['なんば', 'あびこ', 'なかもず']),
      );
      for (final row in rows) {
        final c = (row['cardCode'] as List).cast<int>();
        final station = database.resolve(
          StationCode(regionCode: c[0], lineCode: c[1], stationCode: c[2]),
        );
        expect(station.station?.stationName, row['recordedName']);
        expect(
          StationStampSession.candidates([
            ResolvedStationPair(boarding: station, alighting: station),
          ]),
          {row['id']},
        );
      }
      final kita = database.resolve(
        const StationCode(regionCode: 2, lineCode: 222, stationCode: 1),
      );
      final transfer = database.resolve(
        const StationCode(regionCode: 0, lineCode: 128, stationCode: 21),
      );
      expect(
        StationStampSession.candidates([
          ResolvedStationPair(boarding: kita, alighting: transfer),
        ]),
        isEmpty,
      );
      final store = MemoryStampStore()
        ..ids = [midosujiBookStations.first.id, 'jr-east:tokyo'];
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      expect(session.countFor(midosujiBookLine), 1);
      expect(session.countFor(yamanoteStampLine), 1);
      expect(
        stampBookRegionByStationId[midosujiBookStations.first.id],
        'kansai',
      );
    },
  );

  test(
    'all motifs decode at 512 by 344, and red diagram remains open',
    () async {
      expect(midosujiBookArt.map((a) => a.asset).toSet(), hasLength(20));
      final tennoji = midosujiBookStations.singleWhere(
        (s) => s.japanese == '天王寺',
      );
      expect(stampBookArtByStation[tennoji.id]?.asset, 'osaka-loop-tennoji');
      for (final art in midosujiBookArt) {
        final asset = await rootBundle.load(
          'assets/images/stamp_book_simple/${art.asset}.webp',
        );
        final codec = await ui.instantiateImageCodec(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 512);
        expect(frame.image.height, 344);
        frame.image.dispose();
        codec.dispose();
      }
      final route = StampBookDiagramKind.forLine(midosujiBookLine);
      final points = route.project(const Size(400, 568));
      expect(route.closed, isFalse);
      expect(route.color, StampBookRouteColors.midosuji);
      expect(points.toSet(), hasLength(20));
      expect(points.first.dy, lessThan(points.last.dy));
    },
  );

  for (final english in [false, true]) {
    testWidgets(
      'Kansai filters to the Metro and opens its own diagram en=$english',
      (tester) async {
        tester.view.physicalSize = Size(english ? 320 : 375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final session = StationStampSession()
          ..collect([midosujiBookStations.first.id]);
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
        Future<void> tap(Key key) async {
          final control = find.byKey(key);
          await tester.ensureVisible(control);
          await tester.tap(control);
          await tester.pumpAndSettle();
        }

        await tap(const ValueKey('stamp-book-region-kansai'));
        expect(
          find.byKey(const ValueKey('stamp-book-company-toggle')),
          findsNothing,
        );
        await tap(const ValueKey('stamp-book-company-大阪市高速電気軌道'));
        if (preview) await _capture(tester, 'browse-$english');
        await tap(ValueKey('stamp-book-line-${midosujiBookLine.id}'));
        expect(find.text(english ? 'Osaka Metro' : '오사카 메트로'), findsOneWidget);
        expect(find.text('1 / 20'), findsOneWidget);
        if (preview) await _capture(tester, 'seals-$english');
        await tap(const ValueKey('stamp-book-tab-map'));
        await showStampBookDiagram(tester);
        final map = tester.widget<YamanoteStampMap>(
          find.byType(YamanoteStampMap),
        );
        expect(map.kind, StampBookDiagramKind.midosuji);
        expect(
          map.mode,
          english
              ? StationNameDisplayMode.english
              : StationNameDisplayMode.korean,
        );
        if (preview) await _capture(tester, 'diagram-$english');
        await tap(const ValueKey('stamp-book-toggle-station-list'));
        expect(
          find.byKey(
            ValueKey('stamp-book-list-${midosujiBookStations.last.id}'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final context = tester.element(find.byType(Scaffold).last);
  final images = tester.widgetList<Image>(find.byType(Image)).toList();
  await tester.runAsync(
    () =>
        Future.wait(images.map((image) => precacheImage(image.image, context))),
  );
  await tester.pumpAndSettle();
  final canvas = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('stamp-preview')),
  );
  await tester.runAsync(() async {
    final image = await canvas.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await File(
      'docs/design/stamp-book-midosuji-2026-11-18/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
