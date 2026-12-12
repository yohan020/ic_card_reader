import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';

DateTime _jst(int year, int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(year, month, day, hour - 9, minute);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repository = MitaTimetableRepository();
  late MitaTimetable timetable;

  setUpAll(() async {
    timetable = await repository.load();
  });

  MitaSearchResult search(
    String from,
    String to,
    DateTime time, {
    int limit = 10,
  }) => timetable.search(
    fromCode: from,
    toCode: to,
    notBefore: time,
    limit: limit,
  );

  test('bundled feed loads once and exposes all 27 Mita stop codes', () async {
    expect(repository.load(), same(repository.load()));
    expect(await repository.load(), same(timetable));
    expect(timetable.feedVersion, '20261120');
    expect(timetable.sourceSha256, hasLength(64));
    expect(timetable.stations.map((stop) => stop.code), [
      for (var n = 1; n <= 27; n++) 'I-${n.toString().padLeft(2, '0')}',
    ]);
    expect(timetable.stations.first.japanese, '目黒');
    expect(timetable.stations.last.japanese, '西高島平');
  });

  test('weekday and weekend user samples match scheduled arrival', () {
    final weekday = search(
      'I-04',
      'I-09',
      _jst(2026, 11, 30, 9, 3),
    ).journeys.first;
    expect(weekday.departureUtc, _jst(2026, 11, 30, 9, 3));
    expect(weekday.arrivalUtc, _jst(2026, 11, 30, 9, 11));
    expect(weekday.direction, MitaDirection.nishiTakashimadaira);
    expect(weekday.headsignJapanese, '西高島平');

    final weekend = search(
      'I-27',
      'I-15',
      _jst(2026, 11, 28, 11),
    ).journeys.first;
    expect(weekend.departureUtc, _jst(2026, 11, 28, 11));
    expect(weekend.arrivalUtc, _jst(2026, 11, 28, 11, 22));
    expect(weekend.direction, MitaDirection.meguro);
    expect(weekend.headsignJapanese, '白金高輪');
  });

  test(
    'late departure uses next-day arrival without changing the service day',
    () {
      final trip = search(
        'I-01',
        'I-25',
        _jst(2026, 11, 30, 23, 55),
      ).journeys.single;
      expect(trip.departureUtc, _jst(2026, 11, 30, 23, 55));
      expect(trip.arrivalUtc, _jst(2026, 12, 1, 0, 45));
      expect(trip.serviceDateJst, 20261130);
      expect(trip.headsignJapanese, '高島平');
    },
  );

  test('civil-date search after midnight includes previous service day', () {
    final trip = search('I-26', 'I-27', _jst(2026, 12, 1)).journeys.first;
    expect(trip.departureUtc, _jst(2026, 12, 1, 0, 1));
    expect(trip.arrivalUtc, _jst(2026, 12, 1, 0, 2));
    expect(trip.serviceDateJst, 20261130);
  });

  test('short-turn trains cannot reach a later destination', () {
    final short = search('I-03', 'I-25', _jst(2026, 11, 30, 8, 56)).journeys;
    expect(short.map((trip) => trip.tripId), contains('200883T0'));
    final longer = search('I-03', 'I-27', _jst(2026, 11, 30, 8, 56)).journeys;
    expect(longer, isNotEmpty);
    expect(longer.map((trip) => trip.tripId), isNot(contains('200883T0')));
  });

  test('calendar exception uses weekend trips on a weekday holiday', () {
    final holiday = search('I-27', 'I-15', _jst(2027, 2, 11, 11)).journeys;
    final saturday = search('I-27', 'I-15', _jst(2027, 2, 13, 11)).journeys;
    final weekday = search('I-27', 'I-15', _jst(2027, 2, 12, 11)).journeys;
    expect(holiday, isNotEmpty);
    expect(
      holiday.map((trip) => trip.tripId),
      saturday.map((trip) => trip.tripId),
    );
    expect(
      weekday.map((trip) => trip.tripId),
      isNot(holiday.map((trip) => trip.tripId)),
    );
  });

  test('invalid dates and an ordinary no-result are distinct', () {
    expect(
      search('I-01', 'I-27', _jst(2026, 11, 20)).status,
      MitaSearchStatus.outsideFeed,
    );
    expect(
      search('I-01', 'I-27', _jst(2027, 3, 13)).status,
      MitaSearchStatus.outsideFeed,
    );
    final unverified = search('I-01', 'I-25', _jst(2026, 12, 30, 12));
    expect(unverified.status, MitaSearchStatus.unverifiedDate);
    expect(unverified.journeys, isEmpty);
    final noTrain = search('I-01', 'I-27', _jst(2026, 11, 30, 23, 59));
    expect(noTrain.status, MitaSearchStatus.available);
    expect(noTrain.journeys, isEmpty);
  });

  test('does not return a cross-midnight journey into an unverified date', () {
    final journeys = search(
      'I-01',
      'I-25',
      _jst(2026, 12, 28, 23, 55),
    ).journeys;
    expect(journeys, isEmpty);
  });

  test('rejects invalid and same-stop inputs and returns an ordered limit', () {
    final date = _jst(2026, 11, 30, 9);
    expect(() => search('I-01', 'I-01', date), throwsArgumentError);
    expect(() => search('I-01', 'TY-01', date), throwsArgumentError);
    expect(() => search('I-01', 'I-04', date, limit: 0), throwsArgumentError);
    final journeys = search('I-04', 'I-09', date, limit: 2).journeys;
    expect(journeys.map((trip) => trip.departureUtc), [
      _jst(2026, 11, 30, 9),
      _jst(2026, 11, 30, 9, 3),
    ]);
  });
}
