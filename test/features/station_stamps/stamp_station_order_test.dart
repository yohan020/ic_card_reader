import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../../../tool/station_stamp_archive/catalog.dart';

void main() {
  StampLine service(String id) => stampLines.singleWhere((l) => l.id == id);
  String normalized(String n) => n.replaceAll('ヶ', 'ケ').replaceAll('塚', '塚');
  List<String> names(Iterable<StampStation> stations) =>
      stations.map((s) => normalized(s.japanese)).toList();

  test(
    'all 382 services have complete connection sections and unchanged IDs',
    () {
      expect(stampLines, hasLength(382));
      expect(stampLines.every((l) => l.orderVerified), true);
      final oldIds = rawStampLines
          .expand((l) => l.stations)
          .map((s) => s.id)
          .toSet();
      expect(oldIds, hasLength(5304));
      expect(
        stampLines.expand((l) => l.stations).map((s) => s.id).toSet(),
        oldIds,
      );
      for (final line in stampLines) {
        final sections = line.orderedStationSections;
        expect(sections, isNotEmpty, reason: line.id);
        expect(sections.every((s) => s.isNotEmpty), true, reason: line.id);
        final flat = sections.expand((s) => s).toList();
        expect(flat.map((s) => s.id).toSet(), {
          ...line.stations.map((s) => s.id),
          ...line.excludedStations.map((s) => s.id),
        }, reason: line.id);
        final seen = <String>{};
        expect(
          flat
              .where((s) => s.exclusion == null && seen.add(s.id))
              .map((s) => s.id),
          line.stations.map((s) => s.id),
          reason: line.id,
        );
      }
    },
  );

  test('Chuo-Sobu Local follows all 39 stations from Mitaka to Chiba', () {
    expect(
      names(service('service:jr-east:chuo-sobu-local').stations),
      '三鷹 吉祥寺 西荻窪 荻窪 阿佐ケ谷 高円寺 中野 東中野 大久保 新宿 代々木 千駄ケ谷 信濃町 四ツ谷 市ケ谷 飯田橋 水道橋 御茶ノ水 秋葉原 浅草橋 両国 錦糸町 亀戸 平井 新小岩 小岩 市川 本八幡 下総中山 西船橋 船橋 東船橋 津田沼 幕張本郷 幕張 新検見川 稲毛 西千葉 千葉'
          .split(' '),
    );
  });

  test('switchbacks do not become branches or reorder adjacent stops', () {
    for (final spec in [
      ('小田急電鉄', '江ノ島線', ['藤沢本町', '藤沢', '本鵠沼']),
      ('小田急箱根', '箱根登山電車', ['塔ノ沢', '大平台', '宮ノ下']),
      ('東武鉄道', '東武アーバンパークライン', ['豊四季', '柏', '新柏']),
    ]) {
      final line = stampLines.singleWhere(
        (l) => l.operator == spec.$1 && l.japanese == spec.$2,
      );
      expect(line.orderedStationSections, hasLength(1));
      final stops = names(line.stations);
      final i = stops.indexOf(spec.$3.first);
      expect(stops.sublist(i, i + 3), spec.$3);
    }
    final fuji = service('service:fujikyu');
    expect(fuji.orderedStationSections, hasLength(1));
    final stops = names(fuji.stations);
    final i = stops.indexOf('月江寺');
    expect(stops.sublist(i), ['月江寺', '富士山', '富士急ハイランド', '河口湖']);
  });

  test('Marunouchi and Skytree branches attach at their actual junctions', () {
    final metro = service('service:metro:marunouchi');
    expect(metro.orderedStationSections, hasLength(2));
    expect(names(metro.orderedStationSections[0]).first, '池袋');
    expect(names(metro.orderedStationSections[0]).last, '荻窪');
    expect(names(metro.orderedStationSections[1]), [
      '中野坂上',
      '中野新橋',
      '中野富士見町',
      '方南町',
    ]);
    final tobu = service('service:tobu:skytree');
    expect(names(tobu.orderedStationSections[0]).take(3), [
      '浅草',
      'とうきょうスカイツリー',
      '曳舟',
    ]);
    expect(names(tobu.orderedStationSections[1]), ['押上', '曳舟']);
    expect(
      tobu.stations.map((s) => s.id).toSet(),
      hasLength(tobu.stations.length),
    );
  });

  test(
    'loops retain connection order without duplicate collection targets',
    () {
      final meijo = service('service:nagoya:meijo');
      expect(meijo.stations, hasLength(28));
      final path = meijo.orderedStationSections.single;
      expect(path.first.id, path.last.id);
      expect(path, hasLength(29));
      final oedo = stampLines.singleWhere((l) => l.japanese == '大江戸線');
      final stops = names(oedo.orderedStationSections.single);
      expect(stops.first, '光が丘');
      expect(stops.last, '都庁前');
      final i = stops.indexOf('都庁前');
      expect(stops.sublist(i - 1, i + 2), ['西新宿五丁目', '都庁前', '新宿']);
      expect(oedo.stations, hasLength(38));
    },
  );

  test('partial Yosan retains excluded stops in physical order', () {
    final line = stampLines.singleWhere(
      (l) => l.operator == '四国旅客鉄道' && l.japanese == '予讃線',
    );
    final original = rawStampLines.singleWhere((l) => l.id == line.id);
    expect(
      line.stations.every((s) => original.stations.any((t) => t.id == s.id)),
      true,
    );
    final main = line.orderedStationSections.first;
    expect(names(main).take(5), ['宇多津', '丸亀', '讃岐塩屋', '多度津', '海岸寺']);
    expect(main.singleWhere((s) => s.japanese == '松山').exclusion, isNotNull);
    expect(names(line.orderedStationSections[1]).take(3), [
      '向井原',
      '高野川',
      '伊予上灘',
    ]);
  });

  test(
    'committed source manifest matches every app section, not just counts',
    () {
      final data =
          jsonDecode(
                File(
                  'docs/research/station-stamps-2026-11-16-order/order.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      for (final entry in data['lines'] as List) {
        final row = entry as Map<String, dynamic>;
        expect(
          service(row['id'] as String).orderedStationSections
              .map((p) => p.map((s) => s.id).toList())
              .toList(),
          (row['paths'] as List)
              .map((p) => (p as List).map((s) => s['id']).toList())
              .toList(),
          reason: row['id'] as String,
        );
      }
    },
  );

  test(
    'export current membership for order validation, never raw card history',
    () {
      expect(stampLines, hasLength(382));
      if (!const bool.fromEnvironment('STAMP_ORDER_EXPORT')) return;
      Map<String, dynamic> line(StampLine l) => {
        'id': l.id,
        'operator': l.operator,
        'name': l.japanese,
        'sourceIds': l.sourceLineIds,
        'stations': [
          for (final s in l.stations) {'id': s.id, 'name': s.japanese},
        ],
        'excluded': [
          for (final s in l.excludedStations)
            {'id': s.id, 'name': s.japanese, 'reason': s.exclusion},
        ],
      };
      File(
        '.dart_tool/stamp-station-order-source/catalog.json',
      ).writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'raw': rawStampLines.map(line).toList(),
          'passenger': stampLines.map(line).toList(),
        }),
      );
    },
  );
}
