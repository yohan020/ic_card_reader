import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_timetable_loader.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/protected_timetable_repository.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/rinkai_metadata.g.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/mita_timetable.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/toei_alert_timetables.dart';
import 'package:ic_card_reader/src/features/alighting_timer/presentation/mita_timer_page.dart';
import 'package:ic_card_reader/src/features/settings/presentation/timetable_terms_page.dart';
import 'package:ic_card_reader/src/features/station_resolver/domain/station_name_display.dart';

void main() {
  group(
    'Rinkai private-source verification',
    _registerTests,
    skip:
        !File(
          'tool/.cache/alighting_timer/rinkai/TWR-Train-GTFS.zip',
        ).existsSync()
        ? 'Requires locally authorized GTFS source; never publish it with tests.'
        : false,
  );
}

void _registerTests() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late String raw;
  late Map<String, dynamic> model;
  late MitaTimetable table;
  setUpAll(() {
    final process = Process.runSync('python', [
      '-X',
      'utf8',
      'tool/build_rinkai_model.py',
    ], stdoutEncoding: utf8);
    expect(process.exitCode, 0);
    raw = process.stdout as String;
    model = jsonDecode(raw) as Map<String, dynamic>;
    table = MitaTimetable.fromJson(raw);
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      ProtectedTimetableRepository.channel,
      null,
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MitaTimerPage.alarmChannel,
      null,
    );
  });
  test('eight stops, all trains, real range and unchanged lead choices', () {
    expect(
      table.stations.map((s) => s.code),
      List.generate(8, (i) => 'R-0${i + 1}'),
    );
    expect((model['trips'] as List).length, 564);
    expect(table.validThroughJst, 20270312);
    expect(table.allowedLeadSeconds, [10, 20, 30, 60, 120]);
    expect(table.sourceSha256, rinkaiSourceSha256);
    expect(table.feedVersion, rinkaiFeedVersion);
  });
  for (final service in ['0', '1']) {
    for (final direction in [0, 1]) {
      test('exact weekday/holiday and direction $service/$direction', () {
        final trip = (model['trips'] as List).cast<List>().firstWhere(
          (t) => t[1] == service && t[2] == direction,
        );
        final positions = (trip[6] as List).cast<int>(),
            times = (trip[5] as List).cast<int>();
        final base = DateTime.utc(2026, 12, service == '0' ? 10 : 12, -9);
        final result = table.search(
          fromCode: table.stations[positions.first].code,
          toCode: table.stations[positions.last].code,
          notBefore: base.add(Duration(minutes: times[1])),
          limit: 1000,
        );
        final journey = result.journeys.singleWhere((j) => j.tripId == trip[0]);
        expect(journey.departureUtc, base.add(Duration(minutes: times[1])));
        expect(
          journey.arrivalUtc,
          base.add(Duration(minutes: times[times.length - 3])),
        );
        expect(
          table
              .search(
                fromCode: table.stations[positions.first].code,
                toCode: table.stations[positions.last].code,
                notBefore: journey.arrivalUtc,
                arriveBy: true,
                limit: 1000,
              )
              .journeys
              .any((j) => j.tripId == trip[0]),
          isTrue,
        );
      });
    }
  }
  test(
    '24h service-date search; unverified dates and expired feed blocked',
    () {
      final trip = (model['trips'] as List).cast<List>().firstWhere(
        (t) => (t[5] as List)[1] >= 1440,
      );
      final p = (trip[6] as List).cast<int>(),
          times = (trip[5] as List).cast<int>();
      final day = trip[1] == '0' ? 10 : 12,
          base = DateTime.utc(2026, 12, trip[1] == '0' ? 10 : 12, -9);
      final r = table.search(
        fromCode: table.stations[p.first].code,
        toCode: table.stations[p.last].code,
        notBefore: base.add(Duration(minutes: times[1])),
        limit: 1000,
      );
      expect(
        r.journeys.any(
          (j) => j.tripId == trip[0] && j.serviceDateJst == 20261200 + day,
        ),
        isTrue,
      );
      expect(
        table
            .search(
              fromCode: 'R-01',
              toCode: 'R-08',
              notBefore: DateTime.utc(2026, 12, 30),
            )
            .status,
        MitaSearchStatus.unverifiedDate,
      );
      expect(
        table
            .search(
              fromCode: 'R-01',
              toCode: 'R-08',
              notBefore: DateTime.utc(2027, 3, 13),
            )
            .status,
        MitaSearchStatus.outsideFeed,
      );
    },
  );
  test(
    'catalog adds Shin-kiba common station, no JR stations or manufactured transfer',
    () {
      final catalog = AlightingTimetableLoader.bundled().catalog;
      expect(
        catalog.stationLines('TM-Y24').map((l) => l.route),
        containsAll(['TokyoMetro.Yurakucho', 'TWR.Rinkai']),
      );
      expect(catalog.destinationsFrom('R-03'), containsAll(['TM-Y24', 'R-08']));
      expect(catalog.destinationsFrom('R-03'), isNot(contains('I-10')));
      expect(table.stations.map((s) => s.japanese), isNot(contains('池袋')));
      final network = ToeiAlertTimetables([table]);
      expect(
        network
            .search(
              fromCode: 'TM-Y24',
              toCode: 'R-08',
              notBefore: DateTime.utc(2026, 12, 10),
            )
            .journeys,
        isNotEmpty,
      );
    },
  );
  test(
    'protected route cache, arguments absent, wrong route/error retry',
    () async {
      var calls = 0;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ProtectedTimetableRepository.channel,
        (call) async {
          calls++;
          expect(call.method, 'rinkai');
          expect(call.arguments, isNull);
          if (calls == 1) throw PlatformException(code: 'synthetic');
          if (calls == 2) return raw.replaceFirst('TWR.Rinkai', 'Toei.Mita');
          return raw;
        },
      );
      final repo = ProtectedRinkaiTimetableRepository();
      expect(calls, 0);
      await expectLater(repo.load(), throwsA(isA<PlatformException>()));
      await expectLater(repo.load(), throwsFormatException);
      final a = repo.load(), b = repo.load();
      expect(identical(a, b), isTrue);
      expect((await a).route, 'TWR.Rinkai');
      expect(calls, 3);
    },
  );
  for (final locale in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('Rinkai search and booking $locale dark=$dark', (
        tester,
      ) async {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MitaTimerPage.alarmChannel,
          (_) async => {'reservations': []},
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: MitaTimerPage(
              stationNameDisplayMode: switch (locale) {
                'ko' => StationNameDisplayMode.korean,
                'en' => StationNameDisplayMode.english,
                _ => StationNameDisplayMode.japanese,
              },
              loadTimetables: () async => [table],
              now: () => DateTime.utc(2026, 12, 10),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> select(String key, String name, {String? query}) async {
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('timer-station-query')),
            query ?? name,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(name).last);
          await tester.pumpAndSettle();
        }

        final origin = switch (locale) {
          'ko' => '고쿠사이텐지조',
          'en' => 'Kokusai-tenjijo',
          _ => '国際展示場',
        };
        final destination = switch (locale) {
          'ko' => '오사키',
          'en' => 'Osaki',
          _ => '大崎',
        };
        await select(
          'mita-from',
          origin,
          query: locale == 'ko' ? 'ㄱㅋㅅㅇ' : null,
        );
        await select('mita-to', destination);
        final firstTrain = find
            .byWidgetPredicate(
              (w) =>
                  w is ListTile &&
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('train-'),
            )
            .first;
        await tester.ensureVisible(firstTrain);
        await tester.tap(firstTrain);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('lead-30')), findsOneWidget);
        expect(
          find.text(switch (locale) {
            'ko' => '린카이선',
            'en' => 'Rinkai Line',
            _ => 'りんかい線',
          }),
          findsWidgets,
        );
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('Rinkai source terms $locale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TimetableTermsPage(),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byWidgetPredicate(
        (w) =>
            w is SelectableText &&
            (w.data?.contains(rinkaiRetrievedAtJst) ?? false),
      );
      await tester.scrollUntilVisible(
        finder,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(finder, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
