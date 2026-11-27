import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/localization/app_strings.dart';
import '../../pass_comparison/presentation/pass_name_scope.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../domain/station_stamp_session.dart';
import '../domain/stamp_book_catalog.dart';
import 'stamp_book_style.dart';
import 'stamp_book_coach.dart';
import 'stamp_book_station_picker.dart';
import 'yamanote_stamp_map.dart';
import 'stamp_book_seal.dart';
export 'stamp_book_seal.dart' show StampBookSeal;
export 'stamp_book_home_card.dart' show StampBookHomeCard;

/// Curated illustrated book, available from Home.
class StampBookPage extends StatefulWidget {
  const StampBookPage({
    required this.session,
    required this.candidates,
    required this.hasScan,
    this.enableTutorial = false,
    this.previewTutorial = false,
    super.key,
  });
  final StationStampSession session;
  final Set<String> candidates;
  final bool hasScan;
  final bool enableTutorial;
  final bool previewTutorial;

  @override
  State<StampBookPage> createState() => _StampBookPageState();
}

class _StampBookPageState extends State<StampBookPage> {
  static const _tutorialSeenKey = 'stamp_book_tutorial_seen_v1';
  final _collectAnchor = GlobalKey();
  final _browseAnchor = GlobalKey();
  StampBookCoachStep? _coachStep;
  bool _collectionExpanded = false;
  final _expandedStampRegions = <String?>{};
  StationStampSession get session => widget.session;
  Set<String> get candidates => widget.candidates;
  // The developer preview exercises the guided flow without importing a scan.
  bool get hasScan => !widget.previewTutorial && widget.hasScan;

