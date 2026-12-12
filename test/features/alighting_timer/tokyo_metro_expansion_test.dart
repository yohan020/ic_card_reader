import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/mita_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/protected_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/metro_alert_station_names.g.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  group(
    'Metro private-source verification',
    _registerTests,
    skip:
        !File(
          'tool/.cache/alighting_timer/hanzomon/TokyoMetro-Train-GTFS.zip',
        ).existsSync()
        ? 'Requires locally authorized GTFS source; never publish it with tests.'
        : false,
  );
}

void _registerTests() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late List<MitaTimetable> tables;
  late List<dynamic> models;
  late String raw;
  late MitaTimetable hanzomon;
  setUpAll(() {
    final process = Process.runSync('python', [
      '-X',
      'utf8',
      'tool/build_tokyo_metro_models.py',
    ], stdoutEncoding: utf8);
    expect(process.exitCode, 0);
    raw = process.stdout as String;
    models = jsonDecode(raw) as List;
    tables = [
      for (final row in models) MitaTimetable.fromJson(jsonEncode(row)),
    ];
    final h = Process.runSync('python', [
      '-X',
      'utf8',
      'tool/build_hanzomon_model.py',
    ], stdoutEncoding: utf8);
    expect(h.exitCode, 0);
    hanzomon = MitaTimetable.fromJson(h.stdout as String);
  });
  tearDown(
    () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
      ProtectedTimetableRepository.channel,
      null,
    ),
  );
  const counts = {
    'Ginza': (19, 1346),
    'Marunouchi': (28, 1567),
    'Hibiya': (22, 1023),
    'Tozai': (23, 1007),
    'Chiyoda': (20, 1189),
    'Yurakucho': (24, 843),
    'Namboku': (19, 744),
    'Fukutoshin': (16, 993),
  };
  for (final entry in counts.entries) {
    test(
      '${entry.key}: all trains, exact stop indexes, weekdays/weekends and 24h',
      () {
        final t = tables.singleWhere(
          (t) => t.route == 'TokyoMetro.${entry.key}',
        );
        final row = models.singleWhere((r) => r['route'] == t.route) as Map;
        expect(t.stations.length, entry.value.$1);
        expect((row['trips'] as List).length, entry.value.$2);
        expect(
          t.stations.every((s) => metroAlertStationNames.containsKey(s.code)),
          isTrue,
        );
        for (final service in ['0', '1']) {
          for (final direction in [0, 1]) {
            final trips = (row['trips'] as List).cast<List>().where(
              (r) => r[1] == service && r[2] == direction,
            );
            expect(trips, isNotEmpty);
            final trip = trips.firstWhere(
              (r) => (r[6] as List).length >= 2 && (r[5] as List)[1] < 1440,
            );
            final positions = (trip[6] as List).cast<int>(),
                times = (trip[5] as List).cast<int>();
            final date = service == '0' ? 20261210 : 20261212;
            final start = DateTime.utc(2026, 12, date % 100, -9);
            final dep = start.add(Duration(minutes: times[1]));
            final result = t.search(
              fromCode: t.stations[positions.first].code,
              toCode: t.stations[positions.last].code,
              notBefore: dep,
              limit: 1000,
            );
            final found = result.journeys.where(
              (j) => j.tripId == trip[0] && j.serviceDateJst == date,
            );
            expect(
              found,
              hasLength(1),
              reason: '${t.route} $service $direction',
            );
            expect(
              found.single.arrivalUtc,
              start.add(Duration(minutes: times[times.length - 3])),
            );
            final arrivalBy = t.search(
              fromCode: t.stations[positions.first].code,
              toCode: t.stations[positions.last].code,
              notBefore: found.single.arrivalUtc,
              arriveBy: true,
              limit: 1000,
            );
            expect(arrivalBy.journeys.any((j) => j.tripId == trip[0]), isTrue);
          }
        }
        expect(
          t
              .search(
                fromCode: t.stations.first.code,
                toCode: t.stations.last.code,
                notBefore: DateTime.utc(2026, 12, 29),
              )
              .status,
          MitaSearchStatus.unverifiedDate,
        );
        final candidates = (row['trips'] as List).cast<List>().where(
          (r) => (r[5] as List)[1] >= 1440 && (r[6] as List).length >= 2,
        );
        if (candidates.isNotEmpty) {
          final trip = candidates.first,
              positions = (candidates.first[6] as List).cast<int>(),
              times = (candidates.first[5] as List).cast<int>();
          final serviceDate = trip[1] == '0' ? 20261210 : 20261212;
          final dep = DateTime.utc(
            2026,
            12,
            serviceDate % 100,
            -9,
          ).add(Duration(minutes: times[1]));
          final result = t.search(
            fromCode: t.stations[positions.first].code,
            toCode: t.stations[positions.last].code,
            notBefore: dep,
            limit: 1000,
          );
          expect(
            result.journeys.any(
              (j) => j.tripId == trip[0] && j.serviceDateJst == serviceDate,
            ),
            isTrue,
          );
        }
      },
    );
  }
  test(
    'branch and rapid matching uses actual stop sequences, no manufactured transfer',
    () {
      final m = tables.singleWhere((t) => t.route == 'TokyoMetro.Marunouchi');
      final network = ToeiAlertTimetables([m]);
      final now = DateTime.utc(2026, 12, 9, 23);
      final branch = network.search(
        fromCode: metroAlertCanonicalCodes['TM-Mb05']!,
        toCode: metroAlertCanonicalCodes['TM-M25']!,
        notBefore: now,
      );
      expect(branch.journeys, isNotEmpty);
      expect(
        network
            .search(
              fromCode: metroAlertCanonicalCodes['TM-Mb05']!,
              toCode: metroAlertCanonicalCodes['TM-M01']!,
              notBefore: now,
            )
            .journeys,
        isEmpty,
      );
      for (final slug in ['Tozai', 'Fukutoshin']) {
        final row =
            models.singleWhere((r) => r['route'] == 'TokyoMetro.$slug') as Map;
        final t = tables.singleWhere((t) => t.route == row['route']);
        final trip = (row['trips'] as List).cast<List>().firstWhere((r) {
          final p = (r[6] as List).cast<int>();
          return p.length >= 3 &&
              p.last - p.first > p.length - 1 &&
              (r[5] as List)[1] < 1440;
        });
        final p = (trip[6] as List).cast<int>(),
            times = (trip[5] as List).cast<int>();
        final skipped = List.generate(
          p.last - p.first + 1,
          (i) => p.first + i,
        ).firstWhere((i) => !p.contains(i));
        final serviceDay = trip[1] == '0' ? 10 : 12;
        final dep = DateTime.utc(
          2026,
          12,
          serviceDay,
          -9,
        ).add(Duration(minutes: times[1]));
        expect(
          t
              .search(
                fromCode: t.stations[p.first].code,
                toCode: t.stations[skipped].code,
                notBefore: dep,
                limit: 1000,
              )
              .journeys
              .any((j) => j.tripId == trip[0]),
          isFalse,
        );
        expect(
          t
              .search(
                fromCode: t.stations[skipped].code,
                toCode: t.stations[p.last].code,
                notBefore: dep,
                limit: 1000,
              )
              .journeys
              .any((j) => j.tripId == trip[0]),
          isFalse,
        );
      }
    },
  );
  test(
    'native Metro loads only requested lines, shares cache and rejects wrong routes',
    () async {
      var calls = 0;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ProtectedTimetableRepository.channel,
        (call) async {
          expect(call.arguments, isNull);
          calls++;
          final row = models.singleWhere(
            (r) =>
                'metro_${(r['route'] as String).split('.').last.toLowerCase()}' ==
                call.method,
          );
          return jsonEncode(row);
        },
      );
      final repo = ProtectedMetroTimetablesRepository();
      expect(calls, 0);
      expect(
        repo.loadRoute('TokyoMetro.Ginza'),
        same(repo.loadRoute('TokyoMetro.Ginza')),
      );
      expect(
        (await repo.loadRoute('TokyoMetro.Ginza')).route,
        'TokyoMetro.Ginza',
      );
      expect(calls, 1);
      expect(repo.load(), same(repo.load()));
      expect((await repo.load()).length, 8);
      expect(calls, 8);
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ProtectedTimetableRepository.channel,
        (_) async => jsonEncode(models.first),
      );
      await expectLater(
        ProtectedMetroTimetablesRepository().loadRoute('TokyoMetro.Hibiya'),
        throwsFormatException,
      );
    },
  );
  test(
    'Metro shared stations merge with existing Toei/Hanzomon without transfers',
    () async {
      final network = ToeiAlertTimetables([
        await MitaTimetableRepository().load(),
        hanzomon,
        ...tables,
      ]);
      final shibuya = metroAlertCanonicalCodes['TM-G01']!;
      expect(
        network.stationLines(shibuya).map((l) => l.route),
        containsAll([
          'TokyoMetro.Ginza',
          'TokyoMetro.Fukutoshin',
          'TokyoMetro.Hanzomon',
        ]),
      );
      final meguro = network.station('I-01');
      expect(meguro.japanese, '目黒');
      expect(
        network.stationLines('I-01').map((l) => l.route),
        contains('TokyoMetro.Namboku'),
      );
      expect(network.destinationsFrom(shibuya), isNot(contains('I-27')));
    },
  );
  for (final locale in ['ko', 'en', 'ja']) {
    testWidgets(
      'Metro search $locale selects branch and representative new names',
      (tester) async {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MitaTimerPage.alarmChannel,
          (_) async => {'reservations': []},
        );
        addTearDown(
          () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
            MitaTimerPage.alarmChannel,
            null,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MitaTimerPage(
              stationNameDisplayMode: switch (locale) {
                'ko' => StationNameDisplayMode.korean,
                'en' => StationNameDisplayMode.english,
                _ => StationNameDisplayMode.japanese,
              },
              loadTimetables: () async => tables,
              now: () => DateTime.utc(2026, 12, 9, 23),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mita-from')));
        await tester.pumpAndSettle();
        final names = metroAlertStationNames['TM-Mb05']!;
        final name = switch (locale) {
          'ko' => names.$1,
          'en' => names.$2,
          _ => '方南町',
        };
        await tester.enterText(
          find.byKey(const ValueKey('timer-station-query')),
          name,
        );
        await tester.pumpAndSettle();
        expect(find.text(name), findsWidgets);
        await tester.tap(find.text(name).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mita-to')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
