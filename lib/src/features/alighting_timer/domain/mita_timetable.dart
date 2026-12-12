import 'dart:convert';

enum MitaSearchStatus { available, outsideFeed, unverifiedDate }

enum MitaDirection { nishiTakashimadaira, meguro }

typedef MitaStation = ({String code, String japanese});

typedef MitaJourney = ({
  String tripId,
  int serviceDateJst,
  MitaDirection direction,
  String headsignJapanese,
  DateTime departureUtc,
  DateTime arrivalUtc,
});

typedef MitaSearchResult = ({
  MitaSearchStatus status,
  List<MitaJourney> journeys,
});

/// Bundled operator segments. Dates are Japanese civil dates, not device dates.
class MitaTimetable {
  MitaTimetable._({
    required this.route,
    required this.feedVersion,
    required this.sourceSha256,
    required this.validFromJst,
    required this.validThroughJst,
    required this.stations,
    required int timeUnitSeconds,
    required Map<String, _Service> calendar,
    required Map<int, Map<String, bool>> exceptions,
    required Set<int> unverifiedDates,
    required List<_Trip> trips,
  }) : _timeUnitSeconds = timeUnitSeconds,
       _calendar = calendar,
       _exceptions = exceptions,
       _unverifiedDates = unverifiedDates,
       _stationIndexes = {
         for (var i = 0; i < stations.length; i++) stations[i].code: i,
       },
       _tripsByDirection = {
         for (final direction in MitaDirection.values)
           direction: trips
               .where((trip) => trip.direction == direction)
               .toList(),
       };

  factory MitaTimetable.fromJson(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final isFukuoka = const {
      'Fukuoka.Airport',
      'Fukuoka.Hakozaki',
      'Fukuoka.Nanakuma',
    }.contains(data['route']);
    final isNagoya = data['route'] == 'Nagoya.Higashiyama';
    if (!const {1, 2, 3, 4}.contains(data['schema']) ||
        !const {
          'Toei.Mita',
          'TWR.Rinkai',
          'TokyoMetro.Hanzomon',
          'TokyoMetro.Ginza',
          'TokyoMetro.Marunouchi',
          'TokyoMetro.Hibiya',
          'TokyoMetro.Tozai',
          'TokyoMetro.Chiyoda',
          'TokyoMetro.Yurakucho',
          'TokyoMetro.Namboku',
          'TokyoMetro.Fukutoshin',
          'Toei.Shinjuku',
          'Toei.Asakusa',
          'Toei.Oedo',
          'Fukuoka.Airport',
          'Fukuoka.Hakozaki',
          'Fukuoka.Nanakuma',
          'Nagoya.Higashiyama',
        }.contains(data['route']) ||
        data['timezone'] != 'Asia/Tokyo' ||
        (isFukuoka != (data['schema'] == 3)) ||
        (isNagoya != (data['schema'] == 4)) ||
        (isNagoya &&
            (data['timeUnit'] != 'minutes' ||
                data['arrivalPolicy'] != 'destination-departure-reference')) ||
        (isFukuoka &&
            (data['timeUnit'] != 'seconds' ||
                data['arrivalPolicy'] != 'standard-dwell-estimate'))) {
      throw const FormatException('Unsupported timetable asset');
    }
    final calendar = <String, _Service>{};
    final exceptions = <int, Map<String, bool>>{};
    for (final row in (data['calendar'] as List).cast<List>()) {
      calendar[row[0] as String] = (
        row[1] as int,
        row[2] as int,
        row[3] as int,
      );
    }
    for (final row in (data['exceptions'] as List).cast<List>()) {
      (exceptions[row[0] as int] ??= {})[row[1] as String] = row[2] == 1;
    }
    return MitaTimetable._(
      route: data['route'] as String,
      feedVersion: data['version'] as String,
      sourceSha256: data['sourceSha256'] as String,
      validFromJst: data['from'] as int,
      validThroughJst: data['to'] as int,
      stations: List.unmodifiable([
        for (final row in (data['stations'] as List).cast<List>())
          (code: row[0] as String, japanese: row[1] as String),
      ]),
      timeUnitSeconds: isFukuoka ? 1 : 60,
      calendar: calendar,
      exceptions: exceptions,
      unverifiedDates: (data['unverified'] as List).cast<int>().toSet(),
      trips: [
        for (final row in (data['trips'] as List).cast<List>())
          _Trip(
            row[0] as String,
            row[1] as String,
            MitaDirection.values[row[2] as int],
            row[3] as String,
            row[4] as int,
            (row[5] as List).cast<int>(),
            data['schema'] != 1 ? (row[6] as List).cast<int>() : null,
          ),
      ],
    );
  }

