import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../domain/station_stamp_session.dart';
import '../domain/stamp_book_catalog.dart';
import 'stamp_book_style.dart';
import 'two_finger_diagram.dart';

/// Derived from the existing CC0 station coordinate asset, Tokyo-first order.
/// Coordinates connect station locations, not the actual railway track shape.
const yamanoteStampCoordinates = <(double, double)>[
  (35.681236, 139.767125),
  (35.69177, 139.770875),
  (35.698535, 139.773045),
  (35.707327777, 139.774847222),
  (35.71322, 139.775855),
  (35.721299833, 139.7783),
  (35.727986666, 139.77119),
  (35.732175, 139.766715),
  (35.7379, 139.761254),
  (35.736615, 139.747258),
  (35.73372, 139.74035),
  (35.731438888, 139.728691666),
  (35.7302, 139.71116),
  (35.720994444, 139.706880555),
  (35.7133125, 139.703965),
  (35.701063888, 139.700227777),
  (35.690833333, 139.700277777),
  (35.683827777, 139.702319444),
  (35.670233333, 139.702680555),
  (35.657954, 139.701742),
  (35.64668, 139.710125),
  (35.633405714, 139.715727142),
  (35.62606, 139.723696),
  (35.6197, 139.72855),
  (35.628135, 139.738535),
  (35.6355, 139.7407),
  (35.6456, 139.748),
  (35.655230555, 139.757627777),
  (35.66639, 139.7582),
  (35.67504, 139.76326),
];

String stampStationName(StampStation station, StationNameDisplayMode mode) =>
    displayStationName(
      japanese: station.japanese,
      korean: stampBookStationKorean(station),
      english: station.english,
      mode: mode,
    );

/// Real, isotropic local equirectangular projection. North is up.
List<Offset> projectYamanote(Size size) {
  const latitude = 35.6871128236;
  final raw = yamanoteStampCoordinates
      .map((c) => Offset(c.$2 * math.cos(latitude * math.pi / 180), -c.$1))
      .toList();
  final minX = raw.map((p) => p.dx).reduce(math.min),
      maxX = raw.map((p) => p.dx).reduce(math.max);
  final minY = raw.map((p) => p.dy).reduce(math.min),
      maxY = raw.map((p) => p.dy).reduce(math.max);
  final scale = math.min(
    (size.width - 170) / (maxX - minX),
    (size.height - 85) / (maxY - minY),
  );
  final center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
  return raw
      .map(
        (p) => (p - center) * scale + Offset(size.width / 2, size.height / 2),
      )
      .toList();
}

/// Same north-up, isotropic coordinate projection for the open Mitaka–Chiba route.
List<Offset> projectChuoSobu(Size size) {
  return _projectLinearRoute(size, chuoSobuBookCoordinates, 35.69, 400);
}

List<Offset> _projectLinearRoute(
  Size size,
  List<(double, double)> coordinates,
  double latitude,
  double padding,
) {
  final raw = coordinates
      .map((c) => Offset(c.$2 * math.cos(latitude * math.pi / 180), -c.$1))
      .toList();
  final minX = raw.map((p) => p.dx).reduce(math.min),
      maxX = raw.map((p) => p.dx).reduce(math.max);
  final minY = raw.map((p) => p.dy).reduce(math.min),
      maxY = raw.map((p) => p.dy).reduce(math.max);
  final factor = math.min(
    (size.width - padding) / (maxX - minX),
    (size.height - padding) / (maxY - minY),
  );
  final center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
  return raw
      .map(
        (p) => (p - center) * factor + Offset(size.width / 2, size.height / 2),
      )
      .toList();
}

/// Place names beside station dots, not at the far end of long leader lines.
/// Alternate nearby above/below positions, then try small offsets only when
/// another name or station dot would overlap. Coordinates never move.
List<Rect> layoutChuoSobuLabels(
  List<Offset> points,
  List<Size> labels,
  Size canvas,
) {
  assert(points.length == labels.length);
  final occupied = <Rect>[];
  final nodes = points
      .map((p) => Rect.fromCircle(center: p, radius: 7))
      .toList();
  for (var i = 0; i < points.length; i++) {
    final p = points[i], label = labels[i];
    Rect? chosen;
    for (final gap in [9.0, 14.0, 22.0, 34.0, 50.0]) {
      for (final above in [i.isEven, !i.isEven]) {
        for (final dx in [-label.width / 2, -label.width + 8, -8.0]) {
          final r = Rect.fromLTWH(
            p.dx + dx,
            above ? p.dy - gap - label.height : p.dy + gap,
            label.width,
            label.height,
          );
          if (r.left < 3 ||
              r.right > canvas.width - 3 ||
              r.top < 3 ||
              r.bottom > canvas.height - 3) {
            continue;
          }
          if (occupied.any((other) => other.inflate(3).overlaps(r)) ||
              nodes.any((node) => node.overlaps(r))) {
            continue;
          }
          chosen = r;
          break;
        }
        if (chosen != null) {
          break;
        }
      }
      if (chosen != null) {
        break;
      }
    }
    occupied.add(
      chosen ??
          Rect.fromLTWH(
            p.dx + 9,
            p.dy - label.height / 2,
            label.width,
            label.height,
          ),
    );
  }
  return occupied;
}

enum StampBookDiagramKind {
  yamanote,
  chuoSobu,
  midosuji,
  osakaLoop,
  fukuokaAirport,
  fukuokaNanakuma,
  nagoyaHigashiyama,
  meitetsuNagoyaMain,
  naritaExpress,
  keiseiAirport,
  meitetsuAirport,
  jrKansaiAirport,
  jrHokkaidoAirport,
  nankaiAirport;

