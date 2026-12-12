part of 'catalog.dart';

/// Reorders existing identities only. Source paths are generated offline, not
/// inferred from name sorting, station-code numbers, or geographic proximity.
StampLine _withStationOrder(StampLine line) {
  // Preserve the established, already ordered const Yamanote line.
  if (line.id == 'yamanote') return line;
  final paths = _stampStationOrder[line.id];
  if (paths == null) {
    throw StateError('Missing station order for ${line.id}');
  }
  final all = {
    for (final s in [...line.stations, ...line.excludedStations]) s.id: s,
  };
  final sections = <List<StampStation>>[
    for (final path in paths) List.unmodifiable(path.map((id) => all[id]!)),
  ];
  final seen = <String>{};
  final ordered = sections
      .expand((s) => s)
      .where((s) => seen.add(s.id))
      .toList();
  if (seen.length != all.length) {
    throw StateError('Incomplete station order for ${line.id}');
  }
  return StampLine(
    id: line.id,
    japanese: line.japanese,
    korean: line.korean,
    english: line.english,
    operator: line.operator,
    operatorKorean: line.operatorKorean,
    operatorEnglish: line.operatorEnglish,
    regions: line.regions,
    stations: List.unmodifiable(ordered.where((s) => s.exclusion == null)),
    excludedStations: List.unmodifiable(
      ordered.where((s) => s.exclusion != null),
    ),
    sourceLineIds: line.sourceLineIds,
    source: line.source,
    partial: line.partial,
    orderVerified: true,
    stationSections: List.unmodifiable(sections),
  );
}
