import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/stamp_book_style.dart';
import 'package:ic_card_reader/src/features/station_stamps/presentation/yamanote_stamp_map.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';
import 'stamp_test_support.dart' show app;

const preview = bool.fromEnvironment('STAMP_PREVIEW');

class _LabelCanvas extends TestRecordingCanvas {
  final labels = <Rect>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    labels.add(offset & Size(paragraph.longestLine, paragraph.height));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!preview) {
      return;
    }
    for (final font in {
      'Preview': 'C:/Windows/Fonts/malgun.ttf',
      'PreviewLatin': 'C:/Windows/Fonts/arial.ttf',
      'PreviewJapanese': 'C:/Windows/Fonts/YuGothM.ttc',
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
    '39 names stay close without label or station-dot overlap in every language mode',
    () {
      for (final mode in StationNameDisplayMode.values) {
        for (final scale in [1.0, 2.0]) {
          final canvas = Size(2800 * scale, 1000 * scale);
          final points = projectChuoSobu(canvas);
          final labels = chuoSobuBookLine.stations
              .map(
                (s) =>
                    TextPainter(
                      text: TextSpan(
                        text: stampStationName(s, mode),
                        style: TextStyle(
                          fontFamily: preview ? 'Preview' : 'Ahem',
                          fontFamilyFallback: const [
                            'PreviewJapanese',
                            'PreviewLatin',
                          ],
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      textDirection: TextDirection.ltr,
                      textScaler: TextScaler.linear(scale),
                    )..layout(
                      maxWidth: mode == StationNameDisplayMode.japaneseEnglish
                          ? 180
                          : 120,
                    ),
              )
              .toList();
          final rects = layoutChuoSobuLabels(
            points,
            labels.map((t) => t.size).toList(),
            canvas,
          );
          expect(rects.length, 39);
          for (var i = 0; i < rects.length; i++) {
            final r = rects[i], p = points[i];
            final dx = math.max(math.max(r.left - p.dx, p.dx - r.right), 0.0),
                dy = math.max(math.max(r.top - p.dy, p.dy - r.bottom), 0.0);
            expect(
              math.sqrt(dx * dx + dy * dy),
              lessThanOrEqualTo(50.01),
              reason: '$mode/$scale/${chuoSobuBookLine.stations[i].japanese}',
            );
            expect(
              r.left >= 0 &&
                  r.right <= canvas.width &&
                  r.top >= 0 &&
                  r.bottom <= canvas.height,
              true,
            );
            for (var j = 0; j < rects.length; j++) {
              if (i != j) {
                expect(
                  r.overlaps(rects[j]),
                  false,
                  reason: '$mode/$scale labels $i/$j',
                );
              }
              expect(
                r.overlaps(Rect.fromCircle(center: points[j], radius: 7)),
                false,
                reason: '$mode/$scale label $i / station $j',
              );
            }
          }
          for (final label in labels) {
            label.dispose();
          }
        }
      }
    },
  );

  testWidgets('only the approved Yamanote and Keisei stops have name leaders', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Scaffold(body: SizedBox())));
    final colors = StampBookColors(tester.element(find.byType(Scaffold)));
    for (final kind in StampBookDiagramKind.values) {
      for (final overview
          in kind.usesSectionOverview ? [false, true] : [true]) {
        final count = switch ((kind, overview)) {
          (StampBookDiagramKind.meitetsuNagoyaMain, true) => 4,
          (StampBookDiagramKind.jrHokkaidoAirport, true) => 5,
          (_, false) => 5,
          _ => kind.stations.length,
        };
        for (final scale in [1.0, 2.0]) {
          final size = kind.usesSectionOverview
              ? Size(280, 270 + (scale - 1) * 200)
              : Size(480 * scale, 700 * scale);
          final painter = YamanoteStampMapPainter(
            collected: const {},
            mode: StationNameDisplayMode.english,
            selected: 5,
            colors: colors,
            textScaler: TextScaler.linear(scale),
            textStyle: const TextStyle(
              fontFamily: preview ? 'PreviewLatin' : 'Ahem',
            ),
            kind: kind,
            fitWhole: overview,
          );
          void paintDiagram(Canvas canvas) => painter.paint(canvas, size);
          if (kind == StampBookDiagramKind.keiseiAirport) {
            final canvas = TestRecordingCanvas();
            paintDiagram(canvas);
            final allowed = kind.project(size).skip(2).map((p) => p.dx).toSet();
            final leaders = canvas.invocations
                .map((call) => call.invocation)
                .where((call) => call.memberName == #drawLine)
                .map((call) => (call.positionalArguments.first as Offset).dx)
                .toList();
            // Synthetic canvas and fonts don't always have room for every
            // line; the real-font widget test checks all ten.
            expect(leaders, isNotEmpty);
            expect(allowed, containsAll(leaders));
            expect(leaders.toSet(), hasLength(leaders.length));
          } else if (kind == StampBookDiagramKind.yamanote) {
            expect(paintDiagram, paintsExactlyCountTimes(#drawLine, 2));
          } else {
            expect(paintDiagram, paintsExactlyCountTimes(#drawLine, 0));
          }
          expect(
            paintDiagram,
            paintsExactlyCountTimes(
              #drawPath,
              kind == StampBookDiagramKind.jrKansaiAirport ? 3 : 1,
            ),
          );
          expect(paintDiagram, paintsExactlyCountTimes(#drawCircle, count * 2));
          if (preview && kind.usesSectionOverview) {
            await tester.runAsync(() async {
              final recorder = ui.PictureRecorder();
              final canvas = Canvas(recorder)
                ..drawRect(Offset.zero & size, Paint()..color = colors.paper);
              paintDiagram(canvas);
              final picture = recorder.endRecording();
              final image = await picture.toImage(
                size.width.toInt(),
                size.height.toInt(),
              );
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              image.dispose();
              picture.dispose();
              await File(
                '.dart_tool/stamp-no-leader-${kind.name}-$overview-$scale.png',
              ).writeAsBytes(bytes!.buffer.asUint8List());
            });
          }
        }
      }
    }
  });

  testWidgets('Yamanote north labels stay clear of the route and each other', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Scaffold(body: SizedBox())));
    final colors = StampBookColors(tester.element(find.byType(Scaffold)));
    const kind = StampBookDiagramKind.yamanote;
    int station(String id) =>
        kind.stations.indexWhere((s) => s.id == 'jr-east:$id');
    final komagome = station('komagome'),
        sugamo = station('sugamo'),
        otsuka = station('otsuka'),
        nishi = station('nishi-nippori');
    for (final (mode, scale, size, selected) in [
      (StationNameDisplayMode.korean, 1.0, const Size(360, 520), 0),
      (StationNameDisplayMode.english, 2.0, const Size(740, 1050), sugamo),
      (
        StationNameDisplayMode.japaneseEnglish,
        2.0,
        const Size(985, 1400),
        komagome,
      ),
    ]) {
      final painter = YamanoteStampMapPainter(
        collected: const {},
        mode: mode,
        selected: selected,
        colors: colors,
        textScaler: TextScaler.linear(scale),
        textStyle: TextStyle(
          fontFamily: preview ? 'Preview' : 'Ahem',
          fontFamilyFallback: const ['PreviewJapanese', 'PreviewLatin'],
        ),
        kind: kind,
      );
      final canvas = _LabelCanvas();
      painter.paint(canvas, size);
      final points = kind.project(size);
      final labels = canvas.labels;
      expect(labels, hasLength(30));
      final connectors = canvas.invocations
          .map((c) => c.invocation)
          .where((c) => c.memberName == #drawLine)
          .toList();
      expect(connectors, hasLength(2), reason: '$mode / $scale / $size');
      for (final (index, expected) in [komagome, sugamo].indexed) {
        final args = connectors[index].positionalArguments;
        final start = args[0] as Offset;
        final end = args[1] as Offset;
        expect((start - points[expected]).distance, lessThanOrEqualTo(7.51));
        expect(labels[expected].inflate(2).contains(end), isTrue);
        expect(
          labels.indexed.any(
            (r) =>
                r.$1 != expected &&
                r.$2.overlaps(Rect.fromPoints(start, end).inflate(.5)),
          ),
          isFalse,
        );
      }
      expect(labels[sugamo].overlaps(labels[nishi]), isFalse);
      if (scale == 1) {
        expect(labels[sugamo].top - points[sugamo].dy, inInclusiveRange(8, 26));
      }
      for (final index in [komagome, sugamo, otsuka]) {
        final label = labels[index];
        for (var i = 0; i < points.length; i++) {
          final next = points[(i + 1) % points.length];
          for (var step = 0; step <= 40; step++) {
            expect(
              label.contains(Offset.lerp(points[i], next, step / 40)!),
              isFalse,
            );
          }
        }
      }
      if (preview && scale == 1) {
        await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          final screen = Canvas(recorder)..scale(2);
          screen.drawRect(Offset.zero & size, Paint()..color = colors.paper);
          painter.paint(screen, size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(720, 1040);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          await File(
            '.dart_tool/yamanote-north-labels.png',
          ).writeAsBytes(bytes.buffer.asUint8List());
          image.dispose();
          picture.dispose();
        });
      }
    }
  });

  for (final dark in [false, true]) {
    testWidgets('route hues render without path casing dark=$dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const Scaffold(body: SizedBox()), dark: dark),
      );
      final colors = StampBookColors(tester.element(find.byType(Scaffold)));
      final l1 = colors.ink.computeLuminance(),
          l2 = colors.paper.computeLuminance();
      expect(
        (math.max(l1, l2) + .05) / (math.min(l1, l2) + .05),
        greaterThanOrEqualTo(4.5),
      );
      for (final chuo in [false, true]) {
        final painter = YamanoteStampMapPainter(
          collected: const {},
          mode: StationNameDisplayMode.english,
          selected: 0,
          colors: colors,
          textScaler: TextScaler.noScaling,
          textStyle: const TextStyle(),
          chuoSobu: chuo,
        );
        expect(
          painter.routeColor,
          chuo ? StampBookRouteColors.chuoSobu : StampBookRouteColors.yamanote,
        );
        await tester.runAsync(() async {
          final recorder = ui.PictureRecorder(), canvas = Canvas(recorder);
          final size = chuo ? const Size(2800, 1000) : const Size(640, 910);
          expect(
            (Canvas c) => painter.paint(c, size),
            paintsExactlyCountTimes(#drawPath, 1),
            reason: 'one route stroke, without a second outline stroke',
          );
          canvas.drawRect(Offset.zero & size, Paint()..color = colors.paper);
          painter.paint(canvas, size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(
            size.width.toInt(),
            size.height.toInt(),
          );
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final color = painter.routeColor;
          var pixels = 0;
          for (var i = 0; i < bytes!.lengthInBytes; i += 4) {
            if (bytes.getUint8(i) == (color.r * 255).round() &&
                bytes.getUint8(i + 1) == (color.g * 255).round() &&
                bytes.getUint8(i + 2) == (color.b * 255).round()) {
              pixels++;
            }
          }
          expect(
            pixels,
            greaterThan(100),
            reason: 'rendered route hue, not only a constant',
          );
          image.dispose();
          picture.dispose();
        });
      }
      expect(tester.takeException(), isNull);
    });
  }
}