  static StampBookDiagramKind forLine(StampLine line) => switch (line.id) {
    'yamanote' => yamanote,
    'service:jr-east:chuo-sobu-local' => chuoSobu,
    'N02-7693ee9aa33e' => midosuji,
    'N02-239d98587238' => osakaLoop,
    'N02-26b7e86bee05' => fukuokaAirport,
    'N02-5a6263f34a45' => fukuokaNanakuma,
    'N02-a7ae64bea01e' => nagoyaHigashiyama,
    'N02-b4a8abf8ee4a' => meitetsuNagoyaMain,
    'service:jr-east:narita-express' => naritaExpress,
    'service:keisei:narita-airport-access' => keiseiAirport,
    'service:meitetsu:tokoname-airport' => meitetsuAirport,
    'service:nankai:kansai-airport-access' => nankaiAirport,
    'service:jr-west:kansai-airport-access' => jrKansaiAirport,
    'service:jr-hokkaido:airport' => jrHokkaidoAirport,
    _ => throw ArgumentError.value(line.id, 'line', 'No diagram profile'),
  };

  List<StampStation> get stations => switch (this) {
    yamanote => yamanoteStampStations,
    chuoSobu => chuoSobuBookStations,
    midosuji => midosujiBookStations,
    osakaLoop => osakaLoopBookStations,
    fukuokaAirport => fukuokaAirportBookStations,
    fukuokaNanakuma => fukuokaNanakumaBookStations,
    nagoyaHigashiyama => nagoyaHigashiyamaBookStations,
    meitetsuNagoyaMain => meitetsuNagoyaMainBookStations,
    naritaExpress => naritaExpressBookStations,
    keiseiAirport => keiseiAirportBookStations,
    meitetsuAirport => meitetsuAirportBookStations,
    nankaiAirport => nankaiAirportBookStations,
    jrKansaiAirport => jrKansaiAirportBookStations,
    jrHokkaidoAirport => jrHokkaidoAirportBookStations,
  };

  Color get color => switch (this) {
    yamanote => StampBookRouteColors.yamanote,
    chuoSobu => StampBookRouteColors.chuoSobu,
    midosuji => StampBookRouteColors.midosuji,
    osakaLoop => StampBookRouteColors.osakaLoop,
    fukuokaAirport => StampBookRouteColors.fukuokaAirport,
    fukuokaNanakuma => StampBookRouteColors.fukuokaNanakuma,
    nagoyaHigashiyama => StampBookRouteColors.nagoyaHigashiyama,
    meitetsuNagoyaMain => StampBookRouteColors.meitetsuNagoyaMain,
    naritaExpress => StampBookRouteColors.naritaExpress,
    keiseiAirport => StampBookRouteColors.keiseiAirport,
    meitetsuAirport => StampBookRouteColors.meitetsuAirport,
    nankaiAirport => StampBookRouteColors.nankaiAirport,
    jrKansaiAirport => StampBookRouteColors.jrKansaiRapid,
    jrHokkaidoAirport => StampBookRouteColors.jrHokkaidoAirport,
  };

  bool get usesSectionOverview => switch (this) {
    chuoSobu ||
    fukuokaAirport ||
    fukuokaNanakuma ||
    nagoyaHigashiyama ||
    meitetsuNagoyaMain ||
    jrHokkaidoAirport => true,
    yamanote ||
    midosuji ||
    osakaLoop ||
    naritaExpress ||
    keiseiAirport ||
    meitetsuAirport ||
    jrKansaiAirport ||
    nankaiAirport => false,
  };

  List<(double, double)> get _sectionCoordinates => switch (this) {
    chuoSobu => chuoSobuBookCoordinates,
    fukuokaAirport => fukuokaAirportBookCoordinates,
    fukuokaNanakuma => fukuokaNanakumaBookCoordinates,
    nagoyaHigashiyama => nagoyaHigashiyamaBookCoordinates,
    meitetsuNagoyaMain => meitetsuNagoyaMainBookCoordinates,
    jrHokkaidoAirport => jrHokkaidoAirportBookCoordinates,
    _ => throw StateError('$name has no section overview'),
  };

  List<int> get _overviewLabels => switch (this) {
    chuoSobu => [
      0,
      9,
      18,
      stations.length - 1,
    ], // Mitaka, Shinjuku, Akihabara, Chiba.
    fukuokaAirport => [0, 7, 10, 12],
    fukuokaNanakuma => [
      0,
      10,
      13,
      stations.length - 1,
    ], // Hashimoto, Ropponmatsu, Yakuin, Hakata.
    nagoyaHigashiyama => [
      0,
      7,
      15,
      stations.length - 1,
    ], // Takabata, Nagoya, Motoyama, Fujigaoka.
    meitetsuNagoyaMain => [
      0,
      12,
      35,
      stations.length - 1,
    ], // Toyohashi, Higashi Okazaki, Meitetsu Nagoya, Meitetsu Gifu.
    jrHokkaidoAirport => [
      0,
      8,
      11,
      17,
      25,
    ], // Airport, Kita-Hiroshima, Sapporo, Teine, Otaru.
    _ => throw StateError('$name has no section overview'),
  };

  double get _sectionRouteHeight => switch (this) {
    fukuokaAirport => 58,
    jrHokkaidoAirport => 170,
    _ => 104,
  };

  bool get showsOverviewLandmarksOnly =>
      this == meitetsuNagoyaMain || this == jrHokkaidoAirport;

  int get overviewLandmarkCount => _overviewLabels.length;

