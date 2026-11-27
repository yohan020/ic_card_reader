import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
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

const _ledgerDir = 'docs/design/stamp-book-jr-hokkaido-airport-2026-11-26';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const line = jrHokkaidoAirportBookLine;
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

  test('26 ordered JR stations match 27 exact IC codes and restore', () async {
    final ledger =
        jsonDecode(File('$_ledgerDir/stations.json').readAsStringSync()) as Map;
    final rows = (ledger['stations'] as List).cast<Map>();
    expect(stampBookLines, contains(line));
    expect(stampBookStationIds, containsAll(ids));
    expect(line.regions, ['hokkaido']);
    expect(ids, hasLength(26));
    expect(line.stations.map((s) => s.id), rows.map((r) => r['id']));
    expect(
      line.stations.map((s) => s.japanese),
      rows.map((r) => r['japanese']),
    );
    expect(
      jrHokkaidoAirportBookCoordinates.map((p) => [p.$1, p.$2]),
      rows.map((r) => [r['coordinate']['lat'], r['coordinate']['lon']]),
    );
    expect(
      rows.expand((row) => row['cardCodes'] as List).toSet(),
      hasLength(27),
    );

    final database = AssetStationDatabase.fromCsv(
      File(AssetStationDatabase.assetPath).readAsStringSync(),
      overrideCsv: File(
        AssetStationDatabase.overrideAssetPath,
      ).readAsStringSync(),
    );
    Set<String> collectable(String key) {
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
    for (final row in rows) {
      for (final code in (row['cardCodes'] as List).cast<String>()) {
        final found = collectable(code);
        expect(found, {row['id']}, reason: code);
        session.collect(found);
      }
    }
    for (final code in [
      '0/13/84',
      '0/37/194',
      '0/37/197',
      '0/0/240',
      '0/2/102',
      '3/134/62',
    ]) {
      expect(collectable(code).intersection(ids), isEmpty, reason: code);
    }
    expect(session.completeFor(line), isTrue);
    expect(stampBookCollectedCount(session), 26);
    await session.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.completeFor(line), isTrue);
    expect(stampBookCollectedCount(restored), 26);
  });

  test('26 approved WebP assets are bundled without modification', () async {
    final ledger =
        jsonDecode(File('$_ledgerDir/asset-check.json').readAsStringSync())
            as List;
    final hashes = {
      for (final row in ledger) row['id'] as String: row['sha256'] as String,
    };
    expect(hashes.keys.toSet(), ids);
    expect(jrHokkaidoAirportBookArt.map((a) => a.id).toSet(), ids);
    for (final id in ids) {
      final art = stampBookArtByStation[id]!;
      final bytes = await rootBundle.load(
        'assets/images/stamp_book_simple/${art.asset}.webp',
      );
      final data = bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      expect(sha256.convert(data).toString(), hashes[id]);
      final codec = await ui.instantiateImageCodec(data);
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
    testWidgets('JR Airport list first and diagram at $size', (tester) async {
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
      Future<void> tapKey(String key) async {
        final target = find.byKey(ValueKey(key));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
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
      final map = find.byType(YamanoteStampMap);
      expect(map, findsOneWidget);
      expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
      if (preview && !dark) {
        await tester.ensureVisible(map);
        await tester.pumpAndSettle();
        await _capture(tester, 'overview');
      }
      await tapKey('stamp-book-station-picker');
      await tapKey('stamp-book-station-option-11');
      final section = tester.widget<YamanoteStampMap>(map);
      expect(section.fitWhole, isFalse);
      expect(
        section.kind?.sectionStationIndices(section.selected, overview: false),
        [9, 10, 11, 12, 13],
      );
      if (preview && !dark) {
        await tester.ensureVisible(map);
        await tester.pumpAndSettle();
        await _capture(tester, 'section');
      }
      await tapKey('stamp-book-section-next');
      expect(tester.widget<YamanoteStampMap>(map).selected, greaterThan(11));
      await tapKey('stamp-book-section-previous');
      expect(tester.widget<YamanoteStampMap>(map).selected, 11);
      await tapKey('stamp-book-section-overview');
      expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
      expect(tester.takeException(), isNull);
    });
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
    await File('.dart_tool/jr-hokkaido-airport-$name.png').writeAsBytes(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
  });
}
