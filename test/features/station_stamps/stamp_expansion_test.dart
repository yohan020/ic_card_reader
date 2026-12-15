import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/station_resolver/data/asset_station_database.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_resolution.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import '../../../tool/station_stamp_archive/catalog.dart'
    show stampLines, rawStampLines, archivedStampCodeStations;

import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';

Set<String> archivedCandidates(List<ResolvedStationPair> pairs) {
  final ids = StationStampSession.candidates(pairs);
  for (final pair in pairs) {
    for (final resolution in [pair.boarding, pair.alighting]) {
      final record = resolution.station;
      if (record == null) continue;
      final code = record.code;
      final match =
          archivedStampCodeStations['${code.regionCode}/${code.lineCode}/${code.stationCode}'];
      if (match != null &&
          match.operator == record.operatorName &&
          match.japanese == record.stationName) {
        ids.add(match.id);
      }
    }
  }
  return ids;
}

void main() {
  final reviewedDatabase = AssetStationDatabase.fromCsv(
    File(AssetStationDatabase.assetPath).readAsStringSync(),
    overrideCsv: File(
      AssetStationDatabase.overrideAssetPath,
    ).readAsStringSync(),
  );
  Set<String> targets(int line, int station, {int region = 0}) {
    final result = reviewedDatabase.resolve(
      StationCode(regionCode: region, lineCode: line, stationCode: station),
    );
    return archivedCandidates([
      ResolvedStationPair(boarding: result, alighting: result),
    ]);
  }

  test('reviewed IR eight codes and Ohmi code resolve into stamp targets', () {
    for (final code in [72, 78, 81, 87, 93, 96, 99, 102]) {
      expect(targets(46, code), hasLength(1));
    }
    expect(targets(224, 9, region: 2), hasLength(1));
    expect(stampLines.length, greaterThan(360));
  });

  test('current source name conflicts cannot award new stamp IDs', () {
    for (final pair in [(6, 77), (6, 87), (33, 161), (128, 244)]) {
      expect(targets(pair.$1, pair.$2), isEmpty);
    }
  });

  test('distant same-name stations stay separate using exact route codes', () {
    for (final pair in [
      ((93, 43), (95, 12)),
      ((10, 53), (49, 83)),
      ((10, 142), (99, 25)),
    ]) {
      final a = targets(pair.$1.$1, pair.$1.$2);
      final b = targets(pair.$2.$1, pair.$2.$2);
      expect(a, hasLength(1));
      expect(b, hasLength(1));
      expect(a.intersection(b), isEmpty);
    }
  });

  test('connected Musashi Kosugi JR platforms share one stamp', () {
    expect(targets(24, 8), hasLength(1));
    expect(targets(24, 8), targets(42, 12));
  });

  test('Monorail reviewed old names resolve all eleven current stations', () {
    final line = stampLines.singleWhere((l) => l.operator == '東京モノレール');
    expect(line.stations, hasLength(11));
    expect(line.stations.map((s) => s.japanese), contains('羽田空港第3ターミナル'));
  });

  test(
    'wide catalog has unique targets, source, regions and no Shinkansen',
    () {
      expect(stampLines.length, greaterThan(300));
      expect(stampLines.map((l) => l.id).toSet().length, stampLines.length);
      for (final line in stampLines) {
        expect(line.stations.length, greaterThanOrEqualTo(1));
        expect(line.source, startsWith('https://'));
        expect(line.regions, isNotEmpty);
        expect(line.japanese, isNot(contains('新幹線')));
        expect(
          line.stations.map((s) => s.id).toSet().length,
          line.stations.length,
        );
        expect(
          line.excludedStations.any(
            (s) => line.stations.any((t) => t.id == s.id),
          ),
          false,
        );
        expect(line.stations.every((s) => s.exclusion == null), true);
      }
    },
  );

  test(
    'Yosan target is exactly 15 IC stations, not its 95-station baseline',
    () {
      final line = rawStampLines.singleWhere(
        (l) => l.operator == '四国旅客鉄道' && l.japanese == '予讃線',
      );
      expect(line.partial, true);
      expect(line.stations.length, 15);
      expect(
        line.stations.map((s) => s.japanese),
        containsAll(['高松', '多度津', '詫間', '観音寺']),
      );
      expect(line.stations.map((s) => s.japanese), isNot(contains('松山')));
    },
  );

  test(
    'same operator station counts across lines, other operator does not',
    () {
      final lines = stampLines
          .where((l) => l.stations.any((s) => s.id == 'jr-east:tokyo'))
          .toList();
      expect(lines.length, greaterThan(1));
      final session = StationStampSession()..collect(['jr-east:tokyo']);
      addTearDown(session.dispose);
      for (final line in lines) {
        expect(session.countFor(line), 1);
      }
      for (final line in stampLines.where((l) => l.operator != '東日本旅客鉄道')) {
        expect(session.countFor(line), 0);
      }
    },
  );

  test(
    'every target is reachable through the real resolver, no name-only new awards',
    () {
      final database = AssetStationDatabase.fromCsv(
        File(AssetStationDatabase.assetPath).readAsStringSync(),
        overrideCsv: File(
          AssetStationDatabase.overrideAssetPath,
        ).readAsStringSync(),
      );
      final reached = <String>{};
      final activeReached = <String>{};
      for (final file in [
        AssetStationDatabase.assetPath,
        AssetStationDatabase.overrideAssetPath,
      ]) {
        for (final row in File(file).readAsLinesSync().skip(1)) {
          final fields = row.split(',');
          if (fields.length < 3) continue;
          final r = int.tryParse(fields[0]),
              l = int.tryParse(fields[1]),
              s = int.tryParse(fields[2]);
          if (r == null || l == null || s == null) continue;
          final result = database.resolve(
            StationCode(regionCode: r, lineCode: l, stationCode: s),
          );
          final pair = ResolvedStationPair(boarding: result, alighting: result);
          final archived = archivedCandidates([pair]);
          final active = StationStampSession.candidates([pair]);
          // Airport book only enables the audited access-route codes, even
          // where the national archive uses the same ID for another route.
          const excludedKeiseiCodes = {'0/177/1', '0/179/4', '0/179/5'};
          expect(
            active,
            excludedKeiseiCodes.contains('$r/$l/$s')
                ? isEmpty
                : archived.intersection(stampBookStationIds),
            reason: '$r/$l/$s',
          );
          reached.addAll(archived);
          activeReached.addAll(active);
        }
      }
      final targets = stampLines
          .expand((l) => l.stations)
          .map((s) => s.id)
          .toSet();
      expect(reached, targets);
      expect(activeReached, stampBookStationIds);
      final line = stampLines.firstWhere((l) => l.operator == '東京地下鉄');
      final fake = StationResolution(
        requestedCode: const StationCode(
          regionCode: 99,
          lineCode: 0,
          stationCode: 0,
        ),
        strategy: StationMatchStrategy.exactRegion,
        station: StationRecord(
          code: const StationCode(regionCode: 99, lineCode: 0, stationCode: 0),
          operatorName: line.operator,
          lineName: line.japanese,
          stationName: line.stations.first.japanese,
          source: 'synthetic',
        ),
      );
      expect(
        archivedCandidates([
          ResolvedStationPair(boarding: fake, alighting: fake),
        ]),
        isEmpty,
      );
    },
  );
}