  @override
  void initState() {
    super.initState();
    if (!session.ready && !session.loadFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) session.restore();
      });
    }
    if (widget.previewTutorial) {
      _coachStep = StampBookCoachStep.collect;
    } else if (widget.enableTutorial) {
      _maybeStartTutorial();
    }
  }

  Future<void> _maybeStartTutorial() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted || preferences.getBool(_tutorialSeenKey) == true) return;
      setState(() => _coachStep = StampBookCoachStep.collect);
      await preferences.setBool(_tutorialSeenKey, true);
    } on Exception {
      // A preferences failure must not prevent using the book.
    }
  }

  void _nextCoachStep() =>
      setState(() => _coachStep = StampBookCoachStep.browse);

  void _openBrowse(BuildContext context) {
    final inTutorial = _coachStep == StampBookCoachStep.browse;
    if (inTutorial) setState(() => _coachStep = null);
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            StampBookBrowsePage(session: session, continueTutorial: inTutorial),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: stampBookTheme(context),
    child: Builder(
      builder: (context) => ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final c = StampBookColors(context);
          final collected = session.collected;
          final count = stampBookCollectedCount(session);
          final collectedLines = stampBookLines
              .where((line) => session.countFor(line) > 0)
              .toList();
          final fresh = candidates
              .intersection(stampBookStationIds)
              .difference(collected);
          final stampsByRegion = <String?, List<StampStation>>{};
          for (final station in stampBookStations) {
            if (!collected.contains(station.id)) continue;
            final region = stampBookRegionByStationId[station.id];
            final bucket = _bookStampRegions.containsKey(region)
                ? region
                : null;
            (stampsByRegion[bucket] ??= []).add(station);
          }
          final header = <Widget>[
            _Paper(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Align(
                        key: const ValueKey('stamp-summary-collected'),
                        alignment: Alignment.centerLeft,
                        child: _metric(
                          context,
                          localized(
                            context,
                            '모은 역',
                            'Collected stations',
                            '集めた駅',
                          ),
                          session.ready ? '$count' : '—',
                        ),
                      ),
                    ),
                    VerticalDivider(
                      key: const ValueKey('stamp-summary-divider'),
                      width: 32,
                      thickness: 1,
                      indent: 4,
                      endIndent: 4,
                      color: c.line,
                    ),
                    Expanded(
                      child: Align(
                        key: const ValueKey('stamp-summary-completed'),
                        alignment: Alignment.centerLeft,
                        child: _metric(
                          context,
                          localized(
                            context,
                            '완료 노선',
                            'Completed lines',
                            '達成した路線',
                          ),
                          session.ready
                              ? '${stampBookCompletedCount(session)}'
                              : '—',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: _collectAnchor,
              child: FilledButton.icon(
                key: const ValueKey('stamp-book-collect'),
                onPressed: !hasScan || !session.ready || fresh.isEmpty
                    ? null
                    : () {
                        final added = session.collect(fresh);
                        if (_coachStep == StampBookCoachStep.collect) {
                          _nextCoachStep();
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              localized(
                                context,
                                '$added개 역을 새롭게 수집했어요.',
                                '$added new stations collected.',
                                '新たに$added駅を集めました。',
                              ),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.add_task_rounded, size: 20),
                label: Text(
                  localized(
                    context,
                    '현재 스캔에서 수집',
                    'Collect from current scan',
                    '今回の読み取りから集める',
                  ),
                ),
              ),
            ),
            if (!hasScan || (session.ready && fresh.isEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  localized(
                    context,
                    !hasScan ? '홈에서 IC카드를 먼저 스캔해 주세요.' : '새롭게 수집할 수첩의 역이 없어요.',
                    !hasScan
                        ? 'Scan your IC card on Home first.'
                        : 'No new stations for this book in this scan.',
                    !hasScan
                        ? 'まずホームでICカードを読み取ってください。'
                        : '今回の読み取りには新たに集められる駅がありません。',
                  ),
                  style: TextStyle(fontSize: 12, color: c.muted, height: 1.5),
                ),
              ),
            _CollectionStatus(session: session),
            const SizedBox(height: 16),
            _BookDisclosureHeading(
              key: const ValueKey('stamp-book-collection-toggle'),
              title: localized(
                context,
                '수집 중인 노선',
                'Your line collection',
                '収集中の路線',
              ),
              expanded: _collectionExpanded,
              onTap: () =>
                  setState(() => _collectionExpanded = !_collectionExpanded),
            ),
            if (_collectionExpanded)
              for (final line in collectedLines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _BookLineCard(session: session, line: line),
                ),
            if (_collectionExpanded && session.ready && collectedLines.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  localized(
                    context,
                    '아직 수집한 노선이 없어요.',
                    'No lines collected yet.',
                    'まだ駅を集めた路線はありません。',
                  ),
                  style: TextStyle(color: c.muted, fontSize: 14),
                ),
              ),
            const SizedBox(height: 12),
            _Paper(
              key: _browseAnchor,
              padding: EdgeInsets.zero,
              color: c.ticketStub,
              child: InkWell(
                key: const ValueKey('stamp-book-browse'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openBrowse(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localized(
                                context,
                                '전체 노선 둘러보기',
                                'Browse all lines',
                                'すべての路線を探す',
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              localized(
                                context,
                                '지역·회사별로 노선을 찾아보세요.',
                                'Find lines by region and operator.',
                                '地域・事業者別に路線を探せます。',
                              ),
                              style: TextStyle(fontSize: 12, color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right_rounded, color: c.teal),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                localized(
                  context,
                  '수첩에 등록된 노선의 역을 수집할 수 있어요.',
                  'Collect stations on the lines included in this book.',
                  'スタンプ帳に掲載されている路線の駅を集めましょう。',
                ),
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
            ),
            _heading(
              context,
              localized(context, '수집한 스탬프', 'Collected stamps', '集めたスタンプ'),
            ),
            if (stampsByRegion.isEmpty)
              _Paper(
                child: Text(
                  localized(
                    context,
                    '첫 역 스탬프를 모아 여행 수첩을 채워보세요.',
                    'Collect your first station to start your travel book.',
                    '最初の駅を集めて、旅の記録を始めましょう。',
                  ),
                  style: TextStyle(color: c.muted, height: 1.6),
                ),
              ),
          ];
          final page = Scaffold(
            key: const ValueKey('stamp-book-page'),
            appBar: AppBar(
              title: Text(
                localized(context, '역 스탬프', 'Station stamps', '駅スタンプ'),
              ),
              actions: [
                _help(
                  context,
                  onReplay: widget.enableTutorial
                      ? () => setState(
                          () => _coachStep = StampBookCoachStep.collect,
                        )
                      : null,
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: CustomScrollView(
                scrollCacheExtent: _coachStep == null
                    ? null
                    : const ScrollCacheExtent.pixels(800),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverList.list(children: header),
                        for (final MapEntry(key: region, value: names)
                            in _bookStampRegions.entries)
                          if (stampsByRegion[region] case final stamps?)
                            SliverMainAxisGroup(
                              key: ValueKey(region),
                              slivers: [
                                SliverPadding(
                                  padding: EdgeInsets.only(
                                    bottom:
                                        _expandedStampRegions.contains(region)
                                        ? 0
                                        : 8,
                                  ),
                                  sliver: SliverToBoxAdapter(
                                    child: _BookStampRegionHeading(
                                      key: ValueKey(
                                        'stamp-book-region-${region ?? 'other'}',
                                      ),
                                      title: localized(
                                        context,
                                        names.$1,
                                        names.$2,
                                        stampBookRegionJapanese(region),
                                      ),
                                      count: localized(
                                        context,
                                        '${stamps.length}개',
                                        stamps.length == 1
                                            ? '1 stamp'
                                            : '${stamps.length} stamps',
                                        '${stamps.length}個',
                                      ),
                                      expanded: _expandedStampRegions.contains(
                                        region,
                                      ),
                                      onTap: () => setState(() {
                                        if (!_expandedStampRegions.remove(
                                          region,
                                        )) {
                                          _expandedStampRegions.add(region);
                                        }
                                      }),
                                    ),
                                  ),
                                ),
                                if (_expandedStampRegions.contains(region))
                                  SliverPadding(
                                    padding: const EdgeInsets.only(
                                      top: 14,
                                      bottom: 16,
                                    ),
                                    sliver: _CollectedStampRows(
                                      stations: stamps,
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
          );
          return StampBookCoach(
            step: _coachStep,
            anchor: _coachStep == StampBookCoachStep.browse
                ? _browseAnchor
                : _collectAnchor,
            onSkip: () => setState(() => _coachStep = null),
            onAction: _coachStep == StampBookCoachStep.browse
                ? () => _openBrowse(context)
                : _nextCoachStep,
            hasScan: hasScan,
            child: page,
          );
        },
      ),
    ),
  );
}

const _bookStampRegions = <String?, (String, String)>{
  'hokkaido': ('홋카이도', 'Hokkaido'),
  'tohoku': ('도호쿠', 'Tohoku'),
  'kanto': ('간토', 'Kanto'),
  'chubu': ('주부', 'Chubu'),
  'kansai': ('간사이', 'Kansai'),
  'chugoku': ('주고쿠', 'Chugoku'),
  'shikoku': ('시코쿠', 'Shikoku'),
  'kyushu': ('규슈', 'Kyushu'),
  'okinawa': ('오키나와', 'Okinawa'),
  null: ('지역 미분류', 'Unassigned region'),
};

/// Lay out only nearby rows so a large collection doesn't build every seal
/// when the user first opens the book.
class _CollectedStampRows extends StatelessWidget {
  const _CollectedStampRows({required this.stations});
  final List<StampStation> stations;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      const columnGap = 8.0;
      const rowGap = 16.0;
      final width = constraints.crossAxisExtent;
      final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;
      final sealWidth = largeText
          ? math.min(180.0, width)
          : math.max(0.0, (width - columnGap * 3) / 4);
      final columns = largeText
          ? math.max(1, ((width + columnGap) / (sealWidth + columnGap)).floor())
          : 4;
      return SliverList.builder(
        itemCount: (stations.length + columns - 1) ~/ columns,
        itemBuilder: (context, row) {
          final start = row * columns;
          final end = math.min(start + columns, stations.length);
          return Padding(
            padding: EdgeInsets.only(
              bottom: end == stations.length ? 0 : rowGap,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: columnGap,
              children: [
                for (var index = start; index < end; index++)
                  SizedBox(
                    width: sealWidth,
                    child: StampBookSeal.station(
                      key: ValueKey(
                        'stamp-book-collected-${stations[index].id}',
                      ),
                      station: stations[index],
                      collected: true,
                    ),
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Browse only the released illustrated book lines.
class StampBookBrowsePage extends StatefulWidget {
  const StampBookBrowsePage({
    required this.session,
    this.continueTutorial = false,
    super.key,
  });
  final StationStampSession session;
  final bool continueTutorial;

  @override
  State<StampBookBrowsePage> createState() => _StampBookBrowsePageState();
}

class _StampBookBrowsePageState extends State<StampBookBrowsePage> {
  final _search = TextEditingController();
  final _companyAnchor = GlobalKey();
  final _exampleAnchor = GlobalKey();
  final _expandedOperators = <String>{};
  String? _selectedRegion;
  late bool _continueTutorial = widget.continueTutorial;

  void _skipTutorial() => setState(() => _continueTutorial = false);

  void _toggleCompany(String operator) => setState(() {
    if (!_expandedOperators.remove(operator)) _expandedOperators.add(operator);
  });

  bool _takeTutorial() {
    if (!_continueTutorial) return false;
    _skipTutorial();
    return true;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(StampLine line) {
    final query = _search.text.trim().toLowerCase().replaceAll(
      RegExp(r'[\s·・\-()]'),
      '',
    );
    if (query.isEmpty) return true;
    return [
      line.japanese,
      line.korean,
      line.english,
      stampBookLineKorean(line),
      stampBookLineEnglish(line),
      line.operator,
      line.operatorKorean,
      line.operatorEnglish,
      for (final s in line.stations) ...[
        s.japanese,
        s.korean,
        stampBookStationKorean(s),
        s.english,
        ?midosujiBookStationAliases[s.id],
      ],
    ].any(
      (name) => name
          .toLowerCase()
          .replaceAll(RegExp(r'[\s·・\-()]'), '')
          .contains(query),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: stampBookTheme(context),
    child: Builder(
      builder: (context) {
        final c = StampBookColors(context);
        final region = _selectedRegion;
        final availableRegions = stampBookLines
            .expand((line) => line.regions)
            .toSet();
        final matches = stampBookLines
            .where(
              (line) =>
                  (region == null || line.regions.contains(region)) &&
                  _matches(line),
            )
            .toList();
        final companies = <String, List<StampLine>>{};
        for (final line in matches) {
          (companies[line.operator] ??= []).add(line);
        }
        final jrEast = yamanoteStampLine.operator;
        final expanded = _expandedOperators.contains(jrEast);
        final coachCompany =
            _continueTutorial && !expanded && companies.containsKey(jrEast);
        final coachExample =
            _continueTutorial &&
            expanded &&
            matches.any((line) => line.id == yamanoteStampLine.id);
        final page = Scaffold(
          key: const ValueKey('stamp-book-browse-page'),
          appBar: AppBar(
            title: Text(localized(context, '노선 둘러보기', 'Browse lines', '路線を探す')),
            actions: [_help(context)],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              scrollCacheExtent: coachCompany || coachExample
                  ? const ScrollCacheExtent.pixels(500)
                  : null,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                TextField(
                  key: const ValueKey('stamp-book-search'),
                  controller: _search,
                  style: const TextStyle(fontSize: 14),
                  onChanged: (query) => setState(() {
                    if (query.trim().isNotEmpty) {
                      _expandedOperators.addAll(
                        stampBookLines
                            .where(_matches)
                            .map((line) => line.operator),
                      );
                    }
                  }),
                  decoration: InputDecoration(
                    labelText: localized(
                      context,
                      '노선·회사·역 이름 검색',
                      'Search lines, operators, stations',
                      '路線・事業者・駅を検索',
                    ),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: localized(
                              context,
                              '검색어 지우기',
                              'Clear search',
                              '検索をクリア',
                            ),
                            onPressed: () => setState(_search.clear),
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: c.paper,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.line),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final choice in [null, ...availableRegions])
                      ChoiceChip(
                        key: ValueKey('stamp-book-region-${choice ?? 'all'}'),
                        label: Text(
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
                        ),
                        selected: region == choice,
                        onSelected: (_) =>
                            setState(() => _selectedRegion = choice),
                        selectedColor: c.teal,
                        backgroundColor: c.background,
                        checkmarkColor: c.onTeal,
                        labelStyle: TextStyle(
                          color: region == choice ? c.onTeal : c.ink,
                        ),
                        side: BorderSide(color: c.ticketOutline),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                  ],
                ),
                _heading(
                  context,
                  localized(context, '회사별 노선', 'Lines by operator', '事業者別の路線'),
                ),
                for (final MapEntry(key: operator, value: lines)
                    in companies.entries) ...[
                  KeyedSubtree(
                    key: operator == jrEast
                        ? _companyAnchor
                        : ValueKey('stamp-book-operator-$operator'),
                    child: _BookDisclosureHeading(
                      key: ValueKey(
                        operator == jrEast
                            ? 'stamp-book-company-toggle'
                            : 'stamp-book-company-$operator',
                      ),
                      title: localized(
                        context,
                        stampBookOperatorKorean(lines.first),
                        lines.first.operatorEnglish,
                        stampBookOperatorJapanese(lines.first),
                      ),
                      expanded: _expandedOperators.contains(operator),
                      onTap: () => _toggleCompany(operator),
                    ),
                  ),
                  if (_expandedOperators.contains(operator))
                    ListenableBuilder(
                      listenable: widget.session,
                      builder: (context, _) => Column(
                        children: [
                          for (final line in lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _BookLineCard(
                                key: line.id == yamanoteStampLine.id
                                    ? _exampleAnchor
                                    : null,
                                session: widget.session,
                                line: line,
                                showOperator: false,
                                takeTutorial: line.id == yamanoteStampLine.id
                                    ? _takeTutorial
                                    : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                if (companies.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      localized(
                        context,
                        '검색 결과가 없어요.',
                        'No matching lines.',
                        '該当する路線がありません。',
                      ),
                      style: TextStyle(color: c.muted, fontSize: 14),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  localized(
                    context,
                    '같은 운영사의 공통역은 도장과 수집 기록을 공유해요.',
                    'Lines from the same operator share stamps and collection records for common stations.',
                    '同じ事業者の路線では、共通する駅のスタンプと収集記録を共有します。',
                  ),
                  style: TextStyle(color: c.muted, fontSize: 12, height: 1.6),
                ),
              ],
            ),
          ),
        );
        return StampBookCoach(
          step: coachCompany
              ? StampBookCoachStep.operator
              : coachExample
              ? StampBookCoachStep.exampleLine
              : null,
          anchor: coachExample ? _exampleAnchor : _companyAnchor,
          onSkip: _skipTutorial,
          onAction: coachExample
              ? () => _openBookLine(
                  context,
                  widget.session,
                  yamanoteStampLine,
                  showTutorial: _takeTutorial(),
                )
              : () => _toggleCompany(yamanoteStampLine.operator),
          hasScan: false,
          child: page,
        );
      },
    ),
  );
}

class _BookStampRegionHeading extends StatelessWidget {
  const _BookStampRegionHeading({
    required this.title,
    required this.count,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final String title;
  final String count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    final tint = c.stamp;
    final surface = expanded
        ? Color.alphaBlend(tint.withValues(alpha: .10), c.paper)
        : c.paper;
    // A slightly deeper ink preserves contrast over the expanded badge.
    final countInk = c.dark ? tint : Color.lerp(tint, c.ink, .16)!;
    return Semantics(
      expanded: expanded,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          backgroundColor: surface,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          minimumSize: const Size(48, 48),
          visualDensity: VisualDensity.standard,
          side: BorderSide(
            color: expanded
                ? Color.alphaBlend(tint.withValues(alpha: .30), c.line)
                : c.line,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Color.alphaBlend(tint.withValues(alpha: .075), surface),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                child: Text(
                  count,
                  style: TextStyle(
                    color: countInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A text-only disclosure, without the large company card surface.
class _BookDisclosureHeading extends StatelessWidget {
  const _BookDisclosureHeading({
    required this.title,
    required this.expanded,
    required this.onTap,
    super.key,
  });
  final String title;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: expanded,
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: StampBookColors(context).ink,
        padding: const EdgeInsets.symmetric(vertical: 12),
        minimumSize: const Size(48, 48),
        alignment: Alignment.centerLeft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Icon(
              expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 22,
            ),
          ),
        ],
      ),
    ),
  );
}

class _BookLineCard extends StatelessWidget {
  const _BookLineCard({
    required this.session,
    required this.line,
    this.showOperator = true,
    this.takeTutorial,
    super.key,
  });
  final StationStampSession session;
  final StampLine line;
  final bool showOperator;
  final bool Function()? takeTutorial;

  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    final count = session.countFor(line), total = line.stations.length;
    return _Paper(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: ValueKey(switch (line.id) {
          'yamanote' => 'stamp-book-yamanote',
          'service:jr-east:chuo-sobu-local' => 'stamp-book-chuo-sobu',
          _ => 'stamp-book-line-${line.id}',
        }),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openBookLine(
          context,
          session,
          line,
          showTutorial: takeTutorial?.call() ?? false,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      localized(
                        context,
                        stampBookLineKorean(line),
                        stampBookLineEnglish(line),
                        line.japanese,
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: c.teal),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (showOperator)
                    Text(
                      localized(
                        context,
                        stampBookOperatorKorean(line),
                        line.operatorEnglish,
                        stampBookOperatorJapanese(line),
                      ),
                      style: TextStyle(color: c.muted, fontSize: 12),
                    ),
                  Text(
                    '$count / $total',
                    style: TextStyle(color: c.muted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              _bar(context, count / total),
            ],
          ),
        ),
      ),
    );
  }
}

void _openBookLine(
  BuildContext context,
  StationStampSession session,
  StampLine line, {
  required bool showTutorial,
}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => line.id == yamanoteStampLine.id
          ? YamanoteStampBookLinePage(
              session: session,
              showTutorial: showTutorial,
            )
          : StampBookLinePage(
              session: session,
              line: line,
              showTutorial: showTutorial,
            ),
    ),
  );
}

class YamanoteStampBookLinePage extends StampBookLinePage {
  const YamanoteStampBookLinePage({
    required super.session,
    super.showTutorial,
    super.key,
  }) : super(line: yamanoteStampLine);
}

class StampBookLinePage extends StatefulWidget {
  const StampBookLinePage({
    required this.session,
    required this.line,
    this.showTutorial = false,
    super.key,
  });
  final StationStampSession session;
  final StampLine line;
  final bool showTutorial;
  @override
  State<StampBookLinePage> createState() => _StampBookLinePageState();
}

class _StampBookLinePageState extends State<StampBookLinePage> {
  final _mapAnchor = GlobalKey();
  late bool _showTutorial = widget.showTutorial;
  bool _map = false;
  bool _stationList = true;
  int _selected = 0;
  int _mapRevision = 0;
  bool _fitWholeRoute = true;
  final _transform = TransformationController();

  void _selectView(bool map) => setState(() {
    _map = map;
    if (map) _showTutorial = false;
  });

  void _selectDiagramStation(int index, StampBookDiagramKind diagram) {
    setState(() {
      _selected = index;
      if (diagram.usesSectionOverview) {
        _fitWholeRoute = false;
        _mapRevision++;
      }
    });
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final old = _transform.value.entry(0, 0).abs();
    final next = (old * factor).clamp(
      StampBookDiagramKind.forLine(widget.line).minimumScale,
      3.0,
    );
    _transform.value = _transform.value.clone()
      ..scaleByDouble(next / old, next / old, 1, 1);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: stampBookTheme(context),
    child: Builder(
      builder: (context) => ListenableBuilder(
        listenable: widget.session,
        builder: (context, _) {
          final c = StampBookColors(context), session = widget.session;
          final line = widget.line, stations = widget.line.stations;
          final diagram = StampBookDiagramKind.forLine(line);
          final sectionMap = diagram.usesSectionOverview;
          final range = switch (diagram) {
            StampBookDiagramKind.chuoSobu => (
              '각역정차 · 미타카–치바',
              'Local service · Mitaka–Chiba',
              '各駅停車 · 三鷹～千葉',
            ),
            StampBookDiagramKind.midosuji => (
              '에사카–나카모즈',
              'Esaka–Nakamozu',
              '江坂～なかもず',
            ),
            StampBookDiagramKind.fukuokaAirport => (
              '메이노하마–후쿠오카공항',
              'Meinohama–Fukuoka Airport',
              '姪浜～福岡空港',
            ),
            StampBookDiagramKind.fukuokaNanakuma => (
              '하시모토–하카타',
              'Hashimoto–Hakata',
              '橋本～博多',
            ),
            StampBookDiagramKind.nagoyaHigashiyama => (
              '다카바타–후지가오카',
              'Takabata–Fujigaoka',
              '高畑～藤が丘',
            ),
            StampBookDiagramKind.meitetsuNagoyaMain => (
              '도요하시–메이테쓰기후',
              'Toyohashi–Meitetsu Gifu',
              '豊橋～名鉄岐阜',
            ),
            StampBookDiagramKind.naritaExpress => (
              '나리타공항–신주쿠·오후나 · 주요 정차역',
              'Narita Airport–Shinjuku / Ofuna · Main stops',
              '成田空港～新宿・大船 · 主な停車駅',
            ),
            StampBookDiagramKind.keiseiAirport => (
              '게이세이우에노·오시아게–나리타공항',
              'Keisei-Ueno / Oshiage–Narita Airport',
              '京成上野・押上～成田空港',
            ),
            StampBookDiagramKind.meitetsuAirport => (
              '메이테쓰나고야–주부국제공항 · 열차별 정차역은 달라요',
              'Meitetsu Nagoya–Central Japan International Airport · Stops vary by train',
              '名鉄名古屋～中部国際空港 · 列車によって停車駅が異なります',
            ),
            StampBookDiagramKind.nankaiAirport => (
              '난바–간사이공항 · 라피트·공항급행 정차역 (열차별로 다름)',
              'Namba–Kansai Airport · Rapi:t and Airport Express stops vary by train',
              '難波～関西空港 · ラピート・空港急行（列車によって停車駅が異なります）',
            ),
            StampBookDiagramKind.jrKansaiAirport => (
              '간사이공항–교토 · 하루카 / 간쿠쾌속',
              'Kansai Airport–Kyoto · Haruka / Airport Rapid',
              '関西空港～京都 · はるか／関空快速',
            ),
            StampBookDiagramKind.jrHokkaidoAirport => (
              '신치토세공항–삿포로–오타루 · 열차별 정차역은 달라요',
              'New Chitose Airport–Sapporo–Otaru · Stops vary by train',
              '新千歳空港～札幌～小樽 · 列車によって停車駅が異なります',
            ),
            _ => null,
          };
          final total = stations.length;
          final count = session.countFor(line),
              mode = PassNameScope.of(context);
          final names = stations.map((s) => stampStationName(s, mode)).toList();
          final section = sectionMap && !_fitWholeRoute
              ? diagram.sectionStationIndices(_selected, overview: false)
              : null;
          final sectionCaption = section == null
              ? null
              : '${names[section.first]} – ${names[section.last]}'
                    ' · ${localized(context, '${section.length}개 역', '${section.length} stations', '${section.length}駅')}';
          final page = Scaffold(
            appBar: AppBar(
              title: Text(
                localized(
                  context,
                  stampBookLineKorean(line),
                  stampBookLineEnglish(line),
                  line.japanese,
                ),
              ),
              actions: [_help(context)],
            ),
            body: SafeArea(
              top: false,
              child: ListView(
                scrollCacheExtent: _showTutorial
                    ? const ScrollCacheExtent.pixels(500)
                    : null,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    localized(
                      context,
                      stampBookOperatorKorean(line),
                      line.operatorEnglish,
                      stampBookOperatorJapanese(line),
                    ),
                    style: TextStyle(color: c.muted, fontSize: 12),
                  ),
                  if (range != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      localized(context, range.$1, range.$2, range.$3),
                      style: TextStyle(color: c.muted, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$count / $total',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${(count / total * 100).round()}%',
                        style: TextStyle(
                          color: c.teal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _bar(context, count / total),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: c.line,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Row(
                      children: [
                        for (final map in [false, true])
                          Expanded(
                            child: Semantics(
                              key: map ? _mapAnchor : null,
                              selected: _map == map,
                              child: TextButton(
                                key: ValueKey(
                                  map
                                      ? 'stamp-book-tab-map'
                                      : 'stamp-book-tab-stamps',
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor: _map == map
                                      ? c.teal
                                      : Colors.transparent,
                                  foregroundColor: _map == map
                                      ? c.onTeal
                                      : c.muted,
                                  minimumSize: const Size(48, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                onPressed: () => _selectView(map),
                                child: Text(
                                  localized(
                                    context,
                                    map ? '노선도' : '스탬프',
                                    map ? 'Line diagram' : 'Stamps',
                                    map ? '路線図' : 'スタンプ',
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!_map)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final scale = MediaQuery.textScalerOf(context).scale(1);
                        final bilingual =
                            mode == StationNameDisplayMode.both ||
                            mode == StationNameDisplayMode.japaneseEnglish;
                        final columns =
                            scale > 1.6 || constraints.maxWidth < 290
                            ? 1
                            : scale > 1.3
                            ? 2
                            : bilingual || scale > 1.1
                            ? 3
                            : 4;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 8) /
                            columns;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 16,
                          children: [
                            for (var i = 0; i < total; i++)
                              SizedBox(
                                width: width,
                                child: StampBookSeal.station(
                                  station: stations[i],
                                  collected: session.collected.contains(
                                    stations[i].id,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    )
                  else ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Visibility(
                                visible: !_stationList,
                                maintainSize: true,
                                maintainAnimation: true,
                                maintainState: true,
                                child: Text(
                                  key: const ValueKey('stamp-book-map-caption'),
                                  sectionCaption ??
                                      localized(
                                        context,
                                        sectionMap
                                            ? '전체 보기 · 주요 역'
                                            : '실제 역 위치 기반 · 북쪽이 위',
                                        sectionMap
                                            ? 'Overview · key stations'
                                            : 'Station locations · north is up',
                                        sectionMap
                                            ? '全体表示 · 主な駅'
                                            : '駅の位置を使用 · 北が上',
                                      ),
                                  style: TextStyle(
                                    color: c.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              key: const ValueKey(
                                'stamp-book-toggle-station-list',
                              ),
                              style: IconButton.styleFrom(
                                foregroundColor: c.teal,
                                minimumSize: const Size(48, 48),
                              ),
                              onPressed: () =>
                                  setState(() => _stationList = !_stationList),
                              icon: Icon(
                                _stationList
                                    ? Icons.route_outlined
                                    : Icons.format_list_bulleted_rounded,
                                size: 20,
                              ),
                              tooltip: localized(
                                context,
                                _stationList ? '노선도로 보기' : '역 목록으로 보기',
                                _stationList
                                    ? 'Show line diagram'
                                    : 'Show station list',
                                _stationList ? '路線図を表示' : '駅一覧を表示',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_stationList)
                          _BookStationList(
                            stations: stations,
                            names: names,
                            collected: session.collected,
                            routeColor:
                                diagram == StampBookDiagramKind.jrKansaiAirport
                                ? c.jrKansaiRapid
                                : diagram.color,
                            groupLabels: switch (diagram) {
                              StampBookDiagramKind.naritaExpress => {
                                0: localized(
                                  context,
                                  '공통 정차역',
                                  'Shared stops',
                                  '共通の停車駅',
                                ),
                                4: localized(
                                  context,
                                  '신주쿠 방면',
                                  'Toward Shinjuku',
                                  '新宿方面',
                                ),
                                6: localized(
                                  context,
                                  '오후나 방면',
                                  'Toward Ofuna',
                                  '大船方面',
                                ),
                              },
                              StampBookDiagramKind.keiseiAirport => {
                                0: localized(
                                  context,
                                  '게이세이우에노 방면',
                                  'Keisei-Ueno branch',
                                  '京成上野方面',
                                ),
                                2: localized(
                                  context,
                                  '오시아게 방면',
                                  'Oshiage branch',
                                  '押上方面',
                                ),
                                3: localized(
                                  context,
                                  '공항 방면 공통 경로',
                                  'Shared route to the airport',
                                  '空港への共通区間',
                                ),
                              },
                              StampBookDiagramKind.jrKansaiAirport => {
                                0: localized(
                                  context,
                                  '간쿠쾌속 · 간사이공항에서 교바시 방면',
                                  'Airport Rapid · Kansai Airport toward Kyobashi',
                                  '関空快速 · 関西空港から京橋方面',
                                ),
                                jrKansaiAirportKyotoGroupStart: localized(
                                  context,
                                  '하루카 · 오사카에서 교토 방면',
                                  'Haruka · Osaka toward Kyoto',
                                  'はるか · 大阪から京都方面',
                                ),
                              },
                              _ => const {},
                            },
                            serviceNotes: switch (diagram) {
                              StampBookDiagramKind.keiseiAirport => {
                                for (final i
                                    in keiseiAirportSkylinerLimitedIndices)
                                  i: localized(
                                    context,
                                    '스카이라이너 일부 편 정차',
                                    'Some Skyliner trains stop here',
                                    '一部のスカイライナーが停車',
                                  ),
                              },
                              StampBookDiagramKind.jrKansaiAirport => {
                                for (final i
                                    in jrKansaiAirportHarukaLimitedIndices)
                                  i: localized(
                                    context,
                                    '하루카 일부 편 정차',
                                    'Some Haruka trains stop here',
                                    '一部のはるかが停車',
                                  ),
                              },
                              _ => const {},
                            },
                          ),
                        Visibility(
                          visible: !_stationList,
                          maintainState: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              YamanoteStampMap(
                                key: ValueKey('stamp-book-map-$_mapRevision'),
                                collected: session.collected,
                                mode: mode,
                                selected: _selected,
                                controller: _transform,
                                kind: diagram,
                                fitWhole: _fitWholeRoute,
                              ),
                              if (diagram ==
                                  StampBookDiagramKind.jrKansaiAirport)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Wrap(
                                    key: const ValueKey(
                                      'jr-kansai-service-legend',
                                    ),
                                    spacing: 12,
                                    runSpacing: 6,
                                    children: [
                                      for (final (color, label) in [
                                        (
                                          c.teal,
                                          localized(
                                            context,
                                            '공통 구간',
                                            'Shared corridor',
                                            '共通区間',
                                          ),
                                        ),
                                        (
                                          c.jrKansaiHaruka,
                                          localized(
                                            context,
                                            '하루카',
                                            'Haruka',
                                            'はるか',
                                          ),
                                        ),
                                        (
                                          c.jrKansaiRapid,
                                          localized(
                                            context,
                                            '간쿠쾌속',
                                            'Airport Rapid',
                                            '関空快速',
                                          ),
                                        ),
                                      ])
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              WidgetSpan(
                                                alignment:
                                                    PlaceholderAlignment.middle,
                                                child: ExcludeSemantics(
                                                  child: Container(
                                                    width: 14,
                                                    height: 3,
                                                    margin:
                                                        const EdgeInsetsDirectional.only(
                                                          end: 5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: color,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            2,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              TextSpan(text: label),
                                            ],
                                          ),
                                          style: TextStyle(
                                            color: c.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              if (diagram == StampBookDiagramKind.keiseiAirport)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    localized(
                                      context,
                                      '스카이라이너는 아오토·신카마가야에 일부 편만 정차해요.',
                                      'Only some Skyliner trains stop at Aoto and Shin-Kamagaya.',
                                      '青砥・新鎌ヶ谷には一部のスカイライナーのみ停車します。',
                                    ),
                                    style: TextStyle(
                                      color: c.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              if (diagram ==
                                  StampBookDiagramKind.jrKansaiAirport)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    localized(
                                      context,
                                      '하루카는 린쿠타운을 지나고, 히네노·이즈미후추에는 일부 편만 정차해요. 확대하면 역 이름이 더 보여요.',
                                      'Haruka skips Rinku-town. Some trains stop at Hineno or Izumi-Fuchu. Zoom in to see more station names.',
                                      'はるかはりんくうタウンに停車しません。日根野・和泉府中は一部列車のみ停車します。拡大すると、ほかの駅名を確認できます。',
                                    ),
                                    style: TextStyle(
                                      color: c.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      for (final acquired in [true, false])
                                        Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Icon(
                                              acquired
                                                  ? Icons
                                                        .check_circle_outline_rounded
                                                  : Icons.circle_outlined,
                                              size: 14,
                                              color: acquired
                                                  ? c.teal
                                                  : c.muted,
                                            ),
                                            Text(
                                              localized(
                                                context,
                                                acquired ? '수집 완료' : '미수집',
                                                acquired
                                                    ? 'Collected'
                                                    : 'Not collected',
                                                acquired ? '収集済み' : '未収集',
                                              ),
                                              style: TextStyle(
                                                color: c.muted,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      IconButton(
                                        onPressed: () => _zoom(1 / 1.25),
                                        tooltip: localized(
                                          context,
                                          '축소',
                                          'Zoom out',
                                          '縮小',
                                        ),
                                        icon: const Icon(Icons.remove_rounded),
                                      ),
                                      if (section != null)
                                        TextButton(
                                          key: const ValueKey(
                                            'stamp-book-section-overview',
                                          ),
                                          style: TextButton.styleFrom(
                                            foregroundColor: c.teal,
                                            minimumSize: const Size(48, 48),
                                          ),
                                          onPressed: () => setState(() {
                                            _fitWholeRoute = true;
                                            _mapRevision++;
                                          }),
                                          child: Text(
                                            localized(
                                              context,
                                              '전체 보기',
                                              'Show overview',
                                              '全体表示',
                                            ),
                                          ),
                                        )
                                      else
                                        IconButton(
                                          onPressed: () => setState(() {
                                            if (sectionMap) {
                                              _fitWholeRoute = !_fitWholeRoute;
                                            }
                                            _mapRevision++;
                                          }),
                                          tooltip: !sectionMap
                                              ? localized(
                                                  context,
                                                  '원래 크기',
                                                  'Reset view',
                                                  '表示をリセット',
                                                )
                                              : localized(
                                                  context,
                                                  _fitWholeRoute
                                                      ? '역명 확대 보기'
                                                      : '전체 노선 보기',
                                                  _fitWholeRoute
                                                      ? 'Readable station view'
                                                      : 'Fit entire line',
                                                  _fitWholeRoute
                                                      ? '駅名が読みやすい表示'
                                                      : '路線全体を表示',
                                                ),
                                          icon: const Icon(
                                            Icons.center_focus_strong_outlined,
                                          ),
                                        ),
                                      IconButton(
                                        onPressed: () => _zoom(1.25),
                                        tooltip: localized(
                                          context,
                                          '확대',
                                          'Zoom in',
                                          '拡大',
                                        ),
                                        icon: const Icon(Icons.add_rounded),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              StampBookStationPicker(
                                key: ValueKey('stamp-book-station-$mode'),
                                names: names,
                                line: line,
                                session: session,
                                selected: _selected,
                                labelAbove: sectionMap && _fitWholeRoute
                                    ? localized(
                                        context,
                                        diagram.showsOverviewLandmarksOnly
                                            ? '주요 ${diagram.overviewLandmarkCount}역만 표시 · 역을 골라 구간 보기'
                                            : '역을 골라 구간 보기',
                                        diagram.showsOverviewLandmarksOnly
                                            ? '${diagram.overviewLandmarkCount} key stations shown · Choose a station to view a section'
                                            : 'Choose a station to view a section',
                                        diagram.showsOverviewLandmarksOnly
                                            ? '主な${diagram.overviewLandmarkCount}駅のみ表示 · 駅を選んで区間を表示'
                                            : '駅を選んで区間を表示',
                                      )
                                    : null,
                                onSelected: (i) =>
                                    _selectDiagramStation(i, diagram),
                              ),
                              if (section != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    spacing: 8,
                                    children: [
                                      for (final direction in [-1, 1])
                                        TextButton(
                                          key: ValueKey(
                                            direction < 0
                                                ? 'stamp-book-section-previous'
                                                : 'stamp-book-section-next',
                                          ),
                                          style: TextButton.styleFrom(
                                            foregroundColor: c.teal,
                                            minimumSize: const Size(48, 48),
                                          ),
                                          onPressed:
                                              (direction < 0
                                                  ? _selected == 0
                                                  : _selected ==
                                                        stations.length - 1)
                                              ? null
                                              : () => _selectDiagramStation(
                                                  (_selected +
                                                          direction *
                                                              bookDiagramSectionStep)
                                                      .clamp(
                                                        0,
                                                        stations.length - 1,
                                                      ),
                                                  diagram,
                                                ),
                                          child: Text(
                                            direction < 0
                                                ? localized(
                                                    context,
                                                    '‹ 이전 구간',
                                                    '‹ Previous section',
                                                    '‹ 前の区間',
                                                  )
                                                : localized(
                                                    context,
                                                    '다음 구간 ›',
                                                    'Next section ›',
                                                    '次の区間 ›',
                                                  ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
          return StampBookCoach(
            step: _showTutorial ? StampBookCoachStep.diagram : null,
            anchor: _mapAnchor,
            onSkip: () => setState(() => _showTutorial = false),
            onAction: () => _selectView(true),
            hasScan: false,
            child: page,
          );
        },
      ),
    ),
  );
}

class _BookStationList extends StatelessWidget {
  const _BookStationList({
    required this.stations,
    required this.names,
    required this.collected,
    required this.routeColor,
    this.groupLabels = const {},
    this.serviceNotes = const {},
  });
  final List<StampStation> stations;
  final List<String> names;
  final Set<String> collected;
  final Color routeColor;
  final Map<int, String> groupLabels;
  final Map<int, String> serviceNotes;

  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return Container(
      key: const ValueKey('stamp-book-station-list'),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < stations.length; i++) ...[
            if (groupLabels.containsKey(i))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      groupLabels[i]!,
                      style: TextStyle(
                        color: c.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            IntrinsicHeight(
              key: ValueKey('stamp-book-list-${stations[i].id}'),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: Container(
                                key: ValueKey('stamp-book-list-top-$i'),
                                width: 3,
                                color: i == 0 || groupLabels.containsKey(i)
                                    ? Colors.transparent
                                    : routeColor,
                              ),
                            ),
                          ),
                          Container(
                            key: ValueKey('stamp-book-list-dot-$i'),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: collected.contains(stations[i].id)
                                  ? c.teal
                                  : c.paper,
                              border: Border.all(
                                color: collected.contains(stations[i].id)
                                    ? c.teal
                                    : c.ink,
                                width: 1.3,
                              ),
                            ),
                            child: collected.contains(stations[i].id)
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 12,
                                    color: c.onTeal,
                                  )
                                : null,
                          ),
                          Expanded(
                            child: Center(
                              child: Container(
                                key: ValueKey('stamp-book-list-bottom-$i'),
                                width: 3,
                                color:
                                    i == stations.length - 1 ||
                                        groupLabels.containsKey(i + 1)
                                    ? Colors.transparent
                                    : routeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        border:
                            i == stations.length - 1 ||
                                groupLabels.containsKey(i + 1)
                            ? null
                            : Border(bottom: BorderSide(color: c.line)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            names[i],
                            style: TextStyle(
                              color: c.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            localized(
                              context,
                              collected.contains(stations[i].id)
                                  ? '수집 완료'
                                  : '미수집',
                              collected.contains(stations[i].id)
                                  ? 'Collected'
                                  : 'Not collected',
                              collected.contains(stations[i].id)
                                  ? '収集済み'
                                  : '未収集',
                            ),
                            style: TextStyle(color: c.muted, fontSize: 12),
                          ),
                          if (serviceNotes.containsKey(i)) ...[
                            const SizedBox(height: 4),
                            Text(
                              serviceNotes[i]!,
                              style: TextStyle(color: c.muted, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    super.key,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    return Material(
      color: color ?? c.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

Widget _metric(BuildContext context, String label, String value) => Wrap(
  spacing: 12,
  runSpacing: 4,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    Text(
      label,
      style: TextStyle(fontSize: 12, color: StampBookColors(context).muted),
    ),
    Text(
      value,
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
    ),
  ],
);
Widget _heading(BuildContext context, String title) => Padding(
  padding: const EdgeInsets.only(top: 24, bottom: 12),
  child: Text(
    title,
    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  ),
);
Widget _bar(BuildContext context, double value) => LinearProgressIndicator(
  value: value,
  minHeight: 5,
  borderRadius: BorderRadius.circular(8),
  color: StampBookColors(context).stamp,
  backgroundColor: StampBookColors(context).line,
);

class _CollectionStatus extends StatelessWidget {
  const _CollectionStatus({required this.session});
  final StationStampSession session;
  @override
  Widget build(BuildContext context) {
    final loading = !session.ready && !session.loadFailed;
    if (!loading && !session.loadFailed && !session.saveFailed) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localized(
              context,
              loading
                  ? '수집 기록을 불러오는 중이에요.'
                  : session.loadFailed
                  ? '기존 수집 기록을 불러오지 못했어요. 덮어쓰지 않고 기다릴게요.'
                  : '변경 내용을 저장하지 못했어요. 앱을 닫기 전에 다시 시도해 주세요.',
              loading
                  ? 'Loading your collection.'
                  : session.loadFailed
                  ? 'Could not load the existing collection. Nothing will be overwritten.'
                  : 'Could not save changes. Retry before closing the app.',
              loading
                  ? '収集記録を読み込み中です。'
                  : session.loadFailed
                  ? '以前の収集記録を読み込めませんでした。上書きはしません。'
                  : '変更を保存できませんでした。アプリを閉じる前にもう一度お試しください。',
            ),
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: StampBookColors(context).muted,
            ),
          ),
          if (!loading)
            TextButton(
              onPressed: () =>
                  session.loadFailed ? session.restore() : session.retrySave(),
              child: Text(localized(context, '다시 시도', 'Retry', '再試行')),
            ),
        ],
      ),
    );
  }
}

Widget _help(BuildContext context, {VoidCallback? onReplay}) => IconButton(
  tooltip: localized(context, '수집 안내', 'About collection', '収集について'),
  icon: const Icon(Icons.info_outline_rounded),
  onPressed: () async {
    final replay = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: StampBookColors(context).paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                localized(
                  context,
                  '여행 스탬프 수첩',
                  'Travel stamp book',
                  '旅の駅スタンプ帳',
                ),
                style: TextStyle(
                  color: StampBookColors(context).ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                localized(
                  context,
                  '이용내역에서 확인된 승차·하차역을 수집해요. 같은 운영사의 역은 노선 간 공유되며, 방문 인증은 아니에요.\n\n노선도는 실제 선로가 아닌 역 위치 도식이에요. 두 손가락으로 확대·이동, 한 손가락으로 스크롤해요.\n\n도장은 앱의 창작물로 공식 역 도장·철도 로고가 아니에요.\n\n수집한 역 식별자만 기기에 저장해요. 원본 이용내역·카드 정보는 저장·전송하지 않아요. 전체 삭제는 설정에서 할 수 있어요.',
                  'Collect confirmed boarding and alighting stations from card history. Stations are shared across lines of the same operator; this is not proof of a visit.\n\nThe diagram shows station locations, not actual tracks. Use two fingers to zoom or pan, and one finger to scroll.\n\nStamps are app creations, not official station stamps or railway logos.\n\nOnly collected station IDs are saved on this device. Raw history and card details are not stored or uploaded. Delete all stamps in Settings.',
                  'カードの利用履歴で確認できた乗車駅・降車駅を集めます。同じ事業者の共通駅は路線間で共有します。訪問の証明ではありません。\n\n路線図は駅の位置を示すもので、実際の線路の形状とは異なります。2本指で拡大・移動し、1本指で画面をスクロールします。\n\nスタンプはアプリ独自のデザインで、鉄道会社の公式スタンプやロゴではありません。\n\nこの端末には収集した駅のIDのみを保存します。元の履歴やカード情報を保存・送信することはありません。収集記録は設定で削除できます。',
                ),
                style: TextStyle(
                  color: StampBookColors(context).ink,
                  height: 1.7,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              if (onReplay != null)
                TextButton.icon(
                  key: const ValueKey('stamp-book-coach-replay'),
                  onPressed: () => Navigator.pop(sheetContext, true),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    localized(
                      context,
                      '튜토리얼 다시 보기',
                      'Replay tutorial',
                      'チュートリアルをもう一度見る',
                    ),
                  ),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(localized(context, '확인', 'Got it', 'わかりました')),
              ),
            ],
          ),
        ),
      ),
    );
    if (replay == true && context.mounted) onReplay?.call();
  },
);
