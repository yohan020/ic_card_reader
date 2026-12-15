import 'package:intl/intl.dart' show NumberFormat;
import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../card_reader/presentation/card_brand_name.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/main_page_header.dart';
import '../../card_reader/domain/raw_history_block.dart';
import '../../card_reader/domain/card_brand_identity.dart';
import '../../card_reader/presentation/widgets/card_brand_icon.dart';
import '../../issue_report/presentation/issue_report_page.dart';
import '../../issue_report/domain/issue_report_repository.dart';
import '../../station_resolver/domain/station_resolution.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../domain/amount_calculation.dart';
import '../domain/history_total.dart';
import '../domain/parsed_transit_history.dart';
import '../domain/transit_transaction_type.dart';
import '../data/history_csv_saver.dart';
import 'history_csv.dart';
import 'transaction_history_labels.dart';
import 'widgets/history_export_sheet.dart';
import 'widgets/history_station_map.dart';

class HistoryListPage extends StatefulWidget {
  const HistoryListPage({
    required this.histories,
    required this.currentBalance,
    required this.stationPairs,
    required this.onScan,
    super.key,
    this.issueReportRepository,
    this.transactionLocations = const {},
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
    this.brandIdentity,
    this.csvSaver = const AndroidHistoryCsvSaver(),
  });

  final List<ParsedTransitHistory> histories;
  final int? currentBalance;
  final CardBrandIdentity? brandIdentity;
  final Map<int, ResolvedStationPair> stationPairs;
  final VoidCallback onScan;
  final IssueReportRepository? issueReportRepository;
  final Map<int, StationResolution> transactionLocations;
  final StationNameDisplayMode stationNameDisplayMode;
  final HistoryCsvSaver csvSaver;

  @override
  State<HistoryListPage> createState() => _HistoryListPageState();
}

class _HistoryListPageState extends State<HistoryListPage> {
  _HistoryFilter _filter = _HistoryFilter.all;
  bool _totalExpanded = false;
  bool _exporting = false;
  bool _saving = false;

