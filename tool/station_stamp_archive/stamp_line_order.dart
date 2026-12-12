import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';

part 'stamp_line_order.g.dart';
part 'stamp_operator_order.g.dart';

/// Region priority only applies to All. Within either block, use the same
/// common-year official operator total; it is a proxy, not a popularity score.
int compareStampOperators(String a, String b, {bool tokyoFirst = false}) {
  if (a == b) return 0;
  if (tokyoFirst) {
    final region = (stampTokyoAreaOperators.contains(a) ? 0 : 1).compareTo(
      stampTokyoAreaOperators.contains(b) ? 0 : 1,
    );
    if (region != 0) return region;
  }
  final aTotal = stampOperatorAnnualPassengers[a];
  final bTotal = stampOperatorAnnualPassengers[b];
  if (aTotal != null && bTotal != null) {
    final count = bTotal.compareTo(aTotal);
    if (count != 0) return count;
  } else if (aTotal != null) {
    return -1;
  } else if (bTotal != null) {
    return 1;
  }
  return a.compareTo(b);
}

int compareStampLines(StampLine a, StampLine b) {
  if (a.id == b.id) return 0;
  int priority(StampLine line) {
    var value = stampLinePriorities[line.id] ?? 10000;
    for (final source in line.sourceLineIds) {
      final inherited = stampLinePriorities[source] ?? 10000;
      if (inherited < value) value = inherited;
    }
    // Keep the existing Yamanote entry first even when a merged service uses
    // one of its legal-source sections.
    return line.id == 'yamanote' ? -1 : value;
  }

  final byPriority = priority(a).compareTo(priority(b));
  if (byPriority != 0) return byPriority;
  final byName = a.japanese.compareTo(b.japanese);
  return byName != 0 ? byName : a.id.compareTo(b.id);
}
