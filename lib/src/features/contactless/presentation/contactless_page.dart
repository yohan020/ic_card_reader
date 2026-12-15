import 'package:flutter/material.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/tool_region_filter.dart';
import '../../station_resolver/domain/english_station_search.dart';
import '../data/contactless_repository.dart';
import '../domain/contactless_catalog.dart';
import '../domain/contactless_english_details.dart';
import '../domain/contactless_japanese_details.dart';
import '../domain/contactless_station_name.dart';
import '../../station_resolver/domain/station_name_display.dart';
import 'contactless_guidance_dialog.dart';

const _regions = <String?, String>{
  null: '전국',
  'kanto': '간토',
  'chubu': '주부',
  'kansai': '간사이',
  'kyushu': '규슈',
  'hokkaido': '홋카이도',
  'tohoku': '도호쿠',
  'chugoku': '주고쿠',
  'shikoku': '시코쿠',
  'okinawa': '오키나와',
};

const _englishRegions = <String?, String>{
  null: 'All Japan',
  'kanto': 'Kanto',
  'chubu': 'Chubu',
  'kansai': 'Kansai',
  'kyushu': 'Kyushu',
  'hokkaido': 'Hokkaido',
  'tohoku': 'Tohoku',
  'chugoku': 'Chugoku',
  'shikoku': 'Shikoku',
  'okinawa': 'Okinawa',
};

const _japaneseRegions = <String?, String>{
  null: '全国',
  'kanto': '関東',
  'chubu': '中部',
  'kansai': '関西',
  'kyushu': '九州',
  'hokkaido': '北海道',
  'tohoku': '東北',
  'chugoku': '中国',
  'shikoku': '四国',
  'okinawa': '沖縄',
};

class ContactlessPage extends StatefulWidget {
  const ContactlessPage({
    super.key,
    this.load,
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
  });
  final Future<ContactlessCatalog> Function()? load;
  final StationNameDisplayMode stationNameDisplayMode;
  @override
  State<ContactlessPage> createState() => _ContactlessPageState();
}

class _ContactlessPageState extends State<ContactlessPage> {
  final _repository = ContactlessRepository();
  final _query = TextEditingController();
  final _scroll = ScrollController();

  final _expanded = <String>{};
  final _searchCollapsed = <String>{};
  String? _region;
  late Future<ContactlessCatalog> _future;
  @override
  void initState() {
    super.initState();
    _future = (widget.load ?? _repository.load)();
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();

    super.dispose();
  }

