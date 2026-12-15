import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_page.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_style.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'stamp_test_support.dart' show app, showStampBookDiagram;
import 'stamp_persistence_test.dart' show MemoryStampStore;
import 'chuo_sobu_book_test.dart' show capture;

const preview = bool.fromEnvironment('STAMP_PREVIEW');
void main() {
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
  testWidgets(
    'three tabs open directly and seal previews leave collection intact',
    (tester) async {
      final session = StationStampSession()
        ..collect([yamanoteStampStations.first.id]);
      addTearDown(session.dispose);
      await tester.pumpWidget(app(YamanoteStampBookLinePage(session: session)));
      final map = find.byKey(const ValueKey('stamp-book-tab-map'));
      final list = find.byKey(const ValueKey('stamp-book-tab-list'));
      final stamps = find.byKey(const ValueKey('stamp-book-tab-stamps'));
      expect(find.text('남은 역 29개'), findsOneWidget);
      await tester.tap(find.byType(StampBookSeal).first);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('수집 완료')),
        findsOneWidget,
      );
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.tap(map);
      await tester.pumpAndSettle();
      expect(find.byType(YamanoteStampMap), findsOneWidget);
      expect(
        find.byKey(const ValueKey('stamp-book-station-list')),
        findsNothing,
      );
      await tester.tap(list);
      await tester.pumpAndSettle();
      final station = yamanoteStampStations[1];
      final row = find.byKey(ValueKey('stamp-book-list-${station.id}'));
      expect(
        find.descendant(of: row, matching: find.text(station.japanese)),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('미수집')),
        findsOneWidget,
      );
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.tap(stamps);
      await tester.pumpAndSettle();
      expect(find.byType(StampBookSeal), findsNWidgets(30));
      expect(session.collected, {yamanoteStampStations.first.id});
    },
  );
  for (final line in stampBookLines) {
    for (final mode in StationNameDisplayMode.values) {
      testWidgets(
        '${line.id} station list order, names, live collection and map state $mode',
        (tester) async {
          tester.view.physicalSize = const Size(375, 812);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final session = StationStampSession(store: MemoryStampStore());
          addTearDown(session.dispose);
          await session.restore();
          await tester.pumpWidget(
            app(
              StampBookLinePage(session: session, line: line),
              mode: mode,
              language: mode == StationNameDisplayMode.english ? 'en' : 'ko',
              dark: mode == StationNameDisplayMode.japaneseEnglish,
            ),
          );
          final toggle = find.byKey(const ValueKey('stamp-book-tab-list'));
          expect(toggle, findsOneWidget);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('stamp-book-station-list')),
            findsOneWidget,
          );
          expect(find.byType(YamanoteStampMap), findsNothing);
          await showStampBookDiagram(tester);
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .jumpTo(0);
          await tester.pumpAndSettle();
          final map = tester.widget<YamanoteStampMap>(
            find.byType(YamanoteStampMap),
          );
          map.controller.value = map.controller.value.clone()
            ..translateByDouble(12, 8, 0, 1);
          await tester.pump();
          final transform = map.controller.value.clone();
          expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
          final mapTab = find.byKey(const ValueKey('stamp-book-tab-map'));
          expect(
            tester.getCenter(toggle).dy,
            closeTo(tester.getCenter(mapTab).dy, .01),
          );
          expect(
            find.descendant(of: toggle, matching: find.byType(Text)),
            findsOneWidget,
          );
          final caption = find.byKey(const ValueKey('stamp-book-map-caption'));
          expect(caption, findsOneWidget);
          if (preview &&
              line.id == chuoSobuBookLine.id &&
              (mode == StationNameDisplayMode.korean ||
                  mode == StationNameDisplayMode.japaneseEnglish)) {
            await capture(tester, 'diagram-inline-caption-${mode.name}');
          }
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          final list = find.byKey(const ValueKey('stamp-book-station-list'));
          expect(list, findsOneWidget);
          expect(caption, findsNothing);
          final routeColor = line == jrKansaiAirportBookLine
              ? StampBookColors(tester.element(list)).jrKansaiRapid
              : StampBookDiagramKind.forLine(line).color;
          final starts = switch (line.id) {
            'service:jr-east:narita-express' => const {0, 4, 6},
            'service:keisei:narita-airport-access' => const {0, 2, 3},
            'service:jr-west:kansai-airport-access' => const {
              0,
              jrKansaiAirportKyotoGroupStart,
            },
            _ => const {0},
          };
          for (var i = 0; i < line.stations.length; i++) {
            final top = find.byKey(ValueKey('stamp-book-list-top-$i'));
            expect(
              tester.getSize(find.byKey(ValueKey('stamp-book-list-dot-$i'))),
              const Size(18, 18),
            );
            final bottom = find.byKey(ValueKey('stamp-book-list-bottom-$i'));
            expect(
              tester.widget<Container>(top).color,
              starts.contains(i) ? Colors.transparent : routeColor,
            );
            expect(
              tester.widget<Container>(bottom).color,
              i == line.stations.length - 1 || starts.contains(i + 1)
                  ? Colors.transparent
                  : routeColor,
            );
            if (!starts.contains(i)) {
              final previous = find.byKey(
                ValueKey('stamp-book-list-bottom-${i - 1}'),
              );
              expect(
                tester.getBottomLeft(previous).dy,
                closeTo(tester.getTopLeft(top).dy, .01),
              );
              expect(tester.getTopLeft(previous).dx, tester.getTopLeft(top).dx);
            }
          }
          expect(find.byType(YamanoteStampMap), findsNothing);
          final rows = line.stations
              .map((s) => find.byKey(ValueKey('stamp-book-list-${s.id}')))
              .toList();
          for (var i = 0; i < rows.length; i++) {
            expect(rows[i], findsOneWidget);
            expect(
              find.descendant(
                of: rows[i],
                matching: find.text(stampStationName(line.stations[i], mode)),
              ),
              findsOneWidget,
            );
            if (i > 0) {
              expect(
                tester.getTopLeft(rows[i]).dy,
                greaterThan(tester.getTopLeft(rows[i - 1]).dy),
              );
            }
          }
          session.collect([line.stations.first.id]);
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: rows.first,
              matching: find.text(
                mode == StationNameDisplayMode.english ? 'Collected' : '수집 완료',
              ),
            ),
            findsOneWidget,
          );
          if (preview &&
              line.id == chuoSobuBookLine.id &&
              (mode == StationNameDisplayMode.korean ||
                  mode == StationNameDisplayMode.japaneseEnglish)) {
            await capture(tester, 'station-list-aligned-top-${mode.name}');
          }
          await tester.ensureVisible(rows.last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(toggle);
          await tester.pumpAndSettle();
          await tester.tap(mapTab);
          await tester.pumpAndSettle();
          expect(find.byType(YamanoteStampMap), findsOneWidget);
          expect(map.controller.value, transform);
          expect(session.collected, {line.stations.first.id});
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .jumpTo(0);
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('stamp-book-tab-stamps')));
          await tester.pumpAndSettle();
          expect(toggle, findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final size in [
    const Size(320, 700),
    const Size(812, 375),
    const Size(1024, 768),
  ]) {
    testWidgets('station list large text dark responsive $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = StationStampSession(store: MemoryStampStore());
      addTearDown(session.dispose);
      await tester.pumpWidget(
        app(
          StampBookLinePage(session: session, line: chuoSobuBookLine),
          language: 'en',
          mode: StationNameDisplayMode.japaneseEnglish,
          dark: true,
          scale: 2,
        ),
      );
      final tab = find.byKey(const ValueKey('stamp-book-tab-map'));
      await tester.ensureVisible(tab);
      await tester.tap(tab);
      await tester.pumpAndSettle();

      final toggle = find.byKey(const ValueKey('stamp-book-tab-list'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('stamp-book-station-list')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(
          ValueKey('stamp-book-list-${chuoSobuBookLine.stations.last.id}'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
