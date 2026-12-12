import 'package:flutter_test/flutter_test.dart';
import '../../../tool/station_stamp_archive/catalog.dart';
import '../../../tool/station_stamp_archive/stamp_route_symbol.dart';

void main() {
  String? symbol(String owner, String route) => stampRouteSymbol(
    rawStampLines
        .firstWhere((l) => l.operator == owner && l.japanese == route)
        .id,
  );
  test('verified prefixes use current operator identity and exact route', () {
    expect(stampRouteSymbol('yamanote'), 'JY');
    expect(symbol('京成電鉄', '松戸線'), 'KS');
    expect(symbol('南海電気鉄道', '泉北線'), 'NK');
    expect(symbol('東京モノレール', '東京モノレール羽田空港線'), 'MO');
    expect(symbol('名古屋鉄道', '各務原線'), 'KG');
    expect(symbol('名古屋鉄道', '豊田線'), 'TT');
    expect(symbol('近畿日本鉄道', '長野線'), 'O');
    expect(symbol('近畿日本鉄道', '御所線'), 'P');
    final meijo = rawStampLines.where(
      (l) => l.operator == '名古屋市交通局' && l.japanese == '名城線',
    );
    expect(meijo.length, 2);
    expect(meijo.every((l) => stampRouteSymbol(l.id) == 'M'), isTrue);
    expect(
      stampRouteSymbols.keys.toSet().difference(
        rawStampLines.map((l) => l.id).toSet(),
      ),
      isEmpty,
    );
  });
  test(
    'multi-prefix and unverified routes never receive invented abbreviations',
    () {
      for (final route in ['中央線', '東海道線', '総武線', '常磐線', '東北線']) {
        expect(symbol('東日本旅客鉄道', route), isNull);
      }
      expect(symbol('東武鉄道', '伊勢崎線'), isNull);
      expect(symbol('名古屋鉄道', '三河線'), isNull);
      expect(symbol('名古屋鉄道', '尾西線'), isNull);
      expect(stampRouteSymbol('unknown'), isNull);
    },
  );
}
