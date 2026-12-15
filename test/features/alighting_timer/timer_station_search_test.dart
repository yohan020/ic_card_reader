import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/timer_station_search.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_station_readings.dart';
import 'package:ic_card_reader/src/features/alighting_timer/data/alighting_timetable_loader.dart';

void main() {
  test('every supported station has an explicit Japanese reading', () {
    final stations = AlightingTimetableLoader.bundled().catalog.stations;
    for (final station in stations) {
      expect(
        alightingStationReadings.containsKey(station.japanese),
        isTrue,
        reason: '${station.code}: ${station.japanese}',
      );
      expect(
        alightingStationReadings[station.japanese],
        matches(RegExp(r'^[ぁ-ゖー]+$')),
      );
    }
  });
  test(
    'Japanese browse order follows readings instead of kanji or English',
    () {
      final names = ['三田', '大手町', '浅草', '青山一丁目', '赤坂', '飯田橋'];
      names.sort(
        (a, b) =>
            alightingStationReading(a).compareTo(alightingStationReading(b)),
      );
      expect(names, ['青山一丁目', '赤坂', '浅草', '飯田橋', '大手町', '三田']);
      expect(alightingStationReading('銀座'), startsWith('きん'));
      expect(alightingStationReading('地下鉄成増'), startsWith('ちかてつ'));
    },
  );
  test(
    'Korean initial queries match names only and full text remains literal',
    () {
      for (final entry in [
        ('ㅅㄱㅁ', '스가모'),
        ('ㅎㅋㅌ', '하카타'),
        ('ㄴㄱㅇ', '나고야'),
        ('ㅌㅈ', '텐진'),
      ]) {
        expect(matchesTimerStationSearch(entry.$1, [entry.$2]), isTrue);
      }
      expect(matchesTimerStationSearch('ㅅ', ['스가모']), isTrue);
      expect(matchesTimerStationSearch('ㅅ', ['나고야']), isFalse);
      expect(matchesTimerStationSearch('스', ['신스가모']), isTrue);
      expect(matchesTimerStationSearch('스', ['시바코엔']), isFalse);
      expect(matchesTimerStationSearch('ㅅ가', ['스가모']), isFalse);
      expect(matchesTimerStationSearch('ㄴㄱㅇ', ['미타'], codes: ['ㄴㄱㅇ']), isFalse);
    },
  );
  test(
    'existing aliases, codes, case, separators, empty and no-match are retained',
    () {
      const names = ['스가모', 'Sugamo', '巣鴨'];
      for (final q in ['스가', 'SUGA', 'su ga-mo', '巣', 'I01', 'I-01', '']) {
        expect(matchesTimerStationSearch(q, names, codes: ['I-01']), isTrue);
      }
      expect(matchesTimerStationSearch('없는역', names), isFalse);
    },
  );
}
