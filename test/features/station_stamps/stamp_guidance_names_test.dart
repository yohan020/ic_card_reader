import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import '../../../tool/station_stamp_archive/catalog.dart';

void main() {
  StampLine line(String id) => stampLines.singleWhere((l) => l.id == id);

  test(
    'all presentation relationships are traced, candidates stay excluded',
    () {
      final audit =
          jsonDecode(
                File(
                  'docs/research/station-stamps-2026-11-15/guidance-names.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final records = {
        for (final row in audit['records'] as List)
          row['id'] as String: row as Map<String, dynamic>,
      };
      const additions = {
        'N02-4444e388b71e': ['南海線'],
        'N02-c1b710b7c905': ['多摩モノレール'],
        'N02-450b79021638': ['高浜・横河原線'],
        'N02-c49fda2d22bf': ['高浜・横河原線'],
        'N02-854ec43f83c9': ['横浜線・根岸線'],
        'N02-d025842777bc': ['横浜線・根岸線'],
      };
      expect(stampGuidanceNames, hasLength(88));
      for (final entry in stampGuidanceNames.entries) {
        expect(
          rawStampLines.singleWhere((l) => l.id == entry.key).id,
          entry.key,
        );
        final approved = (records[entry.key]!['guidance'] as List);
        for (final name in entry.value) {
          expect(
            approved.any(
                  (g) =>
                      g['name'] == name.japanese &&
                      g['relation'] == name.relation,
                ) ||
                (additions[entry.key]?.contains(name.japanese) ?? false),
            isTrue,
            reason: '${entry.key}: ${name.japanese}',
          );
          expect(name.korean, isNotEmpty);
          expect(name.english, isNotEmpty);
          expect(
            RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(name.english),
            false,
          );
        }
      }
      expect(stampGuidanceNames.containsKey('N02-425eb8eaa9cd'), true);
      expect(
        stampGuidanceNames.values.expand((v) => v).map((n) => n.japanese),
        isNot(contains('海の中道線')),
      );
      for (final l in stampLines.where((l) => l.operator == '近江鉄道')) {
        expect(l.guidanceNames, isEmpty);
      }
    },
  );

  test('passenger titles replace legal fragments without scope suffixes', () {
    expect(
      line('service:jr-east:saikyo').guidanceTitle(englishMode: false),
      '사이쿄선',
    );
    expect(
      line('service:jr-east:saikyo').guidanceTitle(englishMode: true),
      'Saikyo Line',
    );
    final tobu = line('N02-c283c681a534');
    expect(tobu.guidanceTitle(englishMode: false), tobu.korean);
    expect(tobu.guidanceContext(englishMode: false), isEmpty);
    final tokaido = line('service:jr-west:kyoto');
    expect(tokaido.guidanceTitle(englishMode: true), tokaido.english);
    expect(tokaido.guidanceContext(englishMode: true), isEmpty);
    expect(
      line('N02-a4b9174e60bc').guidanceTitle(englishMode: false),
      contains('JR 유메사키선'),
    );
    expect(yamanoteStampLine.guidanceTitle(englishMode: false), '야마노테선');
  });

  test('guidance metadata does not change target identity or order', () {
    expect(rawStampLines, hasLength(369));
    final before = {
      for (final l in stampLines) l.id: l.stations.map((s) => s.id).toList(),
    };
    for (final l in stampLines) {
      l.guidanceTitle(englishMode: true);
      l.guidanceContext(englishMode: false);
      expect(l.stations.map((s) => s.id).toList(), before[l.id]);
    }
  });
}
