import '../domain/mita_timetable.dart';
import '../domain/toei_alert_timetables.dart';
import 'alighting_station_catalog.g.dart';
import 'mita_timetable_repository.dart';
import 'protected_timetable_repository.dart';

typedef AlightingRouteLoader = Future<MitaTimetable> Function(String route);

/// A catalog is metadata only. Constructing/opening it performs zero timetable I/O.
class AlightingTimetableLoader {
  AlightingTimetableLoader({
    required this.catalog,
    required AlightingRouteLoader loadRoute,
  }) : _loadRoute = loadRoute;

  factory AlightingTimetableLoader.bundled() {
    final repositories = {
      'Toei.Mita': MitaTimetableRepository(),
      'Toei.Shinjuku': MitaTimetableRepository(
        path: MitaTimetableRepository.shinjukuAssetPath,
      ),
      'Toei.Asakusa': MitaTimetableRepository(
        path: MitaTimetableRepository.asakusaAssetPath,
      ),
      'Toei.Oedo': MitaTimetableRepository(
        path: MitaTimetableRepository.oedoAssetPath,
      ),
      'Nagoya.Higashiyama': MitaTimetableRepository(
        path: MitaTimetableRepository.nagoyaHigashiyamaAssetPath,
      ),
      'Fukuoka.Airport': MitaTimetableRepository(
        path: MitaTimetableRepository.fukuokaAirportAssetPath,
      ),
      'Fukuoka.Hakozaki': MitaTimetableRepository(
        path: MitaTimetableRepository.fukuokaHakozakiAssetPath,
      ),
      'Fukuoka.Nanakuma': MitaTimetableRepository(
        path: MitaTimetableRepository.fukuokaNanakumaAssetPath,
      ),
    };
    final hanzomon = ProtectedTimetableRepository();
    final rinkai = ProtectedRinkaiTimetableRepository();
    final metro = ProtectedMetroTimetablesRepository();
    return AlightingTimetableLoader(
      catalog: ToeiAlertTimetables([
        for (final row in alightingStationCatalogJson)
          MitaTimetable.fromJson(row),
      ]),
      loadRoute: (route) {
        if (route == 'TokyoMetro.Hanzomon') return hanzomon.load();
        if (route == 'TWR.Rinkai') return rinkai.load();
        if (ProtectedMetroTimetablesRepository.routes.contains(route)) {
          return metro.loadRoute(route);
        }
        final repository = repositories[route];
        if (repository == null) {
          return Future.error(ArgumentError.value(route, 'route'));
        }
        return repository.load();
      },
    );
  }

  final ToeiAlertTimetables catalog;
  final AlightingRouteLoader _loadRoute;
  final _cache = <String, Future<MitaTimetable>>{};

  Future<MitaTimetable> _route(String route) => _cache[route] ??= _load(route);
  Future<MitaTimetable> _load(String route) async {
    try {
      final table = await _loadRoute(route);
      if (table.route != route) {
        throw const FormatException('Unexpected timetable route');
      }
      return table;
    } catch (_) {
      _cache.remove(route);
      rethrow;
    }
  }

  /// Prefetch errors are handled here; the result-area retry repeats failed I/O.
  Future<void> prefetchFrom(String from) async {
    await Future.wait([
      for (final route
          in catalog.stationLines(from).map((l) => l.route).toSet())
        _route(route).then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    ]);
  }

  Future<ToeiAlertTimetables> loadPair(String from, String to) async {
    final routes = catalog
        .stationLines(to, from: from)
        .map((l) => l.route)
        .toSet();
    if (routes.isEmpty || !catalog.destinationsFrom(from).contains(to)) {
      throw ArgumentError('No supported direct line');
    }
    final loaded = <MitaTimetable>[], failed = <String>{};
    await Future.wait([
      for (final route in routes)
        () async {
          try {
            loaded.add(await _route(route));
          } catch (_) {
            failed.add(route);
          }
        }(),
    ]);
    if (loaded.isEmpty) {
      throw StateError('Selected timetables unavailable');
    }
    // Stable source order keeps equal-time candidate sorting unchanged.
    loaded.sort(
      (a, b) => routes
          .toList()
          .indexOf(a.route)
          .compareTo(routes.toList().indexOf(b.route)),
    );
    return ToeiAlertTimetables(loaded, unavailableRoutes: failed);
  }
}
