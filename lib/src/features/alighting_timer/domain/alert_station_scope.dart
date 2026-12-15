/// Only register lines with a usable alert timetable. Station IDs must identify
/// the same physical station across lines, not merely share a display name.
class AlertStationScope {
  AlertStationScope(Map<String, Iterable<String>> supportedLines)
    : _lines = {
        for (final entry in supportedLines.entries)
          entry.key: Set<String>.of(entry.value),
      };

  final Map<String, Set<String>> _lines;

  Set<String> get departures => {for (final stops in _lines.values) ...stops};

  Set<String> destinationsFrom(String? departure) => {
    for (final stops in _lines.values)
      if (stops.contains(departure))
        for (final station in stops)
          if (station != departure) station,
  };
}