  final String route, feedVersion, sourceSha256;
  final int validFromJst, validThroughJst;
  final List<MitaStation> stations;
  final int _timeUnitSeconds;
  bool get usesEstimatedArrivals => route.startsWith('Fukuoka.');

  /// arrivalUtc is a reference instant, NOT an arrival estimate, on this route.
  bool get usesDepartureReference => route == 'Nagoya.Higashiyama';
  bool get requiresConservativeLead =>
      usesEstimatedArrivals || usesDepartureReference;
  List<int> get allowedLeadSeconds => usesDepartureReference
      ? const [90, 120]
      : usesEstimatedArrivals
      ? const [120]
      : const [10, 20, 30, 60, 120];

  bool supportsDestination(String code) =>
      !usesDepartureReference ||
      (code != stations.first.code && code != stations.last.code);

  /// Estimated routes never promise a near-arrival alert or alert before boarding.
  bool canSchedule(
    MitaJourney trip, {
    required int leadSeconds,
    required DateTime now,
  }) {
    if (!allowedLeadSeconds.contains(leadSeconds)) return false;
    final at = trip.arrivalUtc.subtract(Duration(seconds: leadSeconds));
    return at.isAfter(now) &&
        (!requiresConservativeLead || !at.isBefore(trip.departureUtc));
  }

  final Map<String, _Service> _calendar;
  final Map<int, Map<String, bool>> _exceptions;
  final Set<int> _unverifiedDates;
  final Map<String, int> _stationIndexes;
  final Map<MitaDirection, List<_Trip>> _tripsByDirection;

  static const _jstOffset = Duration(hours: 9);
  static const _day = Duration(days: 1);

