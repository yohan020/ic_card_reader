/// Match station names and existing identifiers without treating ordinary
/// Korean text as an initial-consonant query.
bool matchesTimerStationSearch(
  String query,
  Iterable<String> names, {
  Iterable<String> codes = const [],
}) {
  String normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[\s-]+'), '');
  const initials = 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';
  final text = normalize(query);
  if (text.isEmpty) return true;
  final initialQuery = text.runes.every(
    (r) => initials.contains(String.fromCharCode(r)),
  );
  if (!initialQuery) {
    return [...names, ...codes].any((name) => normalize(name).contains(text));
  }
  return names.any((name) {
    final extracted = StringBuffer();
    for (final rune in normalize(name).runes) {
      extracted.write(
        rune >= 0xac00 && rune <= 0xd7a3
            ? initials[(rune - 0xac00) ~/ 588]
            : String.fromCharCode(rune),
      );
    }
    return extracted.toString().startsWith(text);
  });
}