  Future<void> _exportCsv() async {
    if (_exporting || widget.histories.isEmpty) return;
    // Capture this card/session/settings before any dialog or platform await.
    final histories = List<ParsedTransitHistory>.of(widget.histories);
    final filtered = histories.where(_filter.matches).toList();
    final stationPairs = Map<int, ResolvedStationPair>.of(widget.stationPairs);
    final locations = Map<int, StationResolution>.of(
      widget.transactionLocations,
    );
    final mode = widget.stationNameDisplayMode;
    final l10n = strings(context);
    final saver = widget.csvSaver;
    setState(() => _exporting = true);
    try {
      final scope = await showHistoryExportSheet(
        context,
        allCount: histories.length,
        filteredCount: filtered.length,
        filterLabel: _filter.label(l10n),
      );
      if (scope == null || !mounted) return;
      setState(() => _saving = true);
      final bytes = createHistoryCsv(
        histories: scope == HistoryExportScope.all ? histories : filtered,
        stationPairs: stationPairs,
        transactionLocations: locations,
        stationNameDisplayMode: mode,
        l10n: l10n,
      );
      final now = DateTime.now();
      final filename =
          'ic-card-history-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch}.csv';
      final saved = await saver.save(filename: filename, bytes: bytes);
      if (mounted && saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings(context).exportCsvSaved)),
        );
      }
    } catch (_) {
      // Do not log card records, CSV bytes, provider URIs or native exceptions.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings(context).exportCsvFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.histories.where(_filter.matches).toList();
    final dateGroups = _groupByDate(filtered);

    final label = strings(context).exportCsv;
    final showCsvLabel = MediaQuery.textScalerOf(context).scale(14) <= 19;
    return AppPage(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Material(
          color: AppColors.hero(context),
          child: _HistoryInset(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MainPageHeader(
                    bottomSpacing: 6,
                    foregroundColor: Colors.white,
                    title: strings(context).history,
                    action: widget.histories.isEmpty
                        ? null
                        : Semantics(
                            container: true,
                            label: label,
                            button: true,
                            enabled: !_exporting,
                            onTap: _exporting ? null : _exportCsv,
                            excludeSemantics: true,
                            child: IconButton(
                              key: const ValueKey('history-export'),
                              tooltip: label,
                              onPressed: _exporting ? null : _exportCsv,
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white70,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              icon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_saving)
                                    const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.file_download_outlined,
                                      size: 22,
                                    ),
                                  if (showCsvLabel) ...[
                                    const SizedBox(width: 4),
                                    const Text(
                                      'CSV',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                  ),
                  _CurrentBalanceCard(
                    balance: widget.currentBalance,
                    brandIdentity: widget.brandIdentity,
                    isInitializationBalance:
                        widget.currentBalance != null &&
                        widget.histories.isEmpty,
                  ),
                ],
              ),
            ),
          ),
        ),
        _HistoryInset(
          child: _HistoryFilters(
            selected: _filter,
            onSelected: (filter) => setState(() {
              _filter = filter;
              _totalExpanded = false;
            }),
          ),
        ),
        if (filtered.isNotEmpty)
          _HistoryInset(
            child: _HistoryTotalCard(
              title: _filter.totalLabel(strings(context)),
              total: HistoryTotal.calculate(filtered, kind: _filter.totalKind),
              expanded: _totalExpanded,
              onToggle: () => setState(() => _totalExpanded = !_totalExpanded),
            ),
          ),
        if (widget.histories.isEmpty)
          _HistoryInset(
            child: _EmptyHistory(hasCardData: widget.currentBalance != null),
          )
        else if (filtered.isEmpty)
          _HistoryInset(
            child: Material(
              color: AppColors.panel(context),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 16,
                ),
                child: Text(
                  strings(context).noMatchingHistory,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          for (final group in dateGroups)
            _HistoryInset(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 4),
                    child: Semantics(
                      header: true,
                      child: Text(
                        group.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    key: ValueKey(
                      'history-date-group-${group.records.first.rawBlock.index}',
                    ),
                    child: Column(
                      children: [
                        for (final (index, history)
                            in group.records.indexed) ...[
                          if (index > 0) const Divider(height: 1),
                          _HistoryTile(
                            key: ValueKey(
                              'history-row-${history.rawBlock.index}',
                            ),
                            history: history,
                            stations:
                                widget.stationPairs[history.rawBlock.index],
                            transactionLocation: widget
                                .transactionLocations[history.rawBlock.index],
                            stationNameDisplayMode:
                                widget.stationNameDisplayMode,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HistoryDetailPage(
                                  history: history,
                                  stations: widget
                                      .stationPairs[history.rawBlock.index],
                                  transactionLocation:
                                      widget.transactionLocations[history
                                          .rawBlock
                                          .index],
                                  stationNameDisplayMode:
                                      widget.stationNameDisplayMode,
                                  issueReportRepository:
                                      widget.issueReportRepository,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

// Keep date rows, controls and the balance aligned without constraining the
// full-width colour behind the toolbar on tablets.
class _HistoryInset extends StatelessWidget {
  const _HistoryInset({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class _HistoryFilters extends StatefulWidget {
  const _HistoryFilters({required this.selected, required this.onSelected});
  final _HistoryFilter selected;
  final ValueChanged<_HistoryFilter> onSelected;

  @override
  State<_HistoryFilters> createState() => _HistoryFiltersState();
}

class _HistoryFiltersState extends State<_HistoryFilters>
    with SingleTickerProviderStateMixin {
  static final _noChipAnimation = ChipAnimationStyle(
    selectAnimation: AnimationStyle.noAnimation,
    avatarDrawerAnimation: AnimationStyle.noAnimation,
  );

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );
  final _start = List.filled(_HistoryFilter.values.length, 0.0);
  bool _reduceMotion = false;

  double _share(_HistoryFilter filter, _HistoryFilter selected) {
    final t = Curves.fastOutSlowIn.transform(_controller.value);
    return _start[filter.index] * (1 - t) + (filter == selected ? t : 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) _controller.value = 1;
  }

  @override
  void didUpdateWidget(_HistoryFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected || _reduceMotion) return;
    // A new tap redistributes the same 20dp, even mid-transition.
    for (final filter in _HistoryFilter.values) {
      _start[filter.index] = _share(filter, oldWidget.selected);
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final count = _HistoryFilter.values.length;
        // Reserve room for one check across the row, not inside the label.
        const checkSpace = 20.0;
        final slot =
            ((constraints.maxWidth - gap * (count - 1) - checkSpace) / count)
                .clamp(48.0, 136.0);
        final selectedInk = AppColors.isDark(context)
            ? AppColors.ink
            : Colors.white;
        final idleInk = AppColors.mutedText(context);
        final idleFill = AppColors.panel(context);
        final accent = AppColors.accent(context);
        Widget chip(_HistoryFilter filter) {
          final share = _share(filter, widget.selected);
          final highlighted = share >= .5;
          final ink = highlighted ? selectedInk : idleInk;
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: FilterChip(
              // Material's built-in check retracts faster than it expands.
              showCheckmark: false,
              chipAnimationStyle: _noChipAnimation,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (share > 0)
                    SizedBox(
                      width: checkSpace * share,
                      child: Opacity(
                        // Fade through zero so two checks never read as selected.
                        opacity: (share * 2 - 1).clamp(0.0, 1.0),
                        child: Icon(
                          Icons.check_rounded,
                          size: 16 * share,
                          color: ink,
                        ),
                      ),
                    ),
                  ConstrainedBox(
                    constraints: BoxConstraints(minWidth: slot - 12),
                    child: Text(
                      filter.label(strings(context)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              selected: widget.selected == filter,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              color: WidgetStatePropertyAll(
                Color.lerp(idleFill, accent, share),
              ),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              labelStyle: TextStyle(
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
                fontSize: 14,
                color: ink,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
              onSelected: (_) => widget.onSelected(filter),
            ),
          );
        }

        // Keep the original horizontal filter strip for longer translations.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              children: [
                for (final filter in _HistoryFilter.values) ...[
                  if (filter.index != 0) const SizedBox(width: gap),
                  chip(filter),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _HistoryDateGroup {
  _HistoryDateGroup(this.label, ParsedTransitHistory first) : records = [first];

  final String label;
  final List<ParsedTransitHistory> records;
}

/// Group adjacent calendar dates without sorting or changing card record order.
/// Unknown dates retain their existing label, never borrowing a nearby date.
List<_HistoryDateGroup> _groupByDate(List<ParsedTransitHistory> histories) {
  final groups = <_HistoryDateGroup>[];
  for (final history in histories) {
    final label = formatDate(history.usageDate);
    if (groups.isEmpty || groups.last.label != label) {
      groups.add(_HistoryDateGroup(label, history));
    } else {
      groups.last.records.add(history);
    }
  }
  return groups;
}

class _HistoryTotalCard extends StatelessWidget {
  const _HistoryTotalCard({
    required this.title,
    required this.total,
    required this.expanded,
    required this.onToggle,
  });

  final String title;
  final HistoryTotal total;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final unidentified = total.kind == HistoryTotalKind.unidentified;
    final isCharge = total.kind == HistoryTotalKind.charge;
    final explanation = unidentified
        ? strings(context).unknownTotalExplanation
        : isCharge
        ? strings(context).topUpTotalExplanation
        : strings(context).spendingTotalExplanation;
    return Material(
      key: const ValueKey('history-filter-total'),
      color: AppColors.panel(context),
      borderRadius: BorderRadius.circular(14),
      child: Semantics(
        button: true,
        expanded: expanded,
        child: InkWell(
          key: const ValueKey('history-filter-total-toggle'),
          onTap: onToggle,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: _HistoryTotalTransition(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        unidentified
                            ? Icons.help_outline_rounded
                            : Icons.calculate_outlined,
                        size: 18,
                        color: AppColors.accent(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (unidentified)
                        Expanded(
                          child: Text(
                            strings(
                              context,
                            ).unknownRecordCount(total.recordCount),
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else if (total.amount != null)
                        Expanded(
                          child: Text(
                            yen(total.amount!),
                            key: const ValueKey('history-filter-total-amount'),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isCharge
                                  ? AppColors.positive(context)
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        key: const ValueKey('history-filter-total-chevron'),
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  if (!unidentified && total.amount == null) ...[
                    const SizedBox(height: 7),
                    Text(
                      isCharge
                          ? strings(context).noTopUpTotal
                          : strings(context).noSpendingTotal,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (expanded) ...[
                    const Divider(height: 24),
                    if (!unidentified)
                      Text(
                        strings(
                          context,
                        ).totalCount(total.includedCount, total.excludedCount),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      strings(context).recentTotalHint(explanation),
                      key: const ValueKey('history-filter-total-details'),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTotalTransition extends StatelessWidget {
  const _HistoryTotalTransition({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          curve: Curves.easeInOut,
          child: child,
        );
}

class _CurrentBalanceCard extends StatelessWidget {
  const _CurrentBalanceCard({
    required this.balance,
    required this.isInitializationBalance,
    this.brandIdentity,
  });

  final int? balance;
  final bool isInitializationBalance;
  final CardBrandIdentity? brandIdentity;

  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    final balanceLabel = brandIdentity?.label == null
        ? l10n.currentBalance
        : l10n.currentBrandBalance(cardBrandName(brandIdentity!, l10n));
    final basis = balance == null
        ? l10n.balanceAfterScan
        : isInitializationBalance
        ? l10n.initialBalanceBasis
        : l10n.latestBalanceBasis;
    final card = CardBrandIcon(identity: brandIdentity, prominent: true);

    return OverflowBar(
      key: const ValueKey('history-current-balance'),
      alignment: MainAxisAlignment.spaceBetween,
      spacing: 12,
      overflowSpacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              balanceLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              balance == null ? '—' : yen(balance!),
              key: const ValueKey('history-current-balance-amount'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w600,
                height: 1.15,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              basis,
              style: const TextStyle(
                color: AppColors.skySoft,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ],
        ),
        if (brandIdentity == null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: card,
          )
        else
          card,
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.hasCardData});

  final bool hasCardData;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.panel(context),
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 34),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 46,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 14),
          Text(
            hasCardData
                ? strings(context).noDisplayableHistory
                : strings(context).noHistoryYet,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            hasCardData
                ? strings(context).initialBalanceOnly
                : strings(context).scanFromHome,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.history,
    required this.onTap,
    super.key,
    this.stations,
    this.transactionLocation,
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
  });

  final ParsedTransitHistory history;
  final ResolvedStationPair? stations;
  final StationResolution? transactionLocation;
  final StationNameDisplayMode stationNameDisplayMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    final type = history.transactionType;
    final colors = _typeColors(type, Theme.of(context).brightness);
    final typeName = transactionTypeLabel(history, l10n);
    final summary = _routeSummary(
      l10n,
      history,
      stations,
      transactionLocation,
      stationNameDisplayMode,
    );
    final status = history.amountCalculation.status;
    final unavailable = status == AmountCalculationStatus.unavailable;
    final muted = AppColors.mutedText(context);
    final metaStyle = TextStyle(color: muted, fontSize: 13, height: 1.35);
    final amount = Text(
      _amountText(history.amountCalculation, l10n),
      textAlign: TextAlign.end,
      style: TextStyle(
        fontWeight: unavailable ? FontWeight.w500 : FontWeight.w700,
        fontSize: unavailable ? 14 : 17,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: unavailable
            ? muted
            : type == TransitTransactionType.charge
            ? AppColors.positive(context)
            : Theme.of(context).colorScheme.onSurface,
      ),
    );
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          summary,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 3),
        Wrap(
          spacing: 10,
          runSpacing: 2,
          children: [
            Text(l10n.balanceValue(yen(history.balance)), style: metaStyle),
            if (typeName != summary) Text(typeName, style: metaStyle),
          ],
        ),
      ],
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              key: ValueKey('history-type-icon-${history.rawBlock.index}'),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(_typeIcon(type), size: 20, color: colors.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 210 ||
                      MediaQuery.textScalerOf(context).scale(15) > 19;
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        description,
                        const SizedBox(height: 5),
                        Align(alignment: Alignment.centerRight, child: amount),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 2, child: description),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: amount,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HistoryDetailPage extends StatelessWidget {
  const HistoryDetailPage({
    required this.history,
    super.key,
    this.stations,
    this.transactionLocation,
    this.issueReportRepository,
    this.stationNameDisplayMode = StationNameDisplayMode.japanese,
  });

  final ParsedTransitHistory history;
  final ResolvedStationPair? stations;
  final StationResolution? transactionLocation;
  final IssueReportRepository? issueReportRepository;
  final StationNameDisplayMode stationNameDisplayMode;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final type = history.transactionType;
    final rail = type == TransitTransactionType.rail;
    final charge = type == TransitTransactionType.charge;
    final purchase = type == TransitTransactionType.purchase;
    final combined = purchase && isCashCombinedPurchase(history);
    final calculation = history.amountCalculation;
    final unavailable =
        calculation.status == AmountCalculationStatus.unavailable;
    final muted = AppColors.mutedText(context);
    final paper = AppColors.isDark(context)
        ? AppColors.darkPanel
        : Colors.white;
    final formatter = NumberFormat.decimalPattern('en_US');
    String money(int value) => '¥${formatter.format(value)}';
    final date = history.usageDate;
    final time = history.transactionDateTime;
    final amount = Text(
      _amountText(calculation, l, format: money),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontSize: calculation.isResolved ? 40 : 18,
        height: 1.18,
        fontWeight: calculation.isResolved ? FontWeight.w700 : FontWeight.w500,
        color: !calculation.isResolved
            ? muted
            : charge
            ? AppColors.positive(context)
            : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final details = <Widget>[
      if (type == TransitTransactionType.bus)
        _ReceiptField(
          Icons.directions_bus_outlined,
          l.busOperator,
          busOperatorLabel(history, l),
        ),
      if (combined)
        _ReceiptField(
          Icons.account_balance_wallet_outlined,
          l.paymentMethod,
          l.combinedCash,
        ),
      if (charge)
        _ReceiptField(
          Icons.confirmation_number_outlined,
          l.topUpMethod,
          chargeMethodLabel(history, l),
        ),
      if (charge || type == TransitTransactionType.gateWindowProcessing)
        _ReceiptField(
          Icons.location_on_outlined,
          charge ? l.topUpLocation : l.processingLocation,
          chargeLocationDetail(
            history,
            l10n: l,
            transactionLocation: transactionLocation,
            stationNameDisplayMode: stationNameDisplayMode,
          ),
        ),
      if (type == TransitTransactionType.gateWindowProcessing)
        _ReceiptField(Icons.info_outline, l.processingDetail, l.unknown),
    ];
    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(backgroundColor: paper, title: Text(l.historyDetail)),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          key: const ValueKey('receipt-scroll'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverList.list(
                children: [
                  Center(child: _DetailTypeBadge(history: history)),
                  const SizedBox(height: 14),
                  if (calculation.isResolved)
                    Center(
                      child: FittedBox(fit: BoxFit.scaleDown, child: amount),
                    )
                  else
                    amount,
                  const SizedBox(height: 10),
                  DefaultTextStyle.merge(
                    style: TextStyle(fontSize: 14, height: 1.4, color: muted),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      children: [
                        Text(
                          date == null
                              ? localized(
                                  context,
                                  '날짜 확인 불가',
                                  'Date unavailable',
                                  '日付不明',
                                )
                              : formatDate(date),
                        ),
                        if (purchase && time != null) ...[
                          const Text('·'),
                          Text(_formatTime(time)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    key: const ValueKey('receipt-balance'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          charge
                              ? localized(
                                  context,
                                  '충전 후 잔액',
                                  'Balance after top-up',
                                  'チャージ後残高',
                                )
                              : l.balanceAfterLabel,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: muted,
                          ),
                        ),
                        SelectableText(
                          money(history.balance),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (unavailable) ...[
                    const SizedBox(height: 14),
                    NoticeBanner(
                      title: l.cantCalculateAmount,
                      text: history.rawBlock.format == HistoryRecordFormat.ica
                          ? l.icaZeroAmount
                          : _amountUnavailableExplanation(calculation, l),
                    ),
                  ],
                  if (rail) ...[
                    const SizedBox(height: 20),
                    _RouteSummaryPanel(
                      stations: stations,
                      mode: stationNameDisplayMode,
                    ),
                    if (!_bothStationsResolved(stations)) ...[
                      const SizedBox(height: 14),
                      NoticeBanner(
                        title: _hasMultipleCandidates(stations)
                            ? l.multipleStationCandidates
                            : l.stationInfoNeedsReview,
                        text: _hasMultipleCandidates(stations)
                            ? l.multipleStationHint
                            : l.stationInfoNeedsReviewHint,
                        tone: NoticeTone.warning,
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    HistoryStationMap(
                      stations: stations,
                      displayMode: stationNameDisplayMode,
                    ),
                    const SizedBox(height: 6),
                    ExpansionTile(
                      key: const PageStorageKey('receipt-station-codes'),
                      tilePadding: EdgeInsets.zero,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      minTileHeight: 48,
                      leading: const Icon(Icons.tag_rounded, size: 19),
                      title: Text(
                        localized(context, '역 코드', 'Station codes', '駅コード'),
                        style: TextStyle(
                          color: muted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: [
                        // SelectableText scroll offsets must not share the tile's boolean state.
                        DetailLine(
                          key: const PageStorageKey('receipt-boarding-code'),
                          label: l.boardingStation,
                          value: _boardingCode(history),
                          monospace: true,
                        ),
                        DetailLine(
                          key: const PageStorageKey('receipt-alighting-code'),
                          label: l.alightingStation,
                          value: _alightingCode(history),
                          monospace: true,
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                  ],
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final field in details) ...[
                      field,
                      const Divider(height: 1),
                    ],
                  ],
                  if (combined &&
                      calculation.status == AmountCalculationStatus.calculated)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 17, color: muted),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              localized(
                                context,
                                'IC카드로 결제한 금액만 표시했어요.',
                                'Only the amount paid with the IC card is shown.',
                                'ICカードで支払った金額のみ表示しています。',
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: TextButton.icon(
                    key: const ValueKey('receipt-report'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => IssueReportPage(
                          history: history,
                          stations: stations,
                          transactionLocation: transactionLocation,
                          repository: issueReportRepository,
                        ),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: muted,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.flag_outlined, size: 17),
                    label: Text(
                      l.reportTransaction,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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

class _ReceiptField extends StatelessWidget {
  const _ReceiptField(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedText(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: muted),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(color: muted, fontSize: 15),
                ),
              ),
            ],
          ),
          SelectableText(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _DetailTypeBadge extends StatelessWidget {
  const _DetailTypeBadge({required this.history});
  final ParsedTransitHistory history;

  @override
  Widget build(BuildContext context) {
    final type = history.transactionType;
    final colors = _typeColors(type, Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_typeIcon(type), size: 18, color: colors.foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                transactionTypeLabel(history, strings(context)),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteSummaryPanel extends StatelessWidget {
  const _RouteSummaryPanel({required this.stations, required this.mode});
  final ResolvedStationPair? stations;
  final StationNameDisplayMode mode;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    final labelHeight = MediaQuery.textScalerOf(context).scale(13) * 1.3 + 8;
    Widget point(StationRecord? station, String label, bool boarding) {
      final japanese = station?.stationName;
      final english = station?.stationNameEnglish?.trim();
      final korean = station?.stationNameKorean;
      final (name, secondary) = switch (mode) {
        StationNameDisplayMode.both when korean != null && korean.isNotEmpty =>
          (korean, japanese),
        StationNameDisplayMode.japaneseEnglish
            when japanese != null &&
                english != null &&
                english.isNotEmpty &&
                english != japanese =>
          (japanese, english),
        _ => (
          station == null
              ? strings(context).stationNotRegistered
              : displayStationName(
                  japanese: station.stationName,
                  korean: korean,
                  english: english,
                  mode: mode,
                ),
          null,
        ),
      };
      final line = station == null
          ? ''
          : [
              stations?.routeLineName == null
                  ? station.operatorName
                  : stations?.routeOperatorName ?? station.operatorName,
              stations?.routeLineName ?? station.lineName,
            ].where((s) => s.isNotEmpty).join(' · ');
      return Stack(
        children: [
          Positioned(
            left: 6,
            width: 2,
            top: boarding ? labelHeight / 2 : 0,
            bottom: boarding ? 0 : null,
            height: boarding ? null : labelHeight / 2,
            child: ColoredBox(color: accent),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: boarding ? 18 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: labelHeight,
                  child: Center(
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accent, width: 3),
                        color: boarding
                            ? Theme.of(context).scaffoldBackgroundColor
                            : accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final tag = Container(
                        decoration: BoxDecoration(
                          color: AppColors.softSurface(context),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      );
                      final stationInfo = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 7,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.38,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (secondary != null)
                                Text(
                                  secondary,
                                  style: TextStyle(fontSize: 14, color: muted),
                                ),
                            ],
                          ),
                          if (line.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              line,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: muted,
                              ),
                            ),
                          ],
                        ],
                      );
                      if (MediaQuery.textScalerOf(context).scale(14) > 20 ||
                          box.maxWidth < 220) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            tag,
                            const SizedBox(height: 5),
                            stationInfo,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          tag,
                          const SizedBox(width: 10),
                          Expanded(child: stationInfo),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        point(stations?.boarding.station, strings(context).boarding, true),
        point(stations?.alighting.station, strings(context).alighting, false),
      ],
    );
  }
}

enum _HistoryFilter { all, transport, purchase, charge, unknown }

extension on _HistoryFilter {
  HistoryTotalKind get totalKind => switch (this) {
    _HistoryFilter.charge => HistoryTotalKind.charge,
    _HistoryFilter.unknown => HistoryTotalKind.unidentified,
    _ => HistoryTotalKind.spending,
  };

  String totalLabel(AppLocalizations l10n) => switch (this) {
    _HistoryFilter.all => l10n.spendingTotal,
    _HistoryFilter.transport => l10n.spendingTotal,
    _HistoryFilter.purchase => l10n.spendingTotal,
    _HistoryFilter.charge => l10n.topUpTotal,
    _HistoryFilter.unknown => l10n.unknownRecords,
  };

  String label(AppLocalizations l10n) => switch (this) {
    _HistoryFilter.all => l10n.all,
    _HistoryFilter.transport => l10n.transport,
    _HistoryFilter.purchase => l10n.purchases,
    _HistoryFilter.charge => l10n.topUp,
    _HistoryFilter.unknown => l10n.unconfirmed,
  };

  bool matches(ParsedTransitHistory history) => switch (this) {
    _HistoryFilter.all => true,
    _HistoryFilter.transport =>
      history.transactionType == TransitTransactionType.rail ||
          history.transactionType == TransitTransactionType.bus ||
          history.transactionType ==
              TransitTransactionType.gateWindowProcessing,
    _HistoryFilter.purchase =>
      history.transactionType == TransitTransactionType.purchase,
    _HistoryFilter.charge =>
      history.transactionType == TransitTransactionType.charge,
    _HistoryFilter.unknown =>
      history.transactionType == TransitTransactionType.unknown,
  };
}

IconData _typeIcon(TransitTransactionType type) => switch (type) {
  TransitTransactionType.rail => Icons.train_outlined,
  TransitTransactionType.bus => Icons.directions_bus_rounded,
  TransitTransactionType.purchase => Icons.shopping_bag_outlined,
  TransitTransactionType.charge => Icons.add_circle_outline_rounded,
  TransitTransactionType.gateWindowProcessing => Icons.meeting_room_outlined,
  TransitTransactionType.refund => Icons.currency_yen_rounded,
  TransitTransactionType.adjustment => Icons.tune_rounded,
  TransitTransactionType.unknown => Icons.help_outline_rounded,
};

({Color background, Color foreground}) _typeColors(
  TransitTransactionType type,
  Brightness brightness,
) {
  final colors = switch (type) {
    TransitTransactionType.rail => (
      background: const Color(0xFFEAF1FF),
      foreground: AppColors.skyDark,
    ),
    TransitTransactionType.bus => (
      background: const Color(0xFFE1F1FD),
      foreground: const Color(0xFF12578D),
    ),
    TransitTransactionType.purchase => (
      background: const Color(0xFFFFF1DD),
      foreground: const Color(0xFF97501A),
    ),
    TransitTransactionType.charge => (
      background: const Color(0xFFDEF7EC),
      foreground: const Color(0xFF08775D),
    ),
    TransitTransactionType.gateWindowProcessing => (
      background: const Color(0xFFE8EEF9),
      foreground: const Color(0xFF4A67A1),
    ),
    TransitTransactionType.refund => (
      background: const Color(0xFFFCE8EC),
      foreground: const Color(0xFFA13A50),
    ),
    TransitTransactionType.adjustment => (
      background: const Color(0xFFEDE7FB),
      foreground: const Color(0xFF7656C4),
    ),
    TransitTransactionType.unknown => (
      background: const Color(0xFFF3F6FB),
      foreground: const Color(0xFF536781),
    ),
  };
  if (brightness == Brightness.light) return colors;
  return (
    background: colors.foreground.withValues(alpha: .22),
    foreground: Color.lerp(colors.foreground, Colors.white, .60)!,
  );
}

String _amountText(
  AmountCalculation calculation,
  AppLocalizations l10n, {
  String Function(int) format = yen,
}) => switch (calculation.status) {
  AmountCalculationStatus.calculated =>
    calculation.amount == 0 ? format(0) : '-${format(calculation.amount!)}',
  AmountCalculationStatus.balanceIncrease => '+${format(calculation.amount!)}',
  AmountCalculationStatus.unavailable => l10n.unavailableAmount,
  AmountCalculationStatus.suspicious => l10n.checkAmount,
};

String _amountUnavailableExplanation(
  AmountCalculation calculation,
  AppLocalizations l10n,
) => switch (calculation.unavailableReason) {
  AmountUnavailableReason.noOlderRecord => l10n.oldestRecord,
  AmountUnavailableReason.balanceDidNotDecrease => l10n.noDecrease,
  null => l10n.notEnoughBalances,
};

String _boardingCode(ParsedTransitHistory history) =>
    '${hexByte(history.regionCode)}-${hexByte(history.boardingLineCode)}-${hexByte(history.boardingStationCode)}';
String _alightingCode(ParsedTransitHistory history) =>
    '${hexByte(history.regionCode)}-${hexByte(history.alightingLineCode)}-${hexByte(history.alightingStationCode)}';
String _routeSummary(
  AppLocalizations l10n,
  ParsedTransitHistory history,
  ResolvedStationPair? stations,
  StationResolution? transactionLocation,
  StationNameDisplayMode stationNameDisplayMode,
) => switch (history.transactionType) {
  TransitTransactionType.rail =>
    '${_displayStation(stations?.boarding, _boardingCode(history), stationNameDisplayMode, l10n)}'
        '  →  '
        '${_displayStation(stations?.alighting, _alightingCode(history), stationNameDisplayMode, l10n)}',
  TransitTransactionType.bus => history.busOperatorName ?? l10n.unknownBus,
  TransitTransactionType.purchase => purchaseSummary(history, l10n),
  TransitTransactionType.charge => chargeSummary(
    history,
    l10n: l10n,
    transactionLocation: transactionLocation,
    stationNameDisplayMode: stationNameDisplayMode,
  ),
  TransitTransactionType.gateWindowProcessing => gateWindowSummary(
    history,
    l10n: l10n,
    transactionLocation: transactionLocation,
    stationNameDisplayMode: stationNameDisplayMode,
  ),
  TransitTransactionType.refund => l10n.refund,
  TransitTransactionType.adjustment => l10n.adjustment,
  TransitTransactionType.unknown => l10n.unknownTransactionSummary,
};

String _formatTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}:'
    '${value.second.toString().padLeft(2, '0')}';

String _displayStation(
  StationResolution? resolution,
  String fallbackCode,
  StationNameDisplayMode mode,
  AppLocalizations l10n,
) {
  final station = resolution?.station;
  return station == null
      ? l10n.stationUnavailable
      : displayStationName(
          japanese: station.stationName,
          korean: station.stationNameKorean,
          english: station.stationNameEnglish,
          mode: mode,
        );
}

bool _bothStationsResolved(ResolvedStationPair? stations) =>
    stations?.boarding.isResolved == true &&
    stations?.alighting.isResolved == true;

bool _hasMultipleCandidates(ResolvedStationPair? stations) =>
    stations?.boarding.strategy == StationMatchStrategy.multipleCandidates ||
    stations?.alighting.strategy == StationMatchStrategy.multipleCandidates;
