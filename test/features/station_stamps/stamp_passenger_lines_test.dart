import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../../../tool/station_stamp_archive/catalog.dart';

void main() {
  StampLine service(String id) =>
      stampLines.singleWhere((line) => line.id == id);
  Set<String> ids(Iterable<StampLine> lines) =>
      lines.expand((l) => l.stations).map((s) => s.id).toSet();

  test('every legacy eligible station and operator survives exactly', () {
    expect(ids(stampLines), ids(rawStampLines));
    expect(rawStampLines, hasLength(369));
    expect(stampLines.map((l) => l.id).toSet(), hasLength(stampLines.length));
    expect(stampLines.map((l) => l.operator).toSet(), hasLength(79));
    for (final line in stampLines) {
      expect(line.stations, isNotEmpty);
      expect(
        line.stations.map((s) => s.id).toSet(),
        hasLength(line.stations.length),
      );
      final sources = rawStampLines.where(
        (raw) => line.sourceLineIds.contains(raw.id),
      );
      for (final raw in sources) {
        expect(raw.operator, line.operator);
      }
    }
    if (const bool.fromEnvironment('STAMP_PASSENGER_REPORT')) {
      File('.dart_tool/stamp-passenger-result.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'lines': stampLines.length,
          'stations': ids(stampLines).length,
          'services': stampLines
              .where((l) => l.id.startsWith('service:'))
              .map(
                (l) => {
                  'id': l.id,
                  'name': l.japanese,
                  'ko': l.korean,
                  'en': l.english,
                  'operator': l.operator,
                  'sources': l.sourceLineIds,
                  'partial': l.partial,
                  'stations': l.stations.map((s) => s.japanese).toList(),
                },
              )
              .toList(),
        }),
      );
    }
  });

  test('Saikyo is one real passenger stop set, not four Akabane stops', () {
    final line = service('service:jr-east:saikyo');
    expect(line.korean, '사이쿄선');
    expect(
      line.stations.map((s) => s.japanese),
      containsAll([
        '大崎',
        '恵比寿',
        '渋谷',
        '新宿',
        '池袋',
        '板橋',
        '十条',
        '赤羽',
        '戸田公園',
        '武蔵浦和',
        '大宮',
      ]),
    );
    expect(line.stations.map((s) => s.japanese), isNot(contains('原宿')));
    expect(line.stations.map((s) => s.japanese), isNot(contains('上野')));
    expect(stampLines.where((l) => l.id == 'N02-e1e8685eb855'), isEmpty);
    expect(yamanoteStampLine.stations, hasLength(30));
    expect(service('yamanote'), same(yamanoteStampLine));
  });

  test(
    'passenger region filters never inherit unrelated trunk-line regions',
    () {
      expect(service('service:jr-east:saikyo').regions, ['kanto']);
      expect(service('service:jr-east:keihin-negishi').regions, ['kanto']);
      expect(service('service:jr-west:biwako').regions, ['kansai']);
      expect(service('service:jr-shikoku:seto').regions, ['shikoku']);
      expect(service('service:jr-east:yamagata').regions, ['tohoku']);
      expect(service('N02-0f638b03bed8').japanese, 'つくばエクスプレス');
      expect(service('N02-0f638b03bed8').guidanceSearchTerms, contains('TX'));
    },
  );

  test(
    'Blue, Meijo, Seishin-Yamate, Marunouchi and Fujikyu are deduplicated',
    () {
      for (final pair in [
        ('service:yokohama:blue', ['N02-ff0abe0c422d', 'N02-83ad98b16f29']),
        ('service:nagoya:meijo', ['N02-94c663d91b6f', 'N02-6c8ebd30c50b']),
        (
          'service:kobe:seishin-yamate',
          ['N02-d06a3d68155f', 'N02-7cd6639d2330', 'N02-a70e9b3dfbe0'],
        ),
        ('service:metro:marunouchi', ['N02-3a36fa456135', 'N02-02bee905eeb5']),
        ('service:fujikyu', ['N02-b86fe76144b2', 'N02-ba9ad16204b4']),
      ]) {
        final original = rawStampLines.where((l) => pair.$2.contains(l.id));
        expect(
          service(pair.$1).stations.map((s) => s.id).toSet(),
          ids(original),
        );
        expect(stampLines.any((l) => pair.$2.contains(l.id)), false);
      }
      expect(stampLines.any((l) => l.japanese == '北神線'), true);
      expect(stampLines.any((l) => l.japanese == '名港線'), true);
    },
  );

  test(
    'regional splits respect official endpoints and do not rename whole trunk',
    () {
      expect(
        service('service:jr-west:kyoto').stations.map((s) => s.japanese),
        containsAll(['京都', '大阪']),
      );
      expect(
        service('service:jr-west:kyoto').stations.map((s) => s.japanese),
        isNot(contains('神戸')),
      );
      expect(
        service('service:jr-west:kobe').stations.map((s) => s.japanese),
        containsAll(['大阪', '神戸', '姫路']),
      );
      expect(
        service('service:tobu:skytree').stations.map((s) => s.japanese),
        isNot(contains('伊勢崎')),
      );
      expect(
        service('service:jr-kyushu:wakamatsu').stations.map((s) => s.japanese),
        containsAll(['若松', '折尾']),
      );
      expect(service('service:jr-kyushu:haruda').partial, true);
      expect(
        service('service:jr-kyushu:haruda').stations.map((s) => s.japanese),
        isNot(contains('直方')),
      );
      expect(
        stampLines.any((l) => l.id == 'service:jr-hokkaido:hanasaki'),
        false,
      );
      expect(stampLines.any((l) => l.id == 'service:jr-shikoku:aiaru'), false);
    },
  );

  test('a legacy fragment is only part of the merged passenger service', () {
    final raw = rawStampLines.singleWhere((l) => l.id == 'N02-e1e8685eb855');
    final merged = ids([service('service:jr-east:saikyo')]);
    final overlap = ids([raw]).intersection(merged);
    expect(overlap, hasLength(4));
    expect(overlap.length, lessThan(merged.length));
  });
}
