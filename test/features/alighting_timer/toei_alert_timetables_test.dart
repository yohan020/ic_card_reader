import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ToeiAlertTimetables timetables;
  late MitaTimetable shinjuku;

  setUpAll(() async {
    final mita = await MitaTimetableRepository().load();
    shinjuku = await MitaTimetableRepository(
      path: MitaTimetableRepository.shinjukuAssetPath,
    ).load();
    timetables = ToeiAlertTimetables([mita, shinjuku]);
  });

  test('arrive by sorts latest departures before a deadline', () {
    final deadline = DateTime.utc(2026, 11, 30, 0, 11);
    final earliest = DateTime.utc(2026, 11, 30, 0);
    final expected =
        timetables
            .search(
              fromCode: 'I-04',
              toCode: 'I-09',
              notBefore: earliest,
              limit: 2000,
            )
            .journeys
            .where((j) => !j.trip.arrivalUtc.isAfter(deadline))
            .toList()
          ..sort((a, b) => b.trip.departureUtc.compareTo(a.trip.departureUtc));
    final actual = timetables.search(
      fromCode: 'I-04',
      toCode: 'I-09',
      notBefore: deadline,
      arriveBy: true,
      earliestDeparture: earliest,
      limit: 2000,
    );
    expect(
      actual.journeys.map((j) => j.trip.tripId),
      expected.map((j) => j.trip.tripId),
    );
    expect(actual.journeys.first.trip.arrivalUtc, deadline);
    expect(
      actual.journeys.first.trip.departureUtc,
      DateTime.utc(2026, 11, 30, 0, 3),
    );
  });

  test('arrive by includes prior service day trains crossing midnight', () {
    final deadline = DateTime.utc(2026, 11, 30, 15, 11);
    final result = timetables.search(
      fromCode: 'S-01',
      toCode: 'S-21',
      notBefore: deadline,
      arriveBy: true,
      earliestDeparture: DateTime.utc(2026, 11, 30, 14),
    );
    expect(result.journeys, isNotEmpty);
    expect(
      result.journeys.first.trip.departureUtc.isBefore(
        DateTime.utc(2026, 11, 30, 15),
      ),
      isTrue,
    );
    expect(
      result.journeys.every((j) => !j.trip.arrivalUtc.isAfter(deadline)),
      isTrue,
    );
  });

  test('Jimbocho combines 2 lines without allowing a transfer', () {
    expect(timetables.stations, hasLength(47));
    expect(timetables.stationLines('I-10').map((line) => line.code), [
      'I-10',
      'S-06',
    ]);
    expect(timetables.destinationsFrom('I-10'), hasLength(46));
    expect(timetables.destinationsFrom('I-14'), isNot(contains('S-01')));
    final now = DateTime.utc(2026, 11, 30);
    final mita = timetables.search(
      fromCode: 'I-10',
      toCode: 'I-09',
      notBefore: now,
    );
    final shinjuku = timetables.search(
      fromCode: 'I-10',
      toCode: 'S-01',
      notBefore: now,
    );
    expect(mita.journeys.first.timetable.route, 'Toei.Mita');
    expect(shinjuku.journeys.first.timetable.route, 'Toei.Shinjuku');
    expect(
      timetables
          .search(fromCode: 'S-01', toCode: 'I-09', notBefore: now)
          .journeys,
      isEmpty,
    );
  });

  test('GTFS express serves Jimbocho but skips Shinjuku-sanchome', () {
    final now = DateTime.utc(2026, 11, 30, 8, 37); // 17:37 JST
    final express = shinjuku
        .search(fromCode: 'S-01', toCode: 'S-06', notBefore: now, limit: 50)
        .journeys
        .singleWhere((trip) => trip.tripId == '301724T0');
    expect(express.departureUtc, DateTime.utc(2026, 11, 30, 8, 38));
    expect(express.arrivalUtc, DateTime.utc(2026, 11, 30, 8, 46));
    for (final (from, to) in [('S-01', 'S-02'), ('S-02', 'S-06')]) {
      final result = shinjuku.search(
        fromCode: from,
        toCode: to,
        notBefore: now,
        limit: 50,
      );
      expect(result.journeys, isNotEmpty);
      expect(
        result.journeys.map((trip) => trip.tripId),
        isNot(contains(express.tripId)),
      );
    }
  });

  test(
    'Shinjuku rejects unverified holidays and dates beyond feed validity',
    () {
      MitaSearchStatus status(DateTime date) => shinjuku
          .search(fromCode: 'S-21', toCode: 'S-01', notBefore: date)
          .status;
      expect(status(DateTime.utc(2027, 1, 1)), MitaSearchStatus.unverifiedDate);
      expect(status(DateTime.utc(2027, 3, 13)), MitaSearchStatus.outsideFeed);
    },
  );
}
