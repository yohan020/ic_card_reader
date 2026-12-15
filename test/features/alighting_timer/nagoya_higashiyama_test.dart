import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MitaTimetable line;
  late Map<String, dynamic> raw;
  final noon = DateTime.utc(2026, 12, 10, 3);
  setUpAll(() async {
    final json = await rootBundle.loadString(
      MitaTimetableRepository.nagoyaHigashiyamaAssetPath,
    );
    raw = jsonDecode(json) as Map<String, dynamic>;
    line = MitaTimetable.fromJson(json);
  });
  test(
    'reference is a departure, not an estimated arrival; exact lead prohibited',
    () {
      expect(line.usesDepartureReference, true);
      expect(line.usesEstimatedArrivals, false);
      expect(line.allowedLeadSeconds, [90, 120]);
      final trip = line
          .search(fromCode: 'NG-H-01', toCode: 'NG-H-21', notBefore: noon)
          .journeys
          .first;
      expect(trip.departureUtc, DateTime.utc(2026, 12, 10, 3, 4));
      expect(trip.arrivalUtc, DateTime.utc(2026, 12, 10, 3, 42));
      expect(line.canSchedule(trip, leadSeconds: 120, now: noon), true);
      expect(line.canSchedule(trip, leadSeconds: 90, now: noon), true);
      expect(line.canSchedule(trip, leadSeconds: 60, now: noon), false);
      expect(
        line.canSchedule(
          trip,
          leadSeconds: 90,
          now: trip.arrivalUtc.subtract(const Duration(seconds: 90)),
        ),
        false,
      );
      expect(
        line.canSchedule(
          trip,
          leadSeconds: 90,
          now: trip.arrivalUtc.subtract(const Duration(seconds: 91)),
        ),
        true,
      );
      expect(
        line.canSchedule(
          trip,
          leadSeconds: 120,
          now: DateTime.utc(2026, 12, 10, 3, 40),
        ),
        false,
      );
    },
  );
  test(
    'terminals are departures only; station namespaces do not collide',
    () async {
      final all = ToeiAlertTimetables([
        line,
        await MitaTimetableRepository(
          path: MitaTimetableRepository.fukuokaHakozakiAssetPath,
        ).load(),
      ]);
      expect(
        all.stations.where((s) => s.code.startsWith('NG-H-')),
        hasLength(22),
      );
      expect(all.destinationsFrom('NG-H-08'), contains('NG-H-09'));
      for (final code in ['NG-H-01', 'NG-H-22', 'H-07']) {
        expect(all.destinationsFrom('NG-H-08'), isNot(contains(code)));
      }
      expect(all.stationLines('NG-H-08').single.code, 'H-08');
      expect(
        line
            .search(fromCode: 'NG-H-08', toCode: 'NG-H-22', notBefore: noon)
            .journeys,
        isEmpty,
      );
      expect(
        line
            .search(fromCode: 'NG-H-22', toCode: 'NG-H-02', notBefore: noon)
            .journeys,
        isNotEmpty,
      );
    },
  );
  test(
    'rush-hour order alignment preserves both reviewed reference candidates',
    () {
      final start = DateTime.utc(2026, 12, 9, 23);
      final down = line
          .search(fromCode: 'NG-H-08', toCode: 'NG-H-10', notBefore: start)
          .journeys
          .first;
      final up = line
          .search(fromCode: 'NG-H-10', toCode: 'NG-H-08', notBefore: start)
          .journeys
          .first;
      expect(down.departureUtc, start);
      expect(down.arrivalUtc, start.add(const Duration(minutes: 5)));
      expect(up.departureUtc, start.add(const Duration(minutes: 2)));
      expect(up.arrivalUtc, start.add(const Duration(minutes: 7)));
    },
  );
  test(
    'pre-boarding alarm blocked without fabricating arrival or shifting alert',
    () {
      final short = line
          .search(
            fromCode: 'NG-H-01',
            toCode: 'NG-H-02',
            notBefore: DateTime.utc(2026, 12, 9, 20),
          )
          .journeys
          .first;
      expect(
        short.arrivalUtc.difference(short.departureUtc),
        const Duration(minutes: 1),
      );
      expect(
        line.canSchedule(
          short,
          leadSeconds: 120,
          now: DateTime.utc(2026, 12, 9, 20),
        ),
        false,
      );
      expect(
        line.canSchedule(
          short,
          leadSeconds: 90,
          now: DateTime.utc(2026, 12, 9, 20),
        ),
        false,
      );
    },
  );
  test(
    'full source sequence monotonic, no fabricated terminus or long gap',
    () {
      expect(raw['trips'], hasLength(978));
      expect(raw['excludedLongGapCandidates'], 6);
      final names = (raw['stations'] as List).map((r) => r[1]).toList();
      for (final row in raw['trips'] as List) {
        final times = row[5] as List, stops = row[6] as List;
        expect(names[stops.last as int], isNot(row[3]));
        for (var i = 0; i < stops.length; i++) {
          expect(times[3 * i], times[3 * i + 1]);
          expect((times[3 * i + 2] as int) & 8, 8);
          if (i > 0) {
            expect(
              (times[3 * i] as int) - (times[3 * i - 3] as int),
              inInclusiveRange(1, 4),
            );
          }
        }
        expect((times[2] as int) & 2, 0);
        expect((times[times.length - 1] as int) & 1, 0);
      }
    },
  );
  test('holiday/Saturday use H; review and temporary boundaries enforced', () {
    for (final date in [
      DateTime.utc(2026, 12, 12, 3),
      DateTime.utc(2027, 1, 11, 3),
    ]) {
      expect(
        line
            .search(fromCode: 'NG-H-22', toCode: 'NG-H-02', notBefore: date)
            .journeys
            .first
            .tripId,
        startsWith('NGH-H-'),
      );
    }
    expect(
      line
          .search(
            fromCode: 'NG-H-08',
            toCode: 'NG-H-10',
            notBefore: DateTime.utc(2026, 12, 30),
          )
          .status,
      MitaSearchStatus.unverifiedDate,
    );
    expect(
      line
          .search(
            fromCode: 'NG-H-08',
            toCode: 'NG-H-10',
            notBefore: DateTime.utc(2027, 3, 13),
          )
          .status,
      MitaSearchStatus.outsideFeed,
    );
  });
  test(
    'arrive-by filters reference time, including previous service-day midnight',
    () {
      final deadline = DateTime.utc(2026, 12, 10, 3, 42);
      final results = line.search(
        fromCode: 'NG-H-01',
        toCode: 'NG-H-21',
        notBefore: deadline,
        arriveBy: true,
      );
      expect(results.journeys.first.arrivalUtc, deadline);
      final late = line.search(
        fromCode: 'NG-H-09',
        toCode: 'NG-H-21',
        notBefore: DateTime.utc(2026, 12, 9, 15),
      );
      expect(late.journeys, isNotEmpty);
      expect(late.journeys.first.serviceDateJst, 20261209);
    },
  );
  test(
    'cannot mislabel departure reference asset as actual arrival schema',
    () {
      expect(
        () => MitaTimetable.fromJson(
          jsonEncode({...raw, 'arrivalPolicy': 'arrival'}),
        ),
        throwsFormatException,
      );
      expect(
        () => MitaTimetable.fromJson(jsonEncode({...raw, 'schema': 2})),
        throwsFormatException,
      );
    },
  );
}
