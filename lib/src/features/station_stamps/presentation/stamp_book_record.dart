part of 'stamp_book_page.dart';

ValueKey<String> _lineKey(StampLine line) => ValueKey(switch (line.id) {
  'yamanote' => 'stamp-book-yamanote',
  'service:jr-east:chuo-sobu-local' => 'stamp-book-chuo-sobu',
  _ => 'stamp-book-line-${line.id}',
});

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.session,
    required this.line,
    this.takeTutorial,
    this.insideCompany = false,
    super.key,
  });
  final bool Function()? takeTutorial;
  final bool insideCompany;
  final StationStampSession session;
  final StampLine line;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    final count = session.countFor(line), total = line.stations.length;
    final diagram = StampBookDiagramKind.forLine(line);
    final color = diagram == StampBookDiagramKind.jrKansaiAirport
        ? c.jrKansaiRapid
        : diagram.color;
    final name = localized(
      context,
      stampBookLineKorean(line),
      stampBookLineEnglish(line),
      line.japanese,
    );
    return InkWell(
      key: _lineKey(line),
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openBookLine(
        context,
        session,
        line,
        showTutorial: takeTutorial?.call() ?? false,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: insideCompany ? 0 : 14,
          vertical: 13,
        ),
        child: Row(
          children: [
            Container(
              width: 33,
              height: 33,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                count == total ? Icons.check_rounded : Icons.train_outlined,
                size: 19,
                color: Color.lerp(color, c.ink, .56),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, box) {
                      final label = Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                      final progress = Text(
                        '$count / $total',
                        style: TextStyle(
                          fontSize: 13,
                          color: c.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                      if (box.maxWidth <
                          MediaQuery.textScalerOf(context).scale(175)) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [label, progress],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: label),
                          const SizedBox(width: 6),
                          progress,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 7),
                  LinearProgressIndicator(
                    value: count / total,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(5),
                    color: color,
                    backgroundColor: c.ticketStub,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 19, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class _BookRecord extends StatelessWidget {
  const _BookRecord({required this.stations, required this.onViewAll});
  final List<StampStation> stations;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return _Paper(
      padding: EdgeInsets.zero,
      child: CustomPaint(
        painter: _RecordBorder(c.stamp.withValues(alpha: .52)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        localized(
                          context,
                          '최근 모은 도장',
                          'Recent stamps',
                          '最近のスタンプ',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (stations.isNotEmpty)
                      TextButton(
                        key: const ValueKey('stamp-book-all'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: onViewAll,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              localized(context, '전체 보기', 'View all', 'すべて'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 17),
                          ],
                        ),
                      )
                    else
                      const SizedBox(height: 48),
                  ],
                ),
              ),
              if (stations.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                  child: Text(
                    localized(
                      context,
                      '첫 역 스탬프를 모아 여행 수첩을 채워보세요.',
                      'Collect your first station to start your travel book.',
                      '最初の駅を集めて、旅の記録を始めましょう。',
                    ),
                    style: TextStyle(color: c.muted, height: 1.6),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, box) {
                    final columns =
                        box.maxWidth <
                            MediaQuery.textScalerOf(context).scale(210)
                        ? 2
                        : 4;
                    final width = math.min(
                      108.0,
                      (box.maxWidth - 6 * (columns - 1)) / columns,
                    );
                    return SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final (i, station) in stations.indexed)
                            SizedBox(
                              width: width,
                              child: InkWell(
                                key: ValueKey('stamp-preview-${station.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    _showStationPrint(context, station, true),
                                child: StampBookSeal.station(
                                  station: station,
                                  collected: true,
                                  printScale: .9,
                                  tilt: i.isEven ? -.1 : .085,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordBorder extends CustomPainter {
  const _RecordBorder(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(4),
          const Radius.circular(10),
        ),
      );
    final dots = Path();
    for (final edge in border.computeMetrics()) {
      for (double start = 0; start < edge.length; start += 6) {
        dots.addPath(edge.extractPath(start, start + 3), Offset.zero);
      }
    }
    canvas.drawPath(
      dots,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_RecordBorder oldDelegate) => oldDelegate.color != color;
}
