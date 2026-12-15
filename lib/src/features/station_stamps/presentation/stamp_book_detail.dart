part of 'stamp_book_page.dart';

enum _BookView { stamps, list, map }

String _lineCountLabel(BuildContext context, int count) => localized(
  context,
  '$count개 노선',
  count == 1 ? '1 line' : '$count lines',
  '$count路線',
);

class _RegionChoices extends StatelessWidget {
  const _RegionChoices({
    required this.regions,
    required this.selected,
    required this.onChanged,
  });
  final Set<String> regions;
  final String? selected;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return LayoutBuilder(
      builder: (context, box) {
        final unit = MediaQuery.textScalerOf(context).scale(
          Localizations.localeOf(context).languageCode == 'en' ? 116 : 90,
        );
        final cols = ((box.maxWidth + 6) / (unit + 6)).floor().clamp(1, 3);
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final choice in [null, ...regions])
              SizedBox(
                width: (box.maxWidth - 6 * (cols - 1)) / cols,
                child: Semantics(
                  selected: choice == selected,
                  child: OutlinedButton(
                    key: ValueKey('stamp-book-region-${choice ?? 'all'}'),
                    style: OutlinedButton.styleFrom(
                      textStyle: Theme.of(context).textTheme.labelLarge,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      side: BorderSide(
                        color: choice == selected ? c.teal : c.ticketOutline,
                      ),
                      backgroundColor: choice == selected
                          ? c.teal
                          : Colors.transparent,
                      foregroundColor: choice == selected ? c.onTeal : c.teal,
                      iconColor: choice == selected ? c.onTeal : c.teal,
                    ),
                    onPressed: () => onChanged(choice),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (choice == selected) ...[
                          const Icon(Icons.check_rounded, size: 17),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            localized(
                              context,
                              choice == null
                                  ? '전체'
                                  : (_bookStampRegions[choice]?.$1 ?? choice),
                              choice == null
                                  ? 'All'
                                  : (_bookStampRegions[choice]?.$2 ?? choice),
                              choice == null
                                  ? 'すべて'
                                  : stampBookRegionJapanese(choice),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LineSummary extends StatelessWidget {
  const _LineSummary({
    required this.line,
    required this.count,
    required this.routeColor,
    this.range,
  });
  final StampLine line;
  final int count;
  final Color routeColor;
  final String? range;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    final total = line.stations.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 15),
      decoration: BoxDecoration(
        color: c.dark ? const Color(0xff263d39) : const Color(0xffe1ebe3),
        border: Border.all(
          color: c.dark ? const Color(0xff39564f) : const Color(0xffd2e0d7),
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.train_outlined, color: c.teal, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  localized(
                    context,
                    stampBookOperatorKorean(line),
                    line.operatorEnglish,
                    stampBookOperatorJapanese(line),
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: c.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (range != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                range!,
                style: TextStyle(color: c.muted, fontSize: 12),
              ),
            ),
          const SizedBox(height: 5),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$count',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: c.ink,
                      ),
                    ),
                    TextSpan(
                      text: localized(
                        context,
                        ' / $total개 역',
                        ' / $total stations',
                        ' / $total駅',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        color: c.teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(count / total * 100).round()}%',
                style: TextStyle(
                  color: c.teal,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: count / total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            color: routeColor,
            backgroundColor: c.teal.withValues(alpha: .19),
          ),
        ],
      ),
    );
  }
}

class _LineTabs extends StatelessWidget {
  const _LineTabs({
    required this.view,
    required this.mapAnchor,
    required this.onSelect,
  });
  final _BookView view;
  final GlobalKey mapAnchor;
  final ValueChanged<_BookView> onSelect;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return Container(
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.all(3),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final vertical = box.maxWidth / scale < 200;
          final icons = vertical || box.maxWidth / scale >= 288;
          Widget tab(_BookView value) {
            final active = view == value;
            final (icon, label) = switch (value) {
              _BookView.stamps => (
                Icons.approval_outlined,
                localized(context, '스탬프', 'Stamps', 'スタンプ'),
              ),
              _BookView.list => (
                Icons.format_list_bulleted_rounded,
                localized(context, '역 목록', 'Stations', '駅一覧'),
              ),
              _BookView.map => (
                Icons.map_outlined,
                localized(context, '노선도', 'Map', '路線図'),
              ),
            };
            return Semantics(
              key: value == _BookView.map ? mapAnchor : null,
              selected: active,
              child: TextButton(
                key: ValueKey('stamp-book-tab-${value.name}'),
                onPressed: () => onSelect(value),
                style: TextButton.styleFrom(
                  backgroundColor: active ? c.teal : Colors.transparent,
                  foregroundColor: active ? c.onTeal : c.ink,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icons) ...[
                      Icon(icon, size: 17),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return vertical
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _BookView.values.map(tab).toList(),
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final value in _BookView.values)
                        Expanded(child: tab(value)),
                    ],
                  ),
                );
        },
      ),
    );
  }
}

class _StampLegend extends StatelessWidget {
  const _StampLegend({this.remaining});
  final int? remaining;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 6,
      spacing: 8,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final acquired in [true, false])
              Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    acquired
                        ? Icons.check_circle_outline_rounded
                        : Icons.circle_outlined,
                    size: 14,
                    color: acquired ? c.teal : c.muted,
                  ),
                  Text(
                    localized(
                      context,
                      acquired ? '수집 완료' : '미수집',
                      acquired ? 'Collected' : 'Not collected',
                      acquired ? '収集済み' : '未収集',
                    ),
                    style: TextStyle(color: c.muted, fontSize: 12),
                  ),
                ],
              ),
          ],
        ),
        if (remaining != null)
          Text(
            localized(
              context,
              '남은 역 $remaining개',
              '$remaining left',
              '残り$remaining駅',
            ),
            style: TextStyle(color: c.muted, fontSize: 13),
          ),
      ],
    );
  }
}

void _showStationPrint(
  BuildContext context,
  StampStation station,
  bool collected,
) {
  final c = StampBookColors(context);
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: c.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CloseButton(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: StampBookSeal.station(
                  station: station,
                  collected: collected,
                  tilt: 0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                localized(
                  context,
                  collected ? '수집 완료' : '미수집',
                  collected ? 'Collected' : 'Not collected',
                  collected ? '収集済み' : '未収集',
                ),
                style: TextStyle(
                  color: collected ? c.teal : c.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
