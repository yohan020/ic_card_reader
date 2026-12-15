import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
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
import 'stamp_test_support.dart' show app, showStampBookDiagram;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'collects verified Airport Line codes only and restores the stamps',
    () async {
      final report =
          jsonDecode(
                File(
                  'docs/design/stamp-book-fukuoka-airport-2026-11-20/stations.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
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

      expect(stampBookLines, contains(fukuokaAirportBookLine));
      expect(
        fukuokaAirportBookStations.map((s) => s.id),
        rows.map((r) => r['id']),
      );
      expect(fukuokaAirportBookStations.first.japanese, '姪浜');
      expect(fukuokaAirportBookStations.last.japanese, '福岡空港');
      final all = <String>{};
      for (final row in rows) {
        for (final key in (row['cardCodes'] as List).cast<String>()) {
          final result = collectCode(key);
          expect(result, {row['id']}, reason: key);
          all.addAll(result);
        }
      }
      expect(collectCode('3/231/17'), collectCode('3/232/1'));
      for (final key in (report['excludedCodes'] as List).cast<String>()) {
        expect(collectCode(key), isEmpty, reason: key);
      }
      final store = MemoryStampStore()..ids = ['jr-east:tokyo', ...all];
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      expect(session.countFor(yamanoteStampLine), 1);
      expect(session.countFor(fukuokaAirportBookLine), 13);
      expect(session.completeFor(fukuokaAirportBookLine), isTrue);
    },
  );

  test(
    'all 13 bundled drawings decode and the orange route stays open',
    () async {
      expect(fukuokaAirportBookArt.map((a) => a.asset).toSet(), hasLength(13));
      for (final art in fukuokaAirportBookArt) {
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
      final profile = StampBookDiagramKind.forLine(fukuokaAirportBookLine);
      expect(profile.closed, isFalse);
      expect(profile.color, StampBookRouteColors.fukuokaAirport);
      final points = profile.project(const Size(1320, 1000));
      expect(points.toSet(), hasLength(13));
      expect(points.first.dx, lessThan(points.last.dx));
    },
  );

  for (final size in [
    const Size(375, 812),
    const Size(320, 740),
    const Size(812, 375),
  ]) {
    testWidgets(
      'Airport Line overview, five-station navigation, and list at $size',
      (tester) async {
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
                ? StationNameDisplayMode.japaneseEnglish
                : StationNameDisplayMode.korean,
          ),
        );
        Future<void> tap(String key) async {
          final finder = find.byKey(ValueKey(key));
          if (finder.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              finder,
              160,
              scrollable: find.byType(Scrollable).last,
            );
          }
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tap('stamp-book-region-kyushu');
        final line = 'stamp-book-line-${fukuokaAirportBookLine.id}';
        expect(find.byKey(ValueKey(line)), findsNothing);
        await tap('stamp-book-company-福岡市交通局');
        await tap(line);
        expect(
          find.textContaining('0 / 13', findRichText: true),
          findsOneWidget,
        );
        await tap('stamp-book-tab-list');
        await showStampBookDiagram(tester);
        final map = find.byType(YamanoteStampMap);
        expect(
          tester.widget<YamanoteStampMap>(map).kind,
          StampBookDiagramKind.fukuokaAirport,
        );
        expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
        expect(
          find.text(english ? 'Overview · key stations' : '전체 보기 · 주요 역'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('stamp-book-section-next')),
          findsNothing,
        );
        final overviewLabel = find.text(
          english ? 'Choose a station to view a section' : '역을 골라 구간 보기',
        );
        final picker = find.byKey(const ValueKey('stamp-book-station-picker'));
        expect(overviewLabel, findsOneWidget);
        expect(
          find.descendant(of: picker, matching: overviewLabel),
          findsNothing,
        );
        expect(
          tester.getTopLeft(picker).dy - tester.getBottomLeft(overviewLabel).dy,
          closeTo(8, .01),
        );
        expect(tester.getSize(picker).height, greaterThanOrEqualTo(48));
        await tap('stamp-book-station-picker');
        final option = find.byKey(
          const ValueKey('stamp-book-station-option-10'),
        );
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        await tester.tap(option);
        await tester.pumpAndSettle();
        final detail = tester.widget<YamanoteStampMap>(map);
        expect(detail.fitWhole, isFalse);
        expect(detail.selected, 10);
        expect(overviewLabel, findsNothing);
        expect(
          find.descendant(
            of: picker,
            matching: find.text(english ? 'Select station' : '역 선택'),
          ),
          findsOneWidget,
        );
        expect(
          StampBookDiagramKind.fukuokaAirport.sectionStationIndices(
            detail.selected,
            overview: false,
          ),
          [8, 9, 10, 11, 12],
        );
        void expectRange(int first, int last) {
          final displayMode = english
              ? StationNameDisplayMode.japaneseEnglish
              : StationNameDisplayMode.korean;
          final start = stampStationName(
            fukuokaAirportBookStations[first],
            displayMode,
          );
          final end = stampStationName(
            fukuokaAirportBookStations[last],
            displayMode,
          );
          expect(
            find.text('$start – $end · ${english ? '5 stations' : '5개 역'}'),
            findsOneWidget,
          );
        }

        expectRange(8, 12);
        await tap('stamp-book-section-previous');
        expect(tester.widget<YamanoteStampMap>(map).selected, 7);
        expectRange(5, 9);
        await tap('stamp-book-section-next');
        await tap('stamp-book-section-next');
        expect(tester.widget<YamanoteStampMap>(map).selected, 12);
        expect(
          tester
              .widget<TextButton>(
                find.byKey(const ValueKey('stamp-book-section-next')),
              )
              .onPressed,
          isNull,
        );
        expect(find.text(english ? 'Show overview' : '전체 보기'), findsOneWidget);
        await tap('stamp-book-section-overview');
        expect(tester.widget<YamanoteStampMap>(map).fitWhole, isTrue);
        expect(
          find.byKey(const ValueKey('stamp-book-section-overview')),
          findsNothing,
        );
        await tap('stamp-book-tab-list');
        expect(
          find.byKey(
            ValueKey('stamp-book-list-${fukuokaAirportBookStations.first.id}'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('diagram windows include every station and stay inside the line', () {
    expect(
      StampBookDiagramKind.fukuokaAirport.sectionStationIndices(
        0,
        overview: true,
      ),
      List.generate(13, (i) => i),
    );
    for (var i = 0; i < 13; i++) {
      final window = StampBookDiagramKind.fukuokaAirport.sectionStationIndices(
        i,
        overview: false,
      );
      expect(window, hasLength(5));
      expect(window, contains(i));
      expect(window.first, greaterThanOrEqualTo(0));
      expect(window.last, lessThan(13));
    }
  });
}