  List<int> _markerStationIndices(int selected, {required bool overview}) =>
      overview && showsOverviewLandmarksOnly
      ? _overviewLabels
      : sectionStationIndices(selected, overview: overview);

  /// Five adjacent stations, keeping a full window at either terminus.
  List<int> sectionStationIndices(int selected, {required bool overview}) {
    final count = stations.length;
    if (overview) return List.generate(count, (index) => index);
    final start = (selected - 2).clamp(0, count - 5);
    return List.generate(5, (index) => start + index);
  }

  bool get closed => this == yamanote || this == osakaLoop;
  bool get branched =>
      this == naritaExpress || this == keiseiAirport || this == jrKansaiAirport;
  List<List<int>> get pathSegments => switch (this) {
    naritaExpress => naritaExpressBookSegments,
    keiseiAirport => keiseiAirportBookSegments,
    jrKansaiAirport => jrKansaiAirportBookSegments,
    _ => [List.generate(stations.length, (i) => i)],
  };
  (int, int)? get _airportTerminalIndices => switch (this) {
    naritaExpress => (0, 1),
    keiseiAirport => (11, 10),
    _ => null,
  };
  double get minimumScale => usesSectionOverview ? .02 : .2;

  List<Offset> project(Size size) => switch (this) {
    yamanote => projectYamanote(size),
    chuoSobu => projectChuoSobu(size),
    midosuji => projectMidosuji(size),
    osakaLoop => _projectOsaka(osakaLoopBookCoordinates, size),
    fukuokaAirport => _projectLinearRoute(
      size,
      fukuokaAirportBookCoordinates,
      33.59,
      180,
    ),
    fukuokaNanakuma => _projectLinearRoute(
      size,
      fukuokaNanakumaBookCoordinates,
      33.57,
      180,
    ),
    nagoyaHigashiyama => _projectLinearRoute(
      size,
      nagoyaHigashiyamaBookCoordinates,
      35.17,
      120,
    ),
    meitetsuNagoyaMain => _projectLinearRoute(
      size,
      meitetsuNagoyaMainBookCoordinates,
      35.1,
      120,
    ),
    naritaExpress => _projectLinearRoute(
      size,
      naritaExpressBookCoordinates,
      35.6,
      120,
    ),
    keiseiAirport => _projectLinearRoute(
      size,
      keiseiAirportBookCoordinates,
      35.76,
      120,
    ),
    meitetsuAirport => _projectLinearRoute(
      size,
      meitetsuAirportBookCoordinates,
      35.0,
      80,
    ),
    nankaiAirport => _projectLinearRoute(
      size,
      nankaiAirportBookCoordinates,
      34.5,
      100,
    ),
    jrKansaiAirport => _projectLinearRoute(
      size,
      jrKansaiAirportBookCoordinates,
      34.7,
      62,
    ),
    jrHokkaidoAirport => _projectLinearRoute(
      size,
      jrHokkaidoAirportBookCoordinates,
      43,
      100,
    ),
  };
}

List<Offset> projectMidosuji(Size size) =>
    _projectOsaka(midosujiBookCoordinates, size);

bool _segmentTouchesLabel(Offset a, Offset b, Rect label) {
  final bounds = Rect.fromPoints(a, b).inflate(.01);
  if (!bounds.overlaps(label)) return false;
  final delta = b - a;
  final sides =
      [label.topLeft, label.topRight, label.bottomLeft, label.bottomRight].map((
        corner,
      ) {
        final point = corner - a;
        return delta.dx * point.dy - delta.dy * point.dx;
      });
  return sides.any((side) => side <= 0) && sides.any((side) => side >= 0);
}

bool _loopTouchesLabel(List<Offset> points, Rect label) {
  for (var i = 0; i < points.length; i++) {
    if (_segmentTouchesLabel(
      points[i],
      points[(i + 1) % points.length],
      label,
    )) {
      return true;
    }
  }
  return false;
}

List<Offset> _projectOsaka(List<(double, double)> coordinates, Size size) {
  final longitudeScale = math.cos(34.68 * math.pi / 180);
  final points = coordinates
      .map((p) => Offset(p.$2 * longitudeScale, -p.$1))
      .toList(growable: false);
  final minX = points.map((p) => p.dx).reduce(math.min);
  final maxX = points.map((p) => p.dx).reduce(math.max);
  final minY = points.map((p) => p.dy).reduce(math.min);
  final maxY = points.map((p) => p.dy).reduce(math.max);
  final scale = math.min(
    (size.width - 170) / (maxX - minX),
    (size.height - 70) / (maxY - minY),
  );
  final center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
  return points
      .map((p) => (p - center) * scale + size.center(Offset.zero))
      .toList();
}

const bookDiagramSectionStep = 3;

class YamanoteStampMap extends StatefulWidget {
  const YamanoteStampMap({
    required this.collected,
    required this.mode,
    required this.selected,
    required this.controller,
    this.chuoSobu = false,
    this.kind,
    this.fitWhole = false,
    super.key,
  });
  final Set<String> collected;
  final StationNameDisplayMode mode;
  final int selected;
  final TransformationController controller;
  final bool chuoSobu;
  final StampBookDiagramKind? kind;
  final bool fitWhole;
  @override
  State<YamanoteStampMap> createState() => _YamanoteStampMapState();
}