  void _changed() {
    setState(_searchCollapsed.clear);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Key _filterKey = UniqueKey();
  void _open(ContactlessCatalog catalog, ContactlessLine line) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ContactlessDetailPage(
          line: line,
          attribution: catalog.attribution,
          stationNameDisplayMode: widget.stationNameDisplayMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.toolRegionBackground(context);
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          localized(context, '컨택리스 노선', 'Contactless routes', 'タッチ決済対応路線'),
        ),
        actions: [
          IconButton(
            tooltip: localized(
              context,
              '컨택리스 안내',
              'Tap-to-ride guide',
              'タッチ決済乗車のご案内',
            ),
            icon: const Icon(Icons.info_outline),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => const ContactlessGuidanceDialog(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<ContactlessCatalog>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        localized(
                          context,
                          '노선 정보를 불러오지 못했어요.',
                          'Couldn’t load the routes.',
                          '路線情報を読み込めませんでした。',
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          final next = (widget.load ?? _repository.load)();
                          setState(() {
                            _future = next;
                          });
                        },
                        child: Text(
                          localized(context, '다시 불러오기', 'Try again', '再試行'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final catalog = snapshot.requireData;
            final matches = catalog.search(_query.text, _region);
            final groups = <String, List<ContactlessLine>>{};
            final query = _query.text.trim();
            for (final line in matches) {
              groups.putIfAbsent(line.operatorId, () => []).add(line);
            }
            String regionName(String? id) => localized(
              context,
              _regions[id]!,
              _englishRegions[id]!,
              _japaneseRegions[id]!,
            );
            final entries = <Widget>[];

            if (groups.isNotEmpty) {
              final n = groups.length, count = matches.length;
              entries.add(
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 6),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        query.isNotEmpty
                            ? localized(
                                context,
                                '검색 결과',
                                'Search results',
                                '検索結果',
                              )
                            : localized(
                                context,
                                '${regionName(_region)} 노선',
                                regionName(_region),
                                '${regionName(_region)}の路線',
                              ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        localized(
                          context,
                          '$n개 운영사 · $count개 노선',
                          'Operators $n · Routes $count',
                          '$n事業者 · $count路線',
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final ordered = groups.values.toList()
              ..sort((a, b) => compareContactlessOperators(a.first, b.first));

            for (final group in ordered) {
              group.sort((a, b) => a.name.compareTo(b.name));
              final id = group.first.operatorId;
              final hidden = _query.text.trim().isEmpty
                  ? !_expanded.contains(id)
                  : _searchCollapsed.contains(id);
              entries.add(
                Padding(
                  key: ValueKey('group-$id'),
                  padding: EdgeInsets.zero,
                  child: Material(
                    color: Colors.transparent,
                    child: Semantics(
                      button: true,
                      expanded: !hidden,
                      child: InkWell(
                        key: ValueKey('company-$id'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() {
                          final set = _query.text.trim().isEmpty
                              ? _expanded
                              : _searchCollapsed;
                          if (!set.add(id)) set.remove(id);
                        }),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CompanyHeading(
                              name: usesJapanese(context)
                                  ? group.first.japaneseOperatorName
                                  : group.first.operatorNameFor(
                                      english: usesEnglish(context),
                                    ),
                              count: group.length,
                              expanded: !hidden,
                            ),
                            if (hidden) const Divider(height: 1, thickness: 1),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
              // Separate lazily-created rows preserve predictable memory use with a large operator.
              if (!hidden) {
                for (final line in group) {
                  entries.add(
                    Padding(
                      key: ValueKey('row-${line.id}'),
                      padding: EdgeInsets.only(
                        bottom: identical(line, group.last) ? 10 : 0,
                      ),
                      child: Card(
                        color: surface,
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        surfaceTintColor: Colors.transparent,
                        shape: const RoundedRectangleBorder(),
                        key: ValueKey('line-${line.id}'),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _open(catalog, line),
                          child: _RouteRow(line: line),
                        ),
                      ),
                    ),
                  );
                }
              }
            }
            if (matches.isEmpty) {
              final hasData = catalog.lines.isNotEmpty;
              entries.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 48, 16, 56),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 36,
                        color: AppColors.mutedText(
                          context,
                        ).withValues(alpha: .65),
                      ),
                      const SizedBox(height: 14),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          hasData
                              ? localized(
                                  context,
                                  '검색 결과가 없어요',
                                  'No results found',
                                  '検索結果がありません',
                                )
                              : localized(
                                  context,
                                  '등록된 노선 정보가 없어요.',
                                  'No routes are listed.',
                                  '表示できる路線がありません。',
                                ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (hasData && query.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          localized(
                            context,
                            '노선명이나 철도회사 이름을 다시 확인해 주세요.',
                            'Check the line or railway company name.',
                            '路線名または鉄道会社名をご確認ください。',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: AppColors.mutedText(context),
                          ),
                        ),
                      ],
                      if (hasData && _region != null) ...[
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            _region = null;
                            _filterKey = UniqueKey();
                            _changed();
                          },
                          child: Text(
                            localized(
                              context,
                              '전국에서 검색',
                              'Search all regions',
                              '全国で検索',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }
            entries.add(
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  localized(
                    context,
                    '자료 기준: 2026.10.29~30 · 실시간 정보가 아니에요.\n${catalog.attribution}',
                    'Research snapshot: Oct 29–30, 2026 · Not live.\n$contactlessEnglishAttribution',
                    '2026年10月29〜30日調査 · リアルタイム情報ではありません。\n$contactlessJapaneseAttribution',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText(context),
                    height: 1.6,
                  ),
                ),
              ),
            );
            return CustomScrollView(
              key: const ValueKey('contactless-companies'),
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                    child: Column(
                      children: [
                        TextField(
                          controller: _query,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => _changed(),
                          style: const TextStyle(fontSize: 15),
                          decoration: InputDecoration(
                            hintText: localized(
                              context,
                              '노선명·철도회사명 검색',
                              'Search lines or railway companies',
                              '路線名・鉄道会社名で検索',
                            ),
                            hintStyle: TextStyle(
                              color: AppColors.mutedText(context),
                            ),
                            filled: true,
                            fillColor: AppColors.panel(context),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide(
                                color: AppColors.outline(context),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide(
                                color: AppColors.outline(context),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide(
                                color: AppColors.accent(context),
                                width: 2,
                              ),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppColors.mutedText(context),
                            ),
                            suffixIcon: _query.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: localized(
                                      context,
                                      '검색 지우기',
                                      'Clear search',
                                      '検索をクリア',
                                    ),
                                    onPressed: () {
                                      _query.clear();
                                      _changed();
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.credit_card_rounded,
                              size: 16,
                              color: AppColors.accent(context),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                localized(
                                  context,
                                  '은행카드를 개찰구에 태그하는 승차 방식이에요.',
                                  'Tap a bank card directly at the ticket gate.',
                                  '改札に銀行カードをタッチして乗車します。',
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: AppColors.mutedText(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ColoredBox(
                    key: const ValueKey('station-guide-region-background'),
                    color: surface,
                    child: ToolRegionFilter(
                      key: _filterKey,
                      label: regionName,
                      regions: _regions.keys.whereType<String>().toList(),
                      selected: _region,
                      onSelect: (r) {
                        _region = r;
                        _changed();
                      },
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  sliver: SliverList.builder(
                    itemCount: entries.length,
                    itemBuilder: (_, i) => entries[i],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompanyHeading extends StatelessWidget {
  const _CompanyHeading({
    required this.name,
    required this.count,
    required this.expanded,
  });
  final String name;
  final int count;
  final bool expanded;
  @override
  Widget build(BuildContext context) {
    final foreground = AppColors.mutedText(context);
    final nameWidget = Text(
      name,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: expanded
            ? AppColors.accent(context)
            : Theme.of(context).colorScheme.onSurface,
      ),
    );
    final countWidget = Semantics(
      label: localized(context, '$count개 노선', '$count routes', '$count路線'),
      excludeSemantics: true,
      child: Text(
        localized(
          context,
          '$count개 노선',
          count == 1 ? '1 route' : '$count routes',
          '$count路線',
        ),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth < 180 ||
                MediaQuery.textScalerOf(context).scale(15) > 21;
            return Row(
              children: [
                Expanded(
                  child: stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            nameWidget,
                            const SizedBox(height: 6),
                            countWidget,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: nameWidget),
                            const SizedBox(width: 6),
                            countWidget,
                          ],
                        ),
                ),
                const SizedBox(width: 6),
                ExcludeSemantics(
                  child: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: foreground,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.line});
  final ContactlessLine line;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 62),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.outline(context))),
    ),
    padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 245 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        final name = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              usesJapanese(context)
                  ? line.japaneseName
                  : line.nameFor(english: usesEnglish(context)),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
            ),
            if (line.status == 'partial')
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  line.connectionOnly
                      ? localized(
                          context,
                          '접속역 1곳만 대상',
                          'One connecting station only',
                          '接続駅1駅のみ',
                        )
                      : localized(
                          context,
                          '대상 역 ${line.eligibleCount}곳',
                          'Eligible stations · ${line.eligibleCount}',
                          '対象駅 ${line.eligibleCount}駅',
                        ),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText(context),
                  ),
                ),
              ),
          ],
        );
        final badge = ContactlessBadge(line: line, compact: true);
        return Row(
          children: [
            Expanded(
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [name, const SizedBox(height: 6), badge],
                    )
                  : Row(
                      children: [
                        Expanded(child: name),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: badge,
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 6),
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.mutedText(context),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class ContactlessBadge extends StatelessWidget {
  const ContactlessBadge({super.key, required this.line, this.compact = false});
  final ContactlessLine line;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final color = switch (line.status) {
      'supported' => isDark ? const Color(0xFF91D9B0) : const Color(0xFF17623F),
      'partial' => isDark ? const Color(0xFFFFD09A) : const Color(0xFF8A4D05),
      _ =>
        compact && !isDark
            ? const Color(0xFF526570)
            : AppColors.mutedText(context),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(compact ? 6 : 8),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 3 : 6,
        ),
        child: Text(
          usesJapanese(context)
              ? line.japaneseStatusLabel
              : line.labelFor(english: usesEnglish(context)),
          textWidthBasis: TextWidthBasis.longestLine,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: compact ? FontWeight.w600 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

bool _stationMatches(
  ContactlessLine line,
  Map<String, dynamic> station,
  String query,
) {
  final ja = station['name'] as String;
  final id = station['id'] as String;
  String normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  final key = normalize(query);
  if (key.isEmpty || normalize(ja).contains(key)) return true;
  final ko = contactlessStationKoreanName(line.id, id, ja);
  if (ko != null && normalize(ko).contains(key)) return true;
  final en = englishStationSearchKey(query);
  if (en.isEmpty) return false;
  final english = contactlessStationEnglishName(line.id, id, ja);
  return english != null && englishStationSearchKey(english).contains(en);
}

class _StationStatus extends StatelessWidget {
  const _StationStatus({required this.eligible, required this.connection});
  final bool eligible, connection;
  @override
  Widget build(BuildContext context) {
    final color = !eligible
        ? AppColors.mutedText(context)
        : connection
        ? (AppColors.isDark(context)
              ? const Color(0xffffd09a)
              : AppColors.warning)
        : AppColors.positive(context);
    final status = !eligible
        ? localized(context, '대상 아님', 'Not covered', '対象外')
        : connection
        ? localized(context, '접속역만 해당', 'Connection only', '接続駅のみ')
        : localized(context, '전용 단말 이용', 'Designated reader', '専用読み取り機を利用');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          !eligible
              ? Icons.remove_circle_outline
              : connection
              ? Icons.info_outline
              : Icons.check_circle_outline,
          size: 15,
          color: color,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _Coverage extends StatefulWidget {
  const _Coverage({
    required this.line,
    required this.stations,
    required this.name,
  });
  final ContactlessLine line;
  final List<Map<String, dynamic>> stations;
  final String Function(Map<String, dynamic>) name;
  @override
  State<_Coverage> createState() => _CoverageState();
}

class _CoverageState extends State<_Coverage> {
  final query = TextEditingController();
  bool showAll = false;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.stations
        .where((s) => _stationMatches(widget.line, s, query.text))
        .toList();

    final n = rows.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('contactless-station-search'),
          controller: query,
          onChanged: (_) => setState(() => showAll = false),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.panel(context),
            hintText: localized(
              context,
              '이 노선에서 역 찾기',
              'Find a station on this line',
              'この路線の駅を検索',
            ),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: localized(
                      context,
                      '검색 지우기',
                      'Clear search',
                      '検索をクリア',
                    ),
                    onPressed: () {
                      query.clear();
                      setState(() => showAll = false);
                    },
                    icon: const Icon(Icons.close),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: AppColors.outline(context)),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
          ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          Text(
            localized(
              context,
              '일치하는 역이 없어요.',
              'No matching stations.',
              '該当する駅がありません。',
            ),
          ),
        for (final s in rows.take(showAll ? n : 5))
          Container(
            key: ValueKey('contactless-station-${s['id']}'),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outline(context)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.name(s),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * .4,
                  ),
                  child: _StationStatus(
                    eligible: s['eligible'] == true,
                    connection: widget.line.connectionOnly,
                  ),
                ),
              ],
            ),
          ),
        if (n > 5)
          TextButton(
            key: const ValueKey('contactless-stations-more'),
            onPressed: () => setState(() => showAll = !showAll),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  showAll
                      ? localized(context, '접기', 'Show less', '閉じる')
                      : localized(
                          context,
                          '역 $n곳 모두 보기',
                          'Show all $n stations',
                          '$n駅すべて表示',
                        ),
                ),
                Icon(showAll ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
      ],
    );
  }
}

class ContactlessDetailPage extends StatelessWidget {
  const ContactlessDetailPage({
    super.key,
    required this.line,
    required this.attribution,
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
  });
  final ContactlessLine line;
  final String attribution;
  final StationNameDisplayMode stationNameDisplayMode;
  String _stationName(Map<String, dynamic> station) =>
      displayContactlessStationName(
        lineId: line.id,
        stationId: station['id'] as String,
        japanese: station['name'] as String,
        mode: stationNameDisplayMode,
      );
  @override
  Widget build(BuildContext context) {
    final stations = [...line.records('stations')]
      ..sort((a, b) {
        final byName = _stationName(a).compareTo(_stationName(b));
        return byName != 0
            ? byName
            : (a['id'] as String).compareTo(b['id'] as String);
      });
    final knownGates = stations
        .where((s) => (s['gates'] as List).isNotEmpty)
        .toList();
    final surface = AppColors.toolRegionBackground(context);
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        title: Text(localized(context, '노선 상세', 'Route details', '路線の詳細')),
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          localized(
                            context,
                            line.operatorDisplayName,
                            line.operatorNameFor(english: true),
                            line.japaneseOperatorName,
                          ),
                          style: TextStyle(
                            color: AppColors.mutedText(context),
                            fontSize: 13,
                          ),
                        ),
                        ContactlessBadge(line: line, compact: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    usesJapanese(context)
                        ? line.japaneseName
                        : line.nameFor(english: usesEnglish(context)),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!usesJapanese(context))
                    Text(
                      line.nameJa,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText(context),
                      ),
                    ),
                  const Divider(height: 26),
                  Row(
                    children: [
                      Icon(
                        Icons.train_outlined,
                        size: 19,
                        color: AppColors.accent(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          usesJapanese(context)
                              ? line.japaneseSummaryLabel
                              : line.summaryLabelFor(
                                  english: usesEnglish(context),
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            usesJapanese(context)
                                ? line.japaneseSummaryValue
                                : line.summaryValueFor(
                                    english: usesEnglish(context),
                                  ),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (line.lineAliases.any((alias) => alias.section != null)) ...[
              const SizedBox(height: 12),
              for (final alias in line.lineAliases.where(
                (alias) => alias.section != null,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    localized(
                      context,
                      '${alias.ko}: ${alias.section} 구간의 안내명이에요.',
                      contactlessEnglishSection(alias.ko),
                      contactlessJapaneseSection(alias.ko, alias.ja),
                    ),
                    style: TextStyle(color: AppColors.mutedText(context)),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            if (line.connectionOnly)
              NoticeBanner(
                text: localized(
                  context,
                  '접속역 한 곳만 대상이에요. 이 노선 내부 구간의 이용 가능을 뜻하지 않아요.',
                  'Only one connecting station is covered. This does not mean rides within this line are covered.',
                  '接続駅1駅のみが対象です。この路線内でタッチ決済乗車ができることを示すものではありません。',
                ),
                tone: NoticeTone.warning,
              )
            else if (line.status == 'partial')
              NoticeBanner(
                text: localized(
                  context,
                  '대상역과 전용 단말을 확인해 주세요. 직통·환승 경로 전체의 이용을 보장하지 않아요.',
                  'Check the eligible stations and readers. Through services and transfers may not be covered.',
                  '対象の駅と読み取り機をご確認ください。直通運転や乗り換えは対象外の場合があります。',
                ),
              )
            else if (line.status == 'supported')
              NoticeBanner(
                text: localized(
                  context,
                  '모든 개찰구·카드가 대상이라는 뜻은 아니에요. 이용 조건을 확인해 주세요.',
                  'Not all gates or cards are covered. Check the travel conditions.',
                  'すべての改札やカードで使えるわけではありません。利用条件をご確認ください。',
                ),
              )
            else if (line.status == 'unknown')
              NoticeBanner(
                text: localized(
                  context,
                  '공식 안내만으로 지원 여부를 확인하지 못했어요.',
                  'The official information does not confirm whether tap-to-ride is supported.',
                  '公式情報ではタッチ決済乗車に対応しているか確認できません。',
                ),
              ),
            if (line.strings('conditions').isNotEmpty) ...[
              const SizedBox(height: 18),
              SectionLabel(
                localized(context, '이용 전 확인', 'Before you travel', 'ご利用前に'),
              ),
              for (final condition in line.strings('conditions'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 19,
                        color: AppColors.accent(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          localized(
                            context,
                            condition,
                            contactlessEnglishCondition(condition),
                            contactlessJapaneseCondition(condition),
                          ),
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (stations.isNotEmpty) ...[
              const SizedBox(height: 18),
              SectionLabel(
                localized(context, '역별 지원 여부', 'Station coverage', '駅ごとの対応状況'),
              ),
              _Coverage(line: line, stations: stations, name: _stationName),
              const SizedBox(height: 10),
              Text(
                localized(
                  context,
                  '대상역에서도 지정된 단말을 사용해 주세요. 확인되지 않은 개찰구 위치는 안내하지 않아요.',
                  'Use a designated reader at eligible stations. Gate locations are shown only when verified.',
                  '対象駅では専用の読み取り機を利用してください。改札の位置は確認できた場合のみ表示します。',
                ),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.mutedText(context),
                ),
              ),
            ],
            if (knownGates.isNotEmpty) ...[
              const SizedBox(height: 20),
              SectionLabel(localized(context, '개찰구 안내', 'Ticket gates', '改札')),
              AppSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: knownGates
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _stationName(s),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              ...(s['gates'] as List).map(
                                (g) => Text(
                                  '${usesEnglish(context) ? contactlessEnglishGate(g['name'] as String) : g['name']} · ${switch (g['direction']) {
                                    'entry_only' => localized(context, '입장 전용', 'Entry only', '入場のみ'),
                                    'exit_only' => localized(context, '퇴장 전용', 'Exit only', '出場のみ'),
                                    'entry_and_exit' => localized(context, '입·퇴장', 'Entry and exit', '入場・出場'),
                                    _ => localized(context, '방향 미확인', 'Direction unverified', '入出場の可否は未確認'),
                                  }}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _DetailExpansion(
              title: localized(
                context,
                '결제수단·세부 이용 조건',
                'Payment and travel conditions',
                '支払い方法と利用条件',
              ),
              children: [
                Text(
                  line.strings('brands').isEmpty
                      ? localized(
                          context,
                          '브랜드별 지원 정보 미확인',
                          'Accepted card brands have not been confirmed',
                          '対応するカードブランドは未確認です',
                        )
                      : localized(
                          context,
                          '실물 카드: ${line.strings('brands').join(', ')}',
                          'Physical cards: ${line.strings('brands').join(', ')}',
                          '物理カード：${line.strings('brands').join('、')}',
                        ),
                  style: const TextStyle(height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  line.data['mobileSupported'] == true
                      ? localized(
                          context,
                          '모바일 일반 지원 · 지갑·발급사별 호환은 별도 확인이 필요해요.',
                          'Mobile payments are supported. Check compatibility with your wallet and card issuer.',
                          'モバイル決済に対応しています。ウォレットとカード発行会社の対応状況をご確認ください。',
                        )
                      : localized(
                          context,
                          '모바일 세부 지원 정보 미확인',
                          'Mobile payment details have not been confirmed',
                          'モバイル決済の詳細は未確認です',
                        ),
                  style: const TextStyle(height: 1.6),
                ),
                if (line.data['mobileBrands'] != null)
                  Text(
                    localized(
                      context,
                      '확인된 모바일 브랜드: ${line.strings('mobileBrands').join(', ')}',
                      'Confirmed mobile brands: ${line.strings('mobileBrands').join(', ')}',
                      '確認済みのモバイル決済ブランド：${line.strings('mobileBrands').join('、')}',
                    ),
                    style: const TextStyle(height: 1.6),
                  ),
                for (final item in line.strings('unresolved'))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      localized(
                        context,
                        '미확인: $item',
                        'Unverified: ${contactlessEnglishUnresolved(item)}',
                        '未確認：${contactlessJapaneseUnresolved(item)}',
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _DetailExpansion(
              title: localized(
                context,
                '판단 근거 및 출처',
                'Evidence and sources',
                '根拠と出典',
              ),
              children: [
                Text(
                  localized(
                    context,
                    line.data['reason'] as String,
                    contactlessEnglishReason(line.status),
                    contactlessJapaneseReason(line.status),
                  ),
                  style: const TextStyle(height: 1.7),
                ),
                const SizedBox(height: 16),
                if (line.records('sources').isEmpty)
                  Text(
                    localized(
                      context,
                      '확보한 근거 정보가 부족해요.',
                      'No supporting sources were confirmed.',
                      '確認済みの出典はありません。',
                    ),
                  )
                else
                  ...line
                      .records('sources')
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            localized(
                              context,
                              '${s['title']}\n자료 확인일 ${s['date']}',
                              contactlessEnglishSource(s),
                              contactlessJapaneseSource(s),
                            ),
                            style: const TextStyle(height: 1.6),
                          ),
                        ),
                      ),
                Text(
                  localized(
                    context,
                    '지원 여부 확인일 ${line.data['checkedOn']}',
                    'Support checked on ${line.data['checkedOn']}',
                    '対応確認日：${line.data['checkedOn']}',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText(context),
                  ),
                ),
                if (line.data['effectiveOn'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      localized(
                        context,
                        '관련 안내 날짜: ${line.data['effectiveOn']}\n일부 도입·범위 변경 기준일일 수 있으며 역별 최초 시행일을 뜻하지 않아요.',
                        'Related announcement date: ${line.data['effectiveOn']}\nThis may refer to a partial rollout or coverage change, not each station’s launch date.',
                        '関連する発表日：${line.data['effectiveOn']}\n各駅の導入日ではなく、一部導入や対象範囲の変更を指す場合があります。',
                      ),
                      style: const TextStyle(fontSize: 12, height: 1.6),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              localized(
                context,
                attribution,
                contactlessEnglishAttribution,
                contactlessJapaneseAttribution,
              ),
              style: TextStyle(
                fontSize: 12,
                color: AppColors.mutedText(context),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailExpansion extends StatelessWidget {
  const _DetailExpansion({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      shape: const Border(),
      collapsedShape: const Border(),
      maintainState: true,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    ),
  );
}
