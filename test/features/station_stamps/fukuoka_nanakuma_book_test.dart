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
import 'stamp_test_support.dart' show app, preview, showStampBookDiagram;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!preview) return;
    for (final font in const {
      'Preview': 'C:/Windows/Fonts/malgun.ttf',
      'PreviewJapanese': 'C:/Windows/Fonts/YuGothM.ttc',
      'PreviewLatin': 'C:/Windows/Fonts/arial.ttf',
    }.entries) {
      await (FontLoader(font.key)..addFont(
            Future.value(
              ByteData.sublistView(await File(font.value).readAsBytes()),
            ),
          ))
          .load();
    }
  });

  test('verified codes award Nanakuma stamps and Hakata counts once', () async {
    final manifest =
        jsonDecode(
              File(
                'docs/design/stamp-book-fukuoka-nanakuma-2026-11-20/stations.json',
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

    final rows = (manifest['rows'] as List).cast<Map>();
    expect(stampBookLines, contains(fukuokaNanakumaBookLine));
    expect(
      fukuokaNanakumaBookStations.map((s) => s.id),
      rows.map((r) => r['id']),
    );
    expect(fukuokaNanakumaBookStations.first.japanese, '橋本');
    expect(fukuokaNanakumaBookStations.last.japanese, '博多');
    final hakata = fukuokaNanakumaBookStations.last.id;
    expect(collectCode('3/231/21'), {hakata});
    expect(
      hakata,
      fukuokaAirportBookStations.singleWhere((s) => s.japanese == '博多').id,
    );
    expect(stampBookArtByStation[hakata]?.asset, 'fukuoka-airport-hakata');
    expect(
      collectCode('3/231/15').single,
      isNot(collectCode('3/233/31').single),
    );
    for (final code in (manifest['excludedCodes'] as List).cast<String>()) {
      expect(collectCode(code), isEmpty, reason: code);
    }
    final store = MemoryStampStore()..ids = [hakata];
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    expect(session.countFor(fukuokaAirportBookLine), 1);
    expect(session.countFor(fukuokaNanakumaBookLine), 1);
    expect(stampBookCollectedCount(session), 1);
    for (final row in rows) {
      final key = (row['cardCodes'] as List).single as String;
      final award = collectCode(key);
      expect(award, {row['id']}, reason: key);
      session.collect(award);
    }
    expect(session.completeFor(fukuokaNanakumaBookLine), isTrue);
    expect(session.countFor(fukuokaAirportBookLine), 1);
    expect(stampBookCollectedCount(session), 18);
  });

  test('Nanakuma assets are decodable and the green diagram is open', () async {
    expect(fukuokaNanakumaBookArt.map((a) => a.asset).toSet(), hasLength(17));
    for (final s in fukuokaNanakumaBookStations) {
      final art = stampBookArtByStation[s.id]!;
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
    final diagram = StampBookDiagramKind.forLine(fukuokaNanakumaBookLine);
    expect(diagram.closed, isFalse);
    expect(diagram.color, StampBookRouteColors.fukuokaNanakuma);
    final points = diagram.project(const Size(1640, 1000));
    expect(points.toSet(), hasLength(18));
    expect(points.first.dx, lessThan(points.last.dx));
    expect(points.first.dy, greaterThan(points.last.dy));
  });

  for (final size in [
    const Size(375, 812),
    const Size(320, 740),
    const Size(812, 375),
  ]) {
    testWidgets('Nanakuma map and station list at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final english = size.width != 375;
      final session = StationStampSession()
        ..collect([fukuokaNanakumaBookStations.last.id]);
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookBrowsePage(session: session),
          language: english ? 'en' : 'ko',
          dark: english,
          scale: english ? 2 : 1,
          mode: english
              ? StationNameDisplayMode.japaneseEnglish
              : StationNameDisplayMode.korean,
        ),
      );
      Future<void> tap(String key) async {
        final finder = find.byKey(ValueKey(key));
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap('stamp-book-region-kyushu');
      final line = 'stamp-book-line-${fukuokaNanakumaBookLine.id}';
      expect(find.byKey(ValueKey(line)), findsNothing);
      await tap('stamp-book-company-福岡市交通局');
      expect(
        find.byKey(ValueKey('stamp-book-line-${fukuokaAirportBookLine.id}')),
        findsOneWidget,
      );
      await tap(line);
      expect(find.textContaining('1 / 18', findRichText: true), findsOneWidget);
      await tap('stamp-book-tab-list');
      await showStampBookDiagram(tester);
      final map = find.byType(YamanoteStampMap);
      expect(
        tester.widget<YamanoteStampMap>(map).kind,
        StampBookDiagramKind.fukuokaNanakuma,
      );
      expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
      final picker = find.byKey(const ValueKey('stamp-book-station-picker'));
      final hint = find.text(
        english ? 'Choose a station to view a section' : '역을 골라 구간 보기',
      );
      expect(
        tester.getBottomLeft(hint).dy,
        lessThan(tester.getTopLeft(picker).dy),
      );
      await tap('stamp-book-station-picker');
      await tap('stamp-book-station-option-10');
      final detail = tester.widget<YamanoteStampMap>(map);
      expect(detail.fitWhole, isFalse);
      expect(detail.selected, 10);
      expect(
        detail.kind!.sectionStationIndices(detail.selected, overview: false),
        [8, 9, 10, 11, 12],
      );
      expect(
        find.textContaining(english ? ' · 5 stations' : ' · 5개 역'),
        findsOneWidget,
      );
      await tap('stamp-book-section-next');
      expect(tester.widget<YamanoteStampMap>(map).selected, 13);
      await tap('stamp-book-section-previous');
      expect(tester.widget<YamanoteStampMap>(map).selected, 10);
      await tap('stamp-book-section-overview');
      expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
      await tap('stamp-book-tab-list');
      expect(
        find.byKey(
          ValueKey('stamp-book-list-${fukuokaNanakumaBookStations.first.id}'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
