import 'package:flutter_test/flutter_test.dart';
import '../../../tool/station_stamp_archive/stamp_line_order.dart';
import '../../../tool/station_stamp_archive/catalog.dart';

void main() {
  List<String> operators({bool tokyoFirst = false}) =>
      stampLines.map((l) => l.operator).toSet().toList()
        ..sort((a, b) => compareStampOperators(a, b, tokyoFirst: tokyoFirst));

  test(
    'all 79 companies reuse reviewed operator totals, not line or stamp counts',
    () {
      expect(
        stampOperatorAnnualPassengers.keys.toSet(),
        stampLines.map((l) => l.operator).toSet(),
      );
      expect(stampOperatorAnnualPassengers, hasLength(79));
      expect(stampOperatorAnnualPassengers['東日本旅客鉄道'], 5697444);
      expect(operators().take(6), [
        '東日本旅客鉄道',
        '東京地下鉄',
        '西日本旅客鉄道',
        '東急電鉄',
        '東京都交通局',
        '大阪市高速電気軌道',
      ]);
    },
  );
  test(
    'All starts with Tokyo-area companies, descending passengers per block',
    () {
      final sorted = operators(tokyoFirst: true);
      expect(sorted.take(4), ['東日本旅客鉄道', '東京地下鉄', '東急電鉄', '東京都交通局']);
      final split = sorted.indexWhere(
        (op) => !stampTokyoAreaOperators.contains(op),
      );
      expect(split, 32);
      expect(sorted.take(split).every(stampTokyoAreaOperators.contains), true);
      expect(sorted.skip(split).any(stampTokyoAreaOperators.contains), false);
      expect(sorted[split], '西日本旅客鉄道');
      for (final block in [
        sorted.take(split).toList(),
        sorted.skip(split).toList(),
      ]) {
        for (var i = 1; i < block.length; i++) {
          expect(
            stampOperatorAnnualPassengers[block[i - 1]]!,
            greaterThanOrEqualTo(stampOperatorAnnualPassengers[block[i]]!),
          );
        }
      }
    },
  );
  test(
    'regional and filtered company orders remain stable and passenger based',
    () {
      for (final region in ['kanto', 'kansai', 'chubu', 'kyushu', 'hokkaido']) {
        final subset = stampLines
            .where((l) => l.regions.contains(region))
            .map((l) => l.operator)
            .toSet()
            .toList();
        final forward = [...subset]..sort(compareStampOperators);
        final reverse = subset.reversed.toList()..sort(compareStampOperators);
        expect(reverse, forward);
      }
      expect(compareStampOperators('東京地下鉄', '東京地下鉄'), 0);
      expect(compareStampOperators('東京地下鉄', 'unreviewed'), lessThan(0));
      expect(compareStampOperators('unreviewed', '東京地下鉄'), greaterThan(0));
      expect(compareStampOperators('unknown-a', 'unknown-b'), lessThan(0));
    },
  );
  test('official priorities place major routes first within companies', () {
    List<StampLine> lines(String op) =>
        stampLines.where((l) => l.operator == op).toList()
          ..sort(compareStampLines);
    expect(lines('東日本旅客鉄道').first.id, 'yamanote');
    expect(lines('大阪市高速電気軌道').first.japanese, '御堂筋線');
    expect(lines('北海道旅客鉄道').first.japanese, '千歳線');
    expect(compareStampLines(yamanoteStampLine, yamanoteStampLine), 0);
    for (final op in stampLines.map((l) => l.operator).toSet()) {
      final a = lines(op);
      final b = a.reversed.toList()..sort(compareStampLines);
      expect(b.map((l) => l.id), a.map((l) => l.id));
    }
  });
}
