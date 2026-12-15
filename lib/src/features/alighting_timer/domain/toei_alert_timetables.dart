import 'alert_station_scope.dart';
import 'mita_timetable.dart';
import '../data/metro_alert_station_names.g.dart';

typedef ToeiAlertJourney = ({MitaTimetable timetable, MitaJourney trip});

/// A station is merged only when the operator confirms the interchange.
class ToeiAlertTimetables {
  ToeiAlertTimetables(
    List<MitaTimetable> timetables, {
    Set<String> unavailableRoutes = const {},
  }) : unavailableRoutes = Set.unmodifiable(unavailableRoutes) {
    for (final timetable in timetables) {
      final stops = <String, String>{};
      for (final station in timetable.stations) {
        final id =
            metroAlertCanonicalCodes[station.code] ??
            const {
              'R-01':
                  'TM-Y24', // Shin-kiba: Rinkai / Yurakucho, no JR extension.
              'S-06': 'I-10',
              'Z-06': 'S-05', // Kudanshita: Hanzomon / Shinjuku.
              'Z-07': 'I-10', // Jimbocho: Hanzomon / Mita / Shinjuku.
              'Z-08': 'I-09', // Otemachi: Hanzomon / Mita.
              'Z-12': 'S-13', // Sumiyoshi: Hanzomon / Shinjuku.
              'A-08': 'I-04',
              'E-07': 'I-12',
              'E-11': 'A-17',
              'E-13': 'S-11',
              'E-20': 'A-09',
              'E-27': 'S-01',
              'N-18': 'K-11', // Same Fukuoka Subway Hakata interchange.
            }[station.code] ??
            station.code;
        _stations.putIfAbsent(id, () => (code: id, japanese: station.japanese));
        stops[id] = station.code;
      }
      _lines[timetable] = stops;
    }
    _scope = AlertStationScope({
      for (final entry in _lines.entries) entry.key.route: entry.value.keys,
    });
  }

  final _stations = <String, MitaStation>{};
  final Set<String> unavailableRoutes;
  final _lines = <MitaTimetable, Map<String, String>>{};
  late final AlertStationScope _scope;

  Iterable<MitaStation> get stations => _stations.values;
  Iterable<String> get routes => _lines.keys.map((table) => table.route);
  MitaStation station(String id) => _stations[id]!;
  Set<String> destinationsFrom(String? id) => _scope
      .destinationsFrom(id)
      .where(
        (candidate) => _lines.entries.any(
          (entry) =>
              entry.value.containsKey(id) &&
              entry.value.containsKey(candidate) &&
              entry.key.supportsDestination(entry.value[candidate]!),
        ),
      )
      .toSet();

  Iterable<({String route, String code})> stationLines(
    String id, {
    String? from,
  }) sync* {
    for (final entry in _lines.entries) {
      final code = entry.value[id];
      if (code != null && (from == null || entry.value.containsKey(from))) {
        yield (
          route: entry.key.route,
          code:
              metroAlertDisplayCodes[code] ??
              (entry.key.route == 'Fukuoka.Hakozaki' && code == 'K-09'
                  ? 'H-01'
                  : entry.key.route == 'Nagoya.Higashiyama'
                  ? code.replaceFirst('NG-', '')
                  : code),
        );
      }
    }
  }

  ({MitaSearchStatus status, List<ToeiAlertJourney> journeys}) search({
    required String fromCode,
    required String toCode,
    required DateTime notBefore,
    int limit = 10,
    bool arriveBy = false,
    DateTime? earliestDeparture,
  }) {
    var status = MitaSearchStatus.outsideFeed;
    final journeys = <ToeiAlertJourney>[];
    for (final entry in _lines.entries) {
      final from = entry.value[fromCode], to = entry.value[toCode];
      if (from == null || to == null || from == to) continue;
      final result = entry.key.search(
        fromCode: from,
        toCode: to,
        notBefore: notBefore,
        limit: limit,
        arriveBy: arriveBy,
        earliestDeparture: earliestDeparture,
      );
      if (result.status == MitaSearchStatus.available ||
          status == MitaSearchStatus.outsideFeed) {
        status = result.status;
      }
      journeys.addAll([
        for (final trip in result.journeys) (timetable: entry.key, trip: trip),
      ]);
    }
    journeys.sort(
      (a, b) => arriveBy
          ? b.trip.departureUtc.compareTo(a.trip.departureUtc)
          : a.trip.departureUtc.compareTo(b.trip.departureUtc),
    );
    return (status: status, journeys: journeys.take(limit).toList());
  }
}