  /// Finds departures at or after [notBefore] on its JST civil date only.
  /// With [arriveBy], [notBefore] is an inclusive arrival deadline instead:
  /// arrivals on that JST date, including prior-day departures, are returned
  /// latest-departure-first. [earliestDeparture] excludes already departed trains.
  /// Returned times are actual UTC instants, even for GTFS times past 24:00.
  /// An empty [MitaSearchStatus.available] result means no matching train.
  MitaSearchResult search({
    required String fromCode,
    required String toCode,
    required DateTime notBefore,
    int limit = 10,
    bool arriveBy = false,
    DateTime? earliestDeparture,
  }) {
    final from = _stationIndexes[fromCode];
    final to = _stationIndexes[toCode];
    if (from == null || to == null || from == to || limit < 1) {
      throw ArgumentError(
        'Choose two distinct stops on this line and a positive limit',
      );
    }
    final startUtc = notBefore.toUtc();
    if (!supportsDestination(toCode)) {
      return (status: MitaSearchStatus.available, journeys: const []);
    }
    final jstClock = startUtc.add(_jstOffset);
    final jstDay = DateTime.utc(jstClock.year, jstClock.month, jstClock.day);
    final dateStatus = _status(_dateKey(jstDay));
    if (dateStatus != MitaSearchStatus.available) {
      return (status: dateStatus, journeys: const []);
    }
    final nextMidnightUtc = jstDay.add(_day).subtract(_jstOffset);
    final direction = from < to
        ? MitaDirection.nishiTakashimadaira
        : MitaDirection.meguro;
    final journeys = <MitaJourney>[];

    // A departure after midnight can belong to the previous service day.
    for (final serviceDay in [jstDay.subtract(_day), jstDay]) {
      final serviceDate = _dateKey(serviceDay);
      if (_status(serviceDate) != MitaSearchStatus.available) continue;
      final active = _calendar.keys
          .where((service) => _runs(service, serviceDay, serviceDate))
          .toSet();
      final serviceMidnightUtc = serviceDay.subtract(_jstOffset);
      for (final trip
          in route == 'Toei.Oedo' || route.startsWith('TokyoMetro.')
              ? _tripsByDirection.values.expand((trips) => trips)
              : _tripsByDirection[direction]!) {
        if (!active.contains(trip.service)) continue;
        for (final boarding in trip.offsetsFor(from)) {
          final alighting = trip
              .offsetsFor(to)
              .where((offset) => offset > boarding)
              .firstOrNull;
          if (alighting == null ||
              boarding >= alighting ||
              (trip.times[boarding + 2] & 1) == 0 ||
              (trip.times[alighting + 2] & 2) == 0) {
            continue;
          }
          final departureUtc = serviceMidnightUtc.add(
            Duration(seconds: trip.times[boarding + 1] * _timeUnitSeconds),
          );
          if ((!arriveBy && departureUtc.isBefore(startUtc)) ||
              (earliestDeparture != null &&
                  departureUtc.isBefore(earliestDeparture.toUtc())) ||
              !departureUtc.isBefore(nextMidnightUtc)) {
            continue;
          }
          final arrivalUtc = serviceMidnightUtc.add(
            Duration(seconds: trip.times[alighting] * _timeUnitSeconds),
          );
          if (arriveBy &&
              (arrivalUtc.isAfter(startUtc) ||
                  arrivalUtc.isBefore(jstDay.subtract(_jstOffset)))) {
            continue;
          }
          if (_status(_dateKey(arrivalUtc.add(_jstOffset))) !=
              MitaSearchStatus.available) {
            continue;
          }
          journeys.add((
            tripId: trip.id,
            serviceDateJst: serviceDate,
            direction: trip.direction,
            headsignJapanese: trip.headsign,
            departureUtc: departureUtc,
            arrivalUtc: arrivalUtc,
          ));
        }
      }
    }
    journeys.sort((a, b) {
      final departure = a.departureUtc.compareTo(b.departureUtc);
      if (departure != 0) return arriveBy ? -departure : departure;
      return a.tripId.compareTo(b.tripId);
    });
    return (
      status: MitaSearchStatus.available,
      journeys: List.unmodifiable(journeys.take(limit)),
    );
  }

  MitaSearchStatus _status(int date) {
    if (date < validFromJst || date > validThroughJst) {
      return MitaSearchStatus.outsideFeed;
    }
    return _unverifiedDates.contains(date)
        ? MitaSearchStatus.unverifiedDate
        : MitaSearchStatus.available;
  }

  bool _runs(String id, DateTime day, int date) {
    final exception = _exceptions[date]?[id];
    if (exception != null) return exception;
    final (first, last, weekdays) = _calendar[id]!;
    return date >= first &&
        date <= last &&
        (weekdays & (1 << (day.weekday - 1))) != 0;
  }

  static int _dateKey(DateTime day) =>
      day.year * 10000 + day.month * 100 + day.day;
}

typedef _Service = (int, int, int);

class _Trip {
  const _Trip(
    this.id,
    this.service,
    this.direction,
    this.headsign,
    this.firstStopIndex,
    this.times,
    this.stopIndexes,
  );

  final String id, service, headsign;
  final MitaDirection direction;
  final int firstStopIndex;
  final List<int> times;
  final List<int>? stopIndexes;

  Iterable<int> offsetsFor(int stationIndex) sync* {
    if (stopIndexes != null) {
      for (var i = 0; i < stopIndexes!.length; i++) {
        if (stopIndexes![i] == stationIndex) yield 3 * i;
      }
    } else {
      final offset = offsetFor(stationIndex);
      if (offset != null) yield offset;
    }
  }

  int? offsetFor(int stationIndex) {
    final delta = stationIndex - firstStopIndex;
    final offset = 3 * (direction == MitaDirection.meguro ? -delta : delta);
    return offset >= 0 && offset < times.length ? offset : null;
  }
}
