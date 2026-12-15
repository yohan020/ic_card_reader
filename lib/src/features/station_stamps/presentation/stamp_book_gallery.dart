part of 'stamp_book_page.dart';

final _stationsById = {
  for (final station in stampBookStations) station.id: station,
};

Iterable<StampStation> _orderedStamps(StationStampSession session) => session
    .recentlyCollected
    .map((id) => _stationsById[id])
    .whereType<StampStation>();

class _StampGallery extends StatefulWidget {
  const _StampGallery({required this.session});
  final StationStampSession session;
  @override
  State<_StampGallery> createState() => _StampGalleryState();
}

class _StampGalleryState extends State<_StampGallery> {
  String? _region;
  @override
  Widget build(BuildContext context) => Theme(
    data: stampBookTheme(context),
    child: ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final c = StampBookColors(context);
        final all = _orderedStamps(widget.session).toList();
        final regions = all
            .map((station) => stampBookRegionByStationId[station.id])
            .whereType<String>()
            .toSet();
        final selected = regions.length > 1 && regions.contains(_region)
            ? _region
            : null;
        final visible = selected == null
            ? all
            : all
                  .where(
                    (station) =>
                        stampBookRegionByStationId[station.id] == selected,
                  )
                  .toList();
        final n = visible.length;
        return Scaffold(
          key: const ValueKey('stamp-book-gallery'),
          appBar: AppBar(
            title: Text(
              localized(context, '모은 도장', 'Collected stamps', '集めたスタンプ'),
            ),
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (regions.length > 1) ...[
                          _RegionChoices(
                            regions: _bookStampRegions.keys
                                .whereType<String>()
                                .where(regions.contains)
                                .toSet(),
                            selected: selected,
                            onChanged: (region) =>
                                setState(() => _region = region),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              localized(
                                context,
                                '도장 $n개',
                                n == 1 ? '1 stamp' : '$n stamps',
                                'スタンプ$n個',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              localized(
                                context,
                                '최근 수집순',
                                'Newest first',
                                '新着順',
                              ),
                              style: TextStyle(color: c.muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: _CollectedStampRows(stations: visible),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
