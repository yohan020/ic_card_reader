part of 'stamp_book_page.dart';

typedef _LineGain = ({StampLine line, int before, int after});

Future<bool> _collectAndShowResult(
  BuildContext context,
  StationStampSession session,
  Set<String> candidates,
) async {
  final fresh = candidates.difference(session.collected);
  final before = {
    for (final line in stampBookLines) line: session.countFor(line),
  };
  if (session.collect(fresh) == 0) return false;
  final stamps = [for (final id in fresh) ?_stationsById[id]];
  final gains = <_LineGain>[
    for (final entry in before.entries)
      if (session.countFor(entry.key) > entry.value)
        (
          line: entry.key,
          before: entry.value,
          after: session.countFor(entry.key),
        ),
  ];
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0x990f2828),
    builder: (_) => _CollectionResult(stations: stamps, gains: gains),
  );
  return true;
}

class _CollectionResult extends StatelessWidget {
  const _CollectionResult({required this.stations, required this.gains});
  final List<StampStation> stations;
  final List<_LineGain> gains;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    final count = stations.length;
    final reduce = MediaQuery.disableAnimationsOf(context);
    void close() => Navigator.of(context).pop();
    return Dialog(
      key: const ValueKey('stamp-collection-result'),
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(34, 34, 34, 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: Semantics(
                              header: true,
                              child: Text(
                                localized(
                                  context,
                                  '새 도장 $count개를 모았어요!',
                                  count == 1
                                      ? '1 new stamp!'
                                      : '$count new stamps!',
                                  '新しいスタンプを$count個集めました！',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: c.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: CloseButton(onPressed: close),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final large =
                              MediaQuery.textScalerOf(context).scale(1) > 1.5;
                          final columns =
                              count == 1 || large || box.maxWidth < 220
                              ? 1
                              : count == 2
                              ? 2
                              : 3;
                          final gap = columns == 2 ? 18.0 : 10.0;
                          final width = math.min(
                            count == 1 ? 148.0 : 124.0,
                            (box.maxWidth - gap * (columns - 1)) / columns,
                          );
                          return Wrap(
                            alignment: WrapAlignment.center,
                            spacing: gap,
                            runSpacing: 14,
                            children: [
                              for (final (i, station) in stations.indexed)
                                SizedBox(
                                  width: width,
                                  child: _StampedPrint(
                                    station: station,
                                    index: i,
                                    reduce: reduce,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final gain in gains)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 16,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 2,
                          children: [
                            Text(
                              localized(
                                context,
                                stampBookLineKorean(gain.line),
                                stampBookLineEnglish(gain.line),
                                gain.line.japanese,
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: c.muted, fontSize: 14),
                            ),
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              alignment: WrapAlignment.center,
                              children: [
                                Text(
                                  '${gain.before} / ${gain.line.stations.length}',
                                  style: TextStyle(
                                    color: c.muted,
                                    fontSize: 14,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: c.muted,
                                ),
                                Text(
                                  '${gain.after} / ${gain.line.stations.length}',
                                  style: TextStyle(
                                    color: c.teal,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('stamp-result-confirm'),
                  onPressed: close,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    localized(context, '확인', 'Done', '確認'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StampedPrint extends StatelessWidget {
  const _StampedPrint({
    required this.station,
    required this.index,
    required this.reduce,
  });
  final StampStation station;
  final int index;
  final bool reduce;
  @override
  Widget build(BuildContext context) {
    final seal = StampBookSeal.station(
      key: ValueKey('stamp-result-${station.id}'),
      station: station,
      collected: true,
      tilt: 0,
    );
    if (reduce) return seal;
    // Stagger the first impressions, keeping long scans under a second.
    final delay = 140 + math.min(index, 4) * 120;
    const strike = 300;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: delay + strike),
      curve: Interval(delay / (delay + strike), 1),
      child: seal,
      builder: (context, t, child) {
        final press = Curves.easeOutBack.transform(t);
        return Opacity(
          opacity: math.min(1.0, t * 3),
          child: Transform.translate(
            offset: Offset(0, -16 * (1 - press)),
            child: Transform.scale(scale: 1 + .3 * (1 - press), child: child),
          ),
        );
      },
    );
  }
}
