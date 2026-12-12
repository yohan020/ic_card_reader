import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MitaTimetable asakusa, oedo;
  late ToeiAlertTimetables all;
  final morning = DateTime.utc(2026, 11, 30, 0);
  setUpAll(() async {
    asakusa = await MitaTimetableRepository(
      path: MitaTimetableRepository.asakusaAssetPath,
    ).load();
    oedo = await MitaTimetableRepository(
      path: MitaTimetableRepository.oedoAssetPath,
    ).load();
    all = ToeiAlertTimetables([
      await MitaTimetableRepository().load(),
      await MitaTimetableRepository(
        path: MitaTimetableRepository.shinjukuAssetPath,
      ).load(),
      asakusa,
      oedo,
    ]);
  });
  test('new official assets contain complete Toei-only station sets', () {
    expect(asakusa.stations.length, 20);
    expect(oedo.stations.length, 38);
    expect(asakusa.feedVersion, '20261208');
    expect(oedo.feedVersion, '20261208');
    expect(asakusa.stations.first.japanese, '西馬込');
    expect(asakusa.stations.last.japanese, '押上');
    expect(oedo.stations.last.japanese, '光が丘');
    expect(all.stations.where((s) => s.japanese == '三田'), hasLength(1));
    expect(all.stations.where((s) => s.japanese == '大門'), hasLength(1));
    expect(all.stations.where((s) => s.japanese == '新宿'), hasLength(1));
  });
  test(
    'shared departures expose direct lines but never transfer-only journeys',
    () {
      expect(
        all.stationLines('I-04').map((s) => s.route),
        containsAll(['Toei.Mita', 'Toei.Asakusa']),
      );
      expect(all.destinationsFrom('I-04'), contains('A-20'));
      expect(all.destinationsFrom('I-05'), isNot(contains('A-20')));
      expect(
        all
            .search(fromCode: 'I-05', toCode: 'A-20', notBefore: morning)
            .journeys,
        isEmpty,
      );
      expect(
        all
            .search(fromCode: 'I-04', toCode: 'A-20', notBefore: morning)
            .journeys,
        isNotEmpty,
      );
      expect(
        all.destinationsFrom('A-20'),
        isNot(contains('Keisei.NaritaAirport')),
      );
    },
  );
  for (final pair in [
    ('E-38', 'E-01'),
    ('E-01', 'E-38'),
    ('E-28', 'E-01'),
    ('E-01', 'E-28'),
    ('E-27', 'E-02'),
  ]) {
    test('Oedo actual trip order works across loop and branch $pair', () {
      final found = oedo.search(
        fromCode: pair.$1,
        toCode: pair.$2,
        notBefore: morning,
      );
      expect(found.journeys, isNotEmpty);
      expect(
        found.journeys.every((t) => t.arrivalUtc.isAfter(t.departureUtc)),
        isTrue,
      );
    });
  }
  test(
    'Oedo repeated Tochomae yields both legitimate departures on same trip',
    () async {
      final data =
          jsonDecode(
                await rootBundle.loadString(
                  MitaTimetableRepository.oedoAssetPath,
                ),
              )
              as Map<String, dynamic>;
      final trip = (data['trips'] as List).firstWhere(
        (t) => t[0] == '400501B0',
      );
      data['trips'] = [trip];
      final single = MitaTimetable.fromJson(jsonEncode(data));
      final result = single.search(
        fromCode: 'E-28',
        toCode: 'E-38',
        notBefore: DateTime.utc(2026, 11, 29, 15),
      );
      expect(result.journeys, hasLength(2));
      expect(
        result.journeys.first.departureUtc,
        DateTime.utc(2026, 11, 29, 20, 8),
      );
      expect(
        result.journeys.last.departureUtc.isAfter(
          result.journeys.first.departureUtc,
        ),
        isTrue,
      );
      expect(result.journeys.map((t) => t.arrivalUtc).toSet(), hasLength(1));
    },
  );
  test(
    'Asakusa airport express never permits boarding at a skipped stop',
    () async {
      final data =
          jsonDecode(
                await rootBundle.loadString(
                  MitaTimetableRepository.asakusaAssetPath,
                ),
              )
              as Map<String, dynamic>;
      final trip = (data['trips'] as List).firstWhere(
        (t) => (t[5] as List).contains(0),
      );
      final indexes = (trip[6] as List).cast<int>();
      final times = (trip[5] as List).cast<int>();
      final skipped = List.generate(
        indexes.length,
        (i) => i,
      ).firstWhere((i) => times[i * 3 + 2] == 0);
      final usable = List.generate(
        indexes.length,
        (i) => i,
      ).lastWhere((i) => times[i * 3 + 2] & 2 != 0);
      data['trips'] = [trip];
      final single = MitaTimetable.fromJson(jsonEncode(data));
      final date = trip[1] == '0'
          ? DateTime.utc(2026, 11, 29, 15)
          : DateTime.utc(2026, 11, 28, 15);
      expect(
        single
            .search(
              fromCode: single.stations[indexes[skipped]].code,
              toCode: single.stations[indexes[usable]].code,
              notBefore: date,
            )
            .journeys,
        isEmpty,
      );
    },
  );
  test('new lines retain arrival-deadline search and validity safeguards', () {
    for (final line in [asakusa, oedo]) {
      final from = line.stations.first.code, to = line.stations.last.code;
      final trip = line
          .search(fromCode: from, toCode: to, notBefore: morning)
          .journeys
          .first;
      final arrived = line.search(
        fromCode: from,
        toCode: to,
        notBefore: trip.arrivalUtc,
        arriveBy: true,
        earliestDeparture: morning,
      );
      expect(arrived.journeys.map((j) => j.tripId), contains(trip.tripId));
      expect(
        line
            .search(fromCode: from, toCode: to, notBefore: DateTime.utc(2028))
            .status,
        MitaSearchStatus.outsideFeed,
      );
      expect(
        line
            .search(
              fromCode: from,
              toCode: to,
              notBefore: DateTime.utc(2026, 12, 30),
            )
            .status,
        MitaSearchStatus.unverifiedDate,
      );
    }
  });
}