class _YamanoteStampMapState extends State<YamanoteStampMap> {
  Size? _lastCanvas;
  Size? _lastViewport;
  @override
  Widget build(BuildContext context) {
    final colors = StampBookColors(context);
    final mode = widget.mode,
        collected = widget.collected,
        selected = widget.selected,
        controller = widget.controller;
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = textScaler.scale(1);
    final kind =
        widget.kind ??
        (widget.chuoSobu
            ? StampBookDiagramKind.chuoSobu
            : StampBookDiagramKind.yamanote);
    final stations = kind.stations;
    final sectionMap = kind.usesSectionOverview;
    final height = sectionMap
        ? math.max(
            264.0,
            (textScaler.scale(13) * 3 + 4) * 4 + kind._sectionRouteHeight + 42,
          )
        : (MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical -
                  420)
              .clamp(360.0, 520.0);
    final bilingual =
        mode == StationNameDisplayMode.both ||
        mode == StationNameDisplayMode.japaneseEnglish;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: colors.paper,
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  math.max(
                    constraints.maxWidth,
                    bilingual
                        ? 640.0
                        : mode == StationNameDisplayMode.english
                        ? 480.0
                        : 360.0,
                  ) *
                  math.max(1, scale / 1.3);
              final viewport = Size(constraints.maxWidth, height);
              // A short, single-language loop fits the compact panel without
              // shrinking the station labels to accommodate blank margins.
              final compactLoop =
                  kind == StampBookDiagramKind.yamanote && width == 360;
              final size = sectionMap
                  ? viewport
                  : Size(
                      width,
                      compactLoop ? 440.0 : math.max(520.0, width * 1.42),
                    );
              final fit = sectionMap
                  ? 1.0
                  : math.min(
                      constraints.maxWidth / size.width,
                      height / size.height,
                    );
              if (size != _lastCanvas || viewport != _lastViewport) {
                _lastCanvas = size;
                _lastViewport = viewport;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    controller.value = Matrix4.identity()
                      ..translateByDouble(
                        (constraints.maxWidth - size.width * fit) / 2,
                        (height - size.height * fit) / 2,
                        0,
                        1,
                      )
                      ..scaleByDouble(fit, fit, 1, 1);
                  }
                });
              }
              Widget diagram([double labelDetail = 1]) => CustomPaint(
                size: size,
                painter: YamanoteStampMapPainter(
                  collected: collected,
                  mode: mode,
                  selected: selected,
                  colors: colors,
                  textScaler: textScaler,
                  textStyle:
                      Theme.of(context).textTheme.bodySmall ??
                      const TextStyle(),
                  kind: kind,
                  fitWhole: widget.fitWhole,
                  labelDetail: labelDetail,
                ),
              );
              return Semantics(
                hint: switch (kind) {
                  StampBookDiagramKind.naritaExpress => localized(
                    context,
                    '시나가와에서 신주쿠 방면과 오후나 방면으로 나뉘는 정차역 도식.',
                    'Stop diagram with Shinjuku and Ofuna branches from Shinagawa.',
                    '品川から新宿方面と大船方面に分かれる停車駅の図です。',
                  ),
                  StampBookDiagramKind.keiseiAirport => localized(
                    context,
                    '우에노와 오시아게 방면이 아오토에서 만나요. 아오토와 신카마가야에는 일부 스카이라이너만 정차해요.',
                    'The Ueno and Oshiage branches meet at Aoto. Only some Skyliner trains stop at Aoto and Shin-Kamagaya.',
                    '京成上野方面と押上方面は青砥で合流します。青砥・新鎌ヶ谷には一部のスカイライナーのみ停車します。',
                  ),
                  StampBookDiagramKind.jrKansaiAirport => localized(
                    context,
                    '공항에서 덴노지까지 두 열차가 같은 구간을 달려요. 하루카는 오사카를 거쳐 교토로, 간쿠쾌속은 순환선을 거쳐 교바시로 가요.',
                    'Both services share the airport–Tennoji corridor. Haruka goes via Osaka to Kyoto; the rapid service takes the loop toward Kyobashi.',
                    '空港～天王寺は両列車の共通区間です。はるかは大阪経由で京都へ、関空快速は大阪環状線を経由して京橋方面へ向かいます。',
                  ),
                  _ => null,
                },
                label:
                    (sectionMap
                            ? kind
                                  ._markerStationIndices(
                                    selected,
                                    overview: widget.fitWhole,
                                  )
                                  .map((i) => stations[i])
                            : stations)
                        .map(
                          (s) =>
                              '${stampStationName(s, mode)}: ${localized(context, collected.contains(s.id) ? '수집 완료' : '미수집', collected.contains(s.id) ? 'Collected' : 'Not collected', collected.contains(s.id) ? '収集済み' : '未収集')}',
                        )
                        .join(', '),
                child: TwoFingerDiagram(
                  controller: controller,
                  minimumScale: kind.minimumScale,
                  sceneSize: size,
                  child: kind == StampBookDiagramKind.jrKansaiAirport
                      ? ValueListenableBuilder(
                          valueListenable: controller,
                          builder: (context, transform, _) {
                            // This transform scales X/Y only; the Z scale of
                            // one would misclassify a fitted map below 1×.
                            final zoom = transform.entry(0, 0).abs() / fit;
                            return diagram(
                              zoom >= 3.4
                                  ? 2.7
                                  : zoom >= 1.8
                                  ? 1.6
                                  : 1,
                            );
                          },
                        )
                      : diagram(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class YamanoteStampMapPainter extends CustomPainter {
  YamanoteStampMapPainter({
    required this.collected,
    required this.mode,
    required this.selected,
    required this.colors,
    required this.textScaler,
    required this.textStyle,
    this.chuoSobu = false,
    this.kind,
    this.fitWhole = false,
    this.labelDetail = 1,
  });
  final Set<String> collected;
  final StationNameDisplayMode mode;
  final int selected;
  final StampBookColors colors;
  final TextScaler textScaler;
  final TextStyle textStyle;
  final bool chuoSobu;
  final StampBookDiagramKind? kind;
  final bool fitWhole;
  final double labelDetail;
  StampBookDiagramKind get _profile =>
      kind ??
      (chuoSobu
          ? StampBookDiagramKind.chuoSobu
          : StampBookDiagramKind.yamanote);
  Color get routeColor => _profile.color;
  TextPainter _label(StampStation station) =>
      TextPainter(
        text: TextSpan(
          text: stampStationName(station, mode),
          style: textStyle.copyWith(
            fontSize: 11 / labelDetail,
            fontWeight: FontWeight.w600,
            color: colors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout(
        maxWidth:
            _profile == StampBookDiagramKind.midosuji ||
                _profile == StampBookDiagramKind.osakaLoop
            ? textScaler.scale(
                mode == StationNameDisplayMode.japaneseEnglish
                    ? 180
                    : mode == StationNameDisplayMode.english
                    ? 150
                    : 120,
              )
            : mode == StationNameDisplayMode.japaneseEnglish
            ? 180
            : 120,
      );
  @override
  void paint(Canvas canvas, Size size) {
    final profile = _profile;
    if (profile.usesSectionOverview) {
      _paintSections(canvas, size);
      return;
    }
    final points = profile.project(size);
    final stations = profile.stations;
    // A single route-colored stroke, without an outer casing.
    void paintRoute(Path route, Color color) => canvas.drawPath(
      route,
      Paint()
        ..color = color
        ..strokeWidth = 3.0 / labelDetail
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    final separateServices = profile == StampBookDiagramKind.jrKansaiAirport;
    if (separateServices) {
      final serviceColors = [
        colors.teal,
        colors.jrKansaiRapid,
        colors.jrKansaiHaruka,
      ];
      for (final (index, segment) in profile.pathSegments.indexed) {
        paintRoute(
          Path()..addPolygon([for (final i in segment) points[i]], false),
          serviceColors[index],
        );
      }
    } else {
      final path = Path();
      for (final segment in profile.pathSegments) {
        path.addPolygon([for (final i in segment) points[i]], profile.closed);
      }
      paintRoute(path, routeColor);
    }
    final jrRouteEdges = [
      if (separateServices)
        for (final segment in profile.pathSegments)
          for (var j = 1; j < segment.length; j++)
            (points[segment[j - 1]], points[segment[j]]),
    ];
    final labels = stations.map(_label).toList();
    final occupied = <Rect>[];
    final nodeRects = points
        .map((p) => Rect.fromCircle(center: p, radius: 6 / labelDetail))
        .toList();
    final labelOrder = profile == StampBookDiagramKind.keiseiAirport
        ? [11, 10, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1]
        : separateServices
        ? <int>{
            selected,
            // Termini and interchange stations first in the city cluster.
            0, 20, 9, 15, 18, 19, 2, 13,
            ...List.generate(points.length, (i) => i),
          }.toList()
        : List.generate(points.length, (i) => i);
    final nameGaps = profile == StampBookDiagramKind.meitetsuAirport
        ? const [9.0, 16.0, 24.0]
        : const [9.0];
    final leader = profile == StampBookDiagramKind.keiseiAirport
        ? (Paint()
            ..color = colors.muted
            ..strokeWidth = 0.85
            ..strokeCap = StrokeCap.round)
        : null;
    final labelRects = <int, Rect>{};
    final leaderEnds = <int, Offset>{};
    final leaderClearances = <Rect>[];
    Offset leaderStart(int i, Offset end) {
      final p = points[i];
      final gap = i == 4 && selected == 3
          ? 10.0
          : i == selected
          ? 7.3
          : 6.0;
      return p.translate(0, end.dy < p.dy ? -gap : gap);
    }

    bool fitsLabel(Rect r) =>
        r.left >= 3 &&
        r.right <= size.width - 3 &&
        r.top >= 3 &&
        r.bottom <= size.height - 3 &&
        !occupied.any((o) => o.inflate(2).overlaps(r)) &&
        !nodeRects.any((o) => o.overlaps(r)) &&
        !leaderClearances.any((o) => o.overlaps(r));

    final yamanoteLeaders = <(Offset, Offset)>[];
    if (profile == StampBookDiagramKind.yamanote) {
      // Reserve the tight north-side labels before their neighbors are placed.
      // Only Komagome and Sugamo need a connector; keep Otsuka inside the loop.
      const northLabels = [
        ('jr-east:komagome', true, true, 0.0),
        ('jr-east:sugamo', false, true, 5.0),
        ('jr-east:otsuka', false, false, -5.0),
      ];
      for (final (id, above, hasLeader, preferredShift) in northLabels) {
        final i = stations.indexWhere((s) => s.id == id);
        final p = points[i], tp = labels[i];
        final lines = hasLeader ? tp.computeLineMetrics() : null;
        search:
        for (final outside in [above, !above]) {
          for (final extraGap in [
            0.0,
            4.0,
            8.0,
            14.0,
            22.0,
            32.0,
            48.0,
            64.0,
          ]) {
            for (final shift in [
              preferredShift,
              0.0,
              -10.0,
              10.0,
              -20.0,
              20.0,
              -36.0,
              36.0,
              -54.0,
              54.0,
            ]) {
              final gap = (hasLeader ? 12.0 : 8.0) + extraGap;
              final r = Rect.fromLTWH(
                p.dx + shift - tp.width / 2,
                outside ? p.dy - gap - tp.height : p.dy + gap,
                tp.width,
                tp.height,
              );
              if (!fitsLabel(r) || _loopTouchesLabel(points, r.inflate(2))) {
                continue;
              }
              if (hasLeader) {
                // Anchor to the actual nearest line of text, not the unused
                // width of the paragraph's wrapping box.
                final textLines = lines!;
                final lineWidth =
                    (outside ? textLines.last : textLines.first).width;
                final inset = math.min(2.0, lineWidth / 2);
                final end = Offset(
                  p.dx
                      .clamp(r.left + inset, r.left + lineWidth - inset)
                      .toDouble(),
                  outside ? r.bottom + 1.5 : r.top - 1.5,
                );
                final delta = end - p;
                final start =
                    p + delta / delta.distance * (i == selected ? 7.5 : 5.0);
                final clearance = Rect.fromPoints(start, end).inflate(1);
                if (occupied.any(clearance.overlaps) ||
                    leaderClearances.any(clearance.overlaps) ||
                    nodeRects.indexed.any(
                      (node) => node.$1 != i && clearance.overlaps(node.$2),
                    )) {
                  continue;
                }
                yamanoteLeaders.add((start, end));
                leaderClearances.add(clearance);
              }
              labelRects[i] = r;
              occupied.add(r);
              break search;
            }
          }
        }
      }
    }

    if (leader != null) {
      // Reserve the vertical leaders together. If a later name is
      // blocked, try the next position for the earlier name that boxed it in.
      final airportOrder = labelOrder.where((i) => i >= 2).toList();
      final routeEdges = [
        for (final segment in profile.pathSegments)
          for (var j = 1; j < segment.length; j++)
            (points[segment[j - 1]], points[segment[j]]),
      ];
      var budget = 1400;
      var best = <int, Rect>{};
      var bestEnds = <int, Offset>{};
      var bestClearances = <Rect>[];
      bool place(int depth) {
        if (labelRects.length > best.length) {
          best = Map.of(labelRects);
          bestEnds = Map.of(leaderEnds);
          bestClearances = List.of(leaderClearances);
        }
        if (depth == airportOrder.length) return true;
        if (budget-- <= 0) return false;
        final i = airportOrder[depth];
        final p = points[i];
        final tp = labels[i];
        final above = i.isEven;
        final sides = switch (i) {
          2 || 4 || 11 => const [false],
          3 || 10 => const [true],
          _ => [above, !above],
        };
        for (var lane = 0; lane < 16; lane++) {
          // Move the wide terminal labels away from the neighboring stems.
          final gap = (i >= 10 ? 26.0 : 14.0) + lane * 8;
          for (final placeAbove in sides) {
            final top = placeAbove ? p.dy - gap - tp.height : p.dy + gap;
            final end = Offset(
              p.dx,
              placeAbove ? top + tp.height + 3 : top - 3,
            );
            final start = leaderStart(i, end);
            final clearance = Rect.fromPoints(start, end).inflate(1.25);
            if (occupied.any(clearance.overlaps) ||
                leaderClearances.any(clearance.overlaps) ||
                routeEdges.any(
                  (edge) => _segmentTouchesLabel(
                    edge.$1,
                    edge.$2,
                    clearance.inflate(1.5),
                  ),
                ) ||
                points.indexed.any((node) {
                  if (node.$1 == i) return false;
                  final center = node.$2;
                  final nearest = Offset(
                    p.dx,
                    center.dy.clamp(
                      math.min(start.dy, end.dy),
                      math.max(start.dy, end.dy),
                    ),
                  );
                  return (nearest - center).distance <
                      (node.$1 == selected ? 7.6 : 5.1);
                })) {
              continue;
            }
            for (final offset in [tp.width / 2, tp.width - 5, 5.0]) {
              final rect = Rect.fromLTWH(
                (p.dx - offset).clamp(
                  4.0,
                  math.max(4.0, size.width - tp.width - 4),
                ),
                top,
                tp.width,
                tp.height,
              );
              if (!fitsLabel(rect)) continue;
              labelRects[i] = rect;
              leaderEnds[i] = end;
              occupied.add(rect);
              leaderClearances.add(clearance);
              if (place(depth + 1)) return true;
              leaderClearances.removeLast();
              occupied.removeLast();
              leaderEnds.remove(i);
              labelRects.remove(i);
              if (budget <= 0) return false;
            }
          }
        }
        return false;
      }

      if (!place(0)) {
        labelRects.addAll(best);
        occupied.addAll(best.values);
        leaderEnds.addAll(bestEnds);
        leaderClearances.addAll(bestClearances);
      }
    }

    for (final i in labelOrder) {
      if (labelRects.containsKey(i)) continue;
      final p = points[i];
      final tp = labels[i];
      final left =
          profile == StampBookDiagramKind.midosuji ||
              profile == StampBookDiagramKind.meitetsuAirport
          ? i.isEven
          : p.dx < size.width / 2;
      Rect? chosen;
      final candidates = <Rect>[];
      if (profile == StampBookDiagramKind.nankaiAirport && (i == 1 || i == 2)) {
        // Keep the two city stops beside their own markers, not above
        // the cluster where their names could be read in reverse order.
        candidates.add(
          Rect.fromLTWH(
            p.dx - tp.width - 9,
            p.dy - tp.height / 2 + (i == 2 ? 5 : 0),
            tp.width,
            tp.height,
          ),
        );
      }
      if (profile == StampBookDiagramKind.nankaiAirport &&
          i == points.length - 1) {
        // The bridge runs down-right from the island station. Keep the
        // terminus name on the clear side of that diagonal.
        candidates.add(
          Rect.fromLTWH(
            (p.dx - tp.width / 2).clamp(
              4.0,
              math.max(4.0, size.width - tp.width - 4),
            ),
            p.dy - tp.height - 10,
            tp.width,
            tp.height,
          ),
        );
      }
      if (profile == StampBookDiagramKind.keiseiAirport && (i == 0 || i == 2)) {
        // The city ends have nearly identical latitudes. Place each name on
        // its own side so they don't read as labels for the other end.
        candidates.add(
          Rect.fromLTWH(
            (i == 0 ? p.dx - tp.width : p.dx + 9).clamp(
              4.0,
              math.max(4.0, size.width - tp.width - 4),
            ),
            p.dy + 10,
            tp.width,
            tp.height,
          ),
        );
      }
      final airportTerminals = profile._airportTerminalIndices;
      if (airportTerminals != null &&
          (i == airportTerminals.$1 || i == airportTerminals.$2)) {
        // The terminal platforms are geographically close: place their names
        // on opposite sides of the pair without moving the station dots.
        candidates.add(
          Rect.fromLTWH(
            (p.dx - tp.width / 2).clamp(
              4.0,
              math.max(4.0, size.width - tp.width - 4),
            ),
            i == airportTerminals.$1 ? p.dy + 12 : p.dy - tp.height - 12,
            tp.width,
            tp.height,
          ),
        );
      }
      for (final shift
          in separateServices
              ? [0.0, -8.0, 8.0, -16.0, 16.0, -24.0, 24.0]
              : [0.0, -14.0, 14.0, -28.0, 28.0, -42.0, 42.0, -56.0, 56.0]) {
        // Try a slightly wider space beside a crowded stop before moving its
        // label up or down, where it could read as the adjoining station.
        for (final gap in nameGaps) {
          for (final side in [left, !left]) {
            candidates.add(
              Rect.fromLTWH(
                side
                    ? p.dx - tp.width - gap / labelDetail
                    : p.dx + gap / labelDetail,
                p.dy - tp.height / 2 + shift / labelDetail,
                tp.width,
                tp.height,
              ),
            );
          }
        }
      }
      if (leader != null) {
        final centeredX = (p.dx - tp.width / 2)
            .clamp(4.0, math.max(4.0, size.width - tp.width - 4))
            .toDouble();
        final step = math.max(16.0, tp.height + 6);
        for (var lane = 0; lane < 10; lane++) {
          final gap = 14 + lane * step;
          candidates.addAll([
            Rect.fromLTWH(centeredX, p.dy + gap, tp.width, tp.height),
            Rect.fromLTWH(
              centeredX,
              p.dy - gap - tp.height,
              tp.width,
              tp.height,
            ),
          ]);
        }
      }
      for (final r in candidates) {
        if (!fitsLabel(r)) continue;
        if (separateServices &&
            jrRouteEdges.any(
              (edge) => _segmentTouchesLabel(edge.$1, edge.$2, r.inflate(2)),
            )) {
          continue;
        }
        if (profile == StampBookDiagramKind.osakaLoop &&
            _loopTouchesLabel(points, r.inflate(2))) {
          continue;
        }
        if (profile == StampBookDiagramKind.nankaiAirport &&
            points.indexed
                .skip(1)
                .any(
                  (pair) => _segmentTouchesLabel(
                    points[pair.$1 - 1],
                    pair.$2,
                    r.inflate(2),
                  ),
                )) {
          continue;
        }
        chosen = r;
        break;
      }
      // In this dense corridor, an unanchored name can look like a different
      // station. Keep its marker and defer the name to zoom or selection.
      if (chosen == null && separateServices && i != selected) continue;
      final rect =
          chosen ??
          Rect.fromLTWH(
            profile.branched
                ? (p.dx + 9).clamp(
                    4.0,
                    math.max(4.0, size.width - tp.width - 4),
                  )
                : p.dx + 9,
            p.dy - tp.height / 2,
            tp.width,
            tp.height,
          );
      occupied.add(rect);
      labelRects[i] = rect;
    }
    if (leader != null) {
      for (final MapEntry(key: i, value: end) in leaderEnds.entries) {
        final start = leaderStart(i, end);
        final clearance = Rect.fromPoints(start, end).inflate(1.25);
        // In an extreme viewport a fallback label can take the reserved
        // space. Omit that leader rather than drawing through a name.
        if (!occupied.any(clearance.overlaps)) {
          canvas.drawLine(start, end, leader);
        }
      }
    }
    if (yamanoteLeaders.isNotEmpty) {
      final guide = Paint()
        ..color = colors.muted.withValues(alpha: .7)
        ..strokeWidth = .85
        ..strokeCap = StrokeCap.round;
      for (final (start, end) in yamanoteLeaders) {
        canvas.drawLine(start, end, guide);
      }
    }
    // Preserve the labels and markers above all the thin leader strokes.
    for (final i in labelOrder) {
      final rect = labelRects[i];
      if (rect != null) labels[i].paint(canvas, rect.topLeft);
      _paintStation(
        canvas,
        points[i],
        acquired: collected.contains(stations[i].id),
        active: selected == i,
      );
    }
    for (final label in labels) {
      label.dispose();
    }
  }

  void _paintSections(Canvas canvas, Size size) {
    final profile = _profile;
    final indices = profile.sectionStationIndices(selected, overview: fitWhole);
    final route = profile._sectionCoordinates;
    final coordinates = indices.map((i) => route[i]);
    final longitudeScale = math.cos(route.first.$1 * math.pi / 180);
    final raw = coordinates
        .map((c) => Offset(c.$2 * longitudeScale, -c.$1))
        .toList();
    final minX = raw.map((p) => p.dx).reduce(math.min);
    final maxX = raw.map((p) => p.dx).reduce(math.max);
    final minY = raw.map((p) => p.dy).reduce(math.min);
    final maxY = raw.map((p) => p.dy).reduce(math.max);
    final center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
    final factor = math.min(
      math.max(1.0, size.width - (fitWhole ? 56 : 36)) / (maxX - minX),
      (fitWhole ? profile._sectionRouteHeight : size.height * .38) /
          (maxY - minY),
    );
    final points = raw
        .map((p) => (p - center) * factor + size.center(Offset.zero))
        .toList();
    final path = Path()..addPolygon(points, false);
    canvas.drawPath(
      path,
      Paint()
        ..color = routeColor
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    final labels = fitWhole ? profile._overviewLabels : indices;
    final markerIndices = fitWhole && profile.showsOverviewLandmarksOnly
        ? labels
        : indices;
    final stations = profile.stations;
    final placedLabels = <Rect>[];
    final dots = [
      for (final index in markerIndices)
        Rect.fromCircle(center: points[indices.indexOf(index)], radius: 8),
    ];
    final labelSlots = [
      if (!fitWhole) labels.indexOf(selected),
      for (final (slot, index) in labels.indexed)
        if (fitWhole || index != selected) slot,
    ];
    for (final slot in labelSlots) {
      final index = labels[slot];
      final point = points[indices.indexOf(index)];
      final active = !fitWhole && index == selected;
      final label = TextPainter(
        text: TextSpan(
          text: stampStationName(stations[index], mode),
          style: textStyle.copyWith(
            fontSize: 12,
            height: 1.05,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: colors.ink,
          ),
        ),
        maxLines: 3,
        ellipsis: '…',
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout(maxWidth: math.max(1.0, math.min(180.0, size.width * .43)));
      Rect? best;
      var bestScore = double.infinity;
      // Start beside the dot; use a nearby free space for bends or larger text.
      for (final gap in [9.0, 15.0, 24.0, 36.0, 52.0, 72.0, 96.0]) {
        for (final direction in [slot.isEven ? -1 : 1, slot.isEven ? 1 : -1]) {
          for (final shift in [0.0, -.25, .25, -.42, .42]) {
            for (final alongside in [false, true]) {
              final x = alongside
                  ? point.dx + (direction < 0 ? -gap - label.width : gap)
                  : point.dx + (shift - .5) * label.width;
              final y = alongside
                  ? point.dy + (shift - .5) * label.height
                  : point.dy + (direction < 0 ? -gap - label.height : gap);
              final rect = Rect.fromLTWH(
                x.clamp(4.0, math.max(4.0, size.width - label.width - 4)),
                y.clamp(4.0, math.max(4.0, size.height - label.height - 4)),
                label.width,
                label.height,
              );
              final dx = math.max(rect.left - point.dx, point.dx - rect.right);
              final dy = math.max(rect.top - point.dy, point.dy - rect.bottom);
              var score =
                  math.max(0.0, dx) +
                  math.max(0.0, dy) +
                  (alongside
                      ? (point.dy - rect.center.dy).abs()
                      : (point.dx - rect.center.dx).abs());
              score +=
                  1000 *
                  (placedLabels
                          .where((r) => r.inflate(3).overlaps(rect))
                          .length +
                      dots.where((r) => r.overlaps(rect)).length);
              for (var i = 1; i < points.length; i++) {
                if (_segmentTouchesLabel(
                  points[i - 1],
                  points[i],
                  rect.inflate(2),
                )) {
                  score += 1000;
                  break;
                }
              }
              if (score < bestScore) {
                best = rect;
                bestScore = score;
              }
            }
          }
        }
        if (bestScore <= gap) break;
      }
      final rect = best!;
      placedLabels.add(rect);
      label.paint(canvas, rect.topLeft);
      label.dispose();
    }
    for (final index in markerIndices) {
      _paintStation(
        canvas,
        points[indices.indexOf(index)],
        acquired: collected.contains(stations[index].id),
        active: !fitWhole && selected == index,
      );
    }
  }

  void _paintStation(
    Canvas canvas,
    Offset p, {
    required bool acquired,
    required bool active,
  }) {
    final scale = labelDetail;
    canvas.drawCircle(
      p,
      (active ? 6 : 4) / scale,
      Paint()..color = acquired ? colors.teal : colors.paper,
    );
    canvas.drawCircle(
      p,
      (active ? 6 : 4) / scale,
      Paint()
        ..color = active ? colors.stamp : colors.ink
        ..strokeWidth = (active ? 2.3 : 1.2) / scale
        ..style = PaintingStyle.stroke,
    );
    if (acquired) {
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - 2 / scale, p.dy)
          ..lineTo(p.dx - .4 / scale, p.dy + 1.5 / scale)
          ..lineTo(p.dx + 2.5 / scale, p.dy - 1.8 / scale),
        Paint()
          ..color = colors.onTeal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 / scale,
      );
    }
  }

  @override
  bool shouldRepaint(YamanoteStampMapPainter oldDelegate) =>
      _profile != oldDelegate._profile ||
      collected != oldDelegate.collected ||
      mode != oldDelegate.mode ||
      selected != oldDelegate.selected ||
      labelDetail != oldDelegate.labelDetail ||
      fitWhole != oldDelegate.fitWhole ||
      colors.dark != oldDelegate.colors.dark ||
      textScaler != oldDelegate.textScaler ||
      textStyle != oldDelegate.textStyle;
}
