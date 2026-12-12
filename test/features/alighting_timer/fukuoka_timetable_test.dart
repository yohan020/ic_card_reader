import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MitaTimetable airport, hakozaki, nanakuma;
  late ToeiAlertTimetables all;
  final morning = DateTime.utc(2026, 12, 7, 20); // Dec8 05:00 JST.
  setUpAll(() async {
    airport = await MitaTimetableRepository(
      path: MitaTimetableRepository.fukuokaAirportAssetPath,
    ).load();
    hakozaki = await MitaTimetableRepository(
      path: MitaTimetableRepository.fukuokaHakozakiAssetPath,
    ).load();
    nanakuma = await MitaTimetableRepository(
      path: MitaTimetableRepository.fukuokaNanakumaAssetPath,
    ).load();
    all = ToeiAlertTimetables([
      airport,
      hakozaki,
      nanakuma,
      await MitaTimetableRepository().load(),
    ]);
  });
  test(
    'three sources include all Fukuoka stops but no JR or Toei cross-city trip',
    () {
      expect(airport.stations.length, 13);
      expect(
        hakozaki.stations.length,
        15,
      ); // Seven H stops plus shared K section.
      expect(nanakuma.stations.length, 18);
      expect(all.stations.where((s) => s.japanese == '博多'), hasLength(1));
      expect(all.stations.where((s) => s.japanese == '中洲川端'), hasLength(1));
      expect(all.destinationsFrom('K-11'), containsAll(['N-01', 'K-13']));
      expect(all.destinationsFrom('K-13'), isNot(contains('H-07')));
      expect(all.destinationsFrom('K-08'), contains('H-07'));
      expect(all.stationLines('K-09').map((s) => s.code), contains('H-01'));
      expect(all.destinationsFrom('N-01'), isNot(contains('K-13')));
      expect(all.destinationsFrom('I-01'), isNot(contains('K-13')));
      expect(all.stations.any((s) => s.japanese == '筑前前原'), false);
    },
  );
  test(
    'explicit Airport departures retained; Hakata arrival subtracts official 40 seconds',
    () {
      final trip = airport
          .search(fromCode: 'K-13', toCode: 'K-11', notBefore: morning)
          .journeys
          .first;
      expect(trip.departureUtc, DateTime.utc(2026, 12, 7, 20, 43));
      expect(trip.arrivalUtc, DateTime.utc(2026, 12, 7, 20, 47, 20));
      expect(airport.allowedLeadSeconds, [120]);
      expect(airport.canSchedule(trip, leadSeconds: 120, now: morning), true);
      for (final lead in [10, 20, 30, 60]) {
        expect(
          airport.canSchedule(trip, leadSeconds: lead, now: morning),
          false,
        );
      }
      expect(
        airport.canSchedule(trip, leadSeconds: 120, now: trip.arrivalUtc),
        false,
      );
    },
  );
  test('short sections never schedule the 2-minute alert before departure', () {
    final trip = airport
        .search(fromCode: 'K-09', toCode: 'K-10', notBefore: morning)
        .journeys
        .first;
    expect(
      trip.arrivalUtc.difference(trip.departureUtc),
      lessThan(const Duration(minutes: 2)),
    );
    expect(airport.canSchedule(trip, leadSeconds: 120, now: morning), false);
  });
  for (final pair in [
    ('H-07', 'K-01'),
    ('K-01', 'H-07'),
    ('K-13', 'K-01'),
    ('K-01', 'K-13'),
    ('N-01', 'K-11'),
    ('K-11', 'N-01'),
  ]) {
    test(
      'same-train bidirectional service $pair with no invented transfers',
      () {
        final trips = all
            .search(fromCode: pair.$1, toCode: pair.$2, notBefore: morning)
            .journeys;
        expect(trips, isNotEmpty);
        expect(
          trips.every((t) => t.trip.arrivalUtc.isAfter(t.trip.departureUtc)),
          true,
        );
        expect(trips.every((t) => t.timetable.usesEstimatedArrivals), true);
      },
    );
  }
  test(
    'weekday, Saturday, holiday and prior-day late services preserve calendar',
    () {
      for (final day in [8, 12, 13]) {
        final raw = nanakuma.search(
          fromCode: 'N-18',
          toCode: 'N-01',
          notBefore: DateTime.utc(2026, 12, day - 1, 20),
        );
        expect(raw.journeys, isNotEmpty);
        expect(
          raw.journeys.first.tripId,
          startsWith(
            day == 8
                ? 'FN-0'
                : day == 12
                ? 'FN-2'
                : 'FN-4',
          ),
        );
      }
      final late = nanakuma.search(
        fromCode: 'N-18',
        toCode: 'N-01',
        notBefore: DateTime.utc(2026, 12, 8, 15),
      );
      expect(late.journeys, isNotEmpty);
      expect(late.journeys.first.serviceDateJst, 20261208);
      expect(
        late.journeys.first.departureUtc.isBefore(
          DateTime.utc(2026, 12, 8, 16),
        ),
        true,
      );
      expect(
        nanakuma
            .search(
              fromCode: 'N-18',
              toCode: 'N-01',
              notBefore: DateTime.utc(2026, 12, 30),
            )
            .status,
        MitaSearchStatus.unverifiedDate,
      );
      expect(
        nanakuma
            .search(
              fromCode: 'N-18',
              toCode: 'N-01',
              notBefore: DateTime.utc(2027, 3, 13),
            )
            .status,
        MitaSearchStatus.outsideFeed,
      );
    },
  );
  test(
    'arrive-by uses estimated arrival instant and original terminal arrival',
    () {
      final first = nanakuma
          .search(fromCode: 'N-01', toCode: 'N-18', notBefore: morning)
          .journeys
          .first;
      final result = nanakuma.search(
        fromCode: 'N-01',
        toCode: 'N-18',
        notBefore: first.arrivalUtc,
        arriveBy: true,
        earliestDeparture: morning,
      );
      expect(result.journeys.map((t) => t.tripId), contains(first.tripId));
      expect(
        result.journeys.every((t) => !t.arrivalUtc.isAfter(first.arrivalUtc)),
        true,
      );
    },
  );
  test(
    'every raw trip preserves sequence, monotonic seconds and stop flags',
    () async {
      for (final (path, count) in [
        (MitaTimetableRepository.fukuokaAirportAssetPath, 928),
        (MitaTimetableRepository.fukuokaHakozakiAssetPath, 748),
        (MitaTimetableRepository.fukuokaNanakumaAssetPath, 964),
      ]) {
        final data =
            jsonDecode(await rootBundle.loadString(path))
                as Map<String, dynamic>;
        final trips = data['trips'] as List;
        expect(trips, hasLength(count));
        expect(data['timeUnit'], 'seconds');
        for (final row in trips) {
          final times = row[5] as List, stops = row[6] as List;
          expect(times.length, 3 * stops.length);
          for (var i = 0; i < stops.length; i++) {
            expect(times[3 * i], lessThanOrEqualTo(times[3 * i + 1] as int));
            if (i > 0) {
              expect(
                times[3 * i],
                greaterThanOrEqualTo(times[3 * i - 2] as int),
              );
            }
          }
          expect((times[2] as int) & 2, 0);
          expect((times[times.length - 1] as int) & 1, 0);
        }
      }
    },
  );
  test('Toei keeps its original lead-time choices', () async {
    final toei = await MitaTimetableRepository().load();
    expect(toei.usesEstimatedArrivals, false);
    expect(toei.allowedLeadSeconds, [10, 20, 30, 60, 120]);
  });
}
