import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_ui.dart';
import '../../issue_report/domain/issue_report_repository.dart';
import '../../station_resolver/data/asset_station_database.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../../station_resolver/domain/station_resolution.dart';
import '../../transaction_history/data/transit_history_parser.dart';
import '../../transaction_history/domain/transit_transaction_type.dart';
import '../../transaction_history/presentation/history_pages.dart';
import '../domain/card_brand_identity.dart';
import '../domain/card_comparison_session.dart';
import '../domain/card_reader.dart';
import '../domain/card_scan_result.dart';
import 'scan_guidance.dart';
import 'card_brand_name.dart';
import 'widgets/card_brand_icon.dart';
import 'widgets/card_comparison_clear_dialog.dart';
import 'widgets/card_comparison_exit_dialog.dart';

enum _CardAction { rename, rescan, remove }

class CardComparisonPage extends StatefulWidget {
  const CardComparisonPage({
    required this.reader,
    required this.stationDatabase,
    required this.stationNameDisplayMode,
    required this.scanScreenBuilder,
    this.issueReportRepository,
    super.key,
  });
  final CardReader reader;
  final Future<AssetStationDatabase> stationDatabase;
  final StationNameDisplayMode stationNameDisplayMode;
  final IssueReportRepository? issueReportRepository;
  final Widget Function(VoidCallback onCancel) scanScreenBuilder;

  @override
  State<CardComparisonPage> createState() => _CardComparisonPageState();
}

class _CardComparisonPageState extends State<CardComparisonPage> {
  final _session = CardComparisonSession();
  bool _busy = false;
  bool _scanning = false;
  bool _cancelled = false;
  bool _allowExit = false;
  bool _exitPromptOpen = false;

  @override
  void dispose() {
    _cancelled = true;
    if (_busy) unawaited(widget.reader.cancel().catchError((Object _) {}));
    _session.dispose();
    super.dispose();
  }

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _scan({int? replacingId}) async {
    if (_busy) return;
    final reader = widget.reader;
    if (reader is! ComparisonCardReader) {
      _notice(strings(context).comparisonUnavailable);
      return;
    }
    setState(() {
      _busy = true;
      _scanning = true;
      _cancelled = false;
    });
    CardScanFailureKind? failure;
    try {
      final result = await (reader as ComparisonCardReader).scanForComparison(
        sessionKey: _session.sessionKey,
      );
      if (!mounted || _cancelled) return;
      final before = _session.cards.length;
      final card = _session.accept(result, replacingId: replacingId);
      final displayName = _cardDisplayName(card, strings(context));
      _notice(
        before == _session.cards.length
            ? strings(context).comparisonUpdated(displayName)
            : strings(context).comparisonAdded(displayName),
      );
    } on CardComparisonException catch (error) {
      if (mounted && !_cancelled) {
        final l10n = strings(context);
        _notice(switch (error.kind) {
          CardComparisonFailure.unidentified => l10n.comparisonUnidentified,
          CardComparisonFailure.balanceUnavailable =>
            l10n.comparisonBalanceUnavailable,
          CardComparisonFailure.differentCard => l10n.comparisonDifferentCard,
          CardComparisonFailure.limit => l10n.comparisonAtLimit,
        });
      }
    } on CardScanException catch (error) {
      if (!_cancelled && error.kind != CardScanFailureKind.cancelled) {
        failure = error.kind;
      }
    } catch (_) {
      if (!_cancelled) failure = CardScanFailureKind.unknown;
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _scanning = false;
        });
      }
    }
    if (!mounted || failure == null) return;
    CardReaderAvailability availability;
    try {
      availability = await widget.reader.checkAvailability();
    } catch (_) {
      availability = CardReaderAvailability.unknown;
    }
    if (!mounted) return;
    final action = await showScanFailure(
      context,
      kind: failure,
      availability: availability,
    );
    if (!mounted) return;
    if (action == ScanFailureAction.retry) {
      await _scan(replacingId: replacingId);
    } else if (action == ScanFailureAction.help) {
      await showScanHelp(context);
    } else if (action == ScanFailureAction.settings) {
      try {
        if (!await widget.reader.openNfcSettings() && mounted) {
          _notice(strings(context).checkNfcSettings);
        }
      } catch (_) {
        if (mounted) _notice(strings(context).checkNfcSettings);
      }
    }
  }

  Future<void> _cancel() async {
    if (!_busy || _cancelled) return;
    _cancelled = true;
    try {
      await widget.reader.cancel();
    } catch (_) {
      if (mounted) _notice(strings(context).scanStillEnding);
    }
  }

  Future<bool> _confirmExit() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => const CardComparisonExitDialog(),
        ) ??
        false;
  }

  Future<void> _leave() async {
    if (_exitPromptOpen) return;
    if (_busy) {
      await _cancel();
      return;
    }
    _exitPromptOpen = true;
    final leave = _session.cards.isEmpty || await _confirmExit();
    _exitPromptOpen = false;
    if (!mounted || !leave) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => _allowExit = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _rename(ComparedCard card) async {
    final controller = TextEditingController(
      text: _cardDisplayName(card, strings(context)),
    );
    final formKey = GlobalKey<FormState>();
    ModalRoute<dynamic>? dialogRoute;
    try {
      final name = await showDialog<String>(
        context: context,
        builder: (context) {
          dialogRoute = ModalRoute.of(context);
          return AlertDialog(
            title: Text(strings(context).renameCard),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: controller,
                maxLength: 24,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: strings(context).cardName,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? strings(context).enterCardName
                    : null,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(strings(context).cancel),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context, controller.text.trim());
                  }
                },
                child: Text(strings(context).saveName),
              ),
            ],
          );
        },
      );
      if (mounted && name != null) {
        setState(() => _session.rename(card.id, name));
      }
    } finally {
      // Wait for the closing route to release its text field before disposal.
      await dialogRoute?.completed;
      controller.dispose();
    }
  }

  Future<void> _details(ComparedCard card) async {
    final rescan = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _ComparisonHistoryPage(
          card: card,
          stationDatabase: widget.stationDatabase,
          stationNameDisplayMode: widget.stationNameDisplayMode,
          issueReportRepository: widget.issueReportRepository,
        ),
      ),
    );
    if (mounted && rescan == true) await _scan(replacingId: card.id);
  }

  void _help() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings(context).compareBalances,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(strings(context).comparisonHelpHint),
            ],
          ),
        ),
      ),
    );
  }

  _BalanceOrder _order = _BalanceOrder.added;
  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const CardComparisonClearDialog(),
    );
    if (confirmed != true || !mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _session.clear();
      _order = _BalanceOrder.added;
    });
  }

  Widget _list(List<ComparedCard> cards) {
    final ordered = cards.toList();
    if (_order != _BalanceOrder.added) {
      ordered.sort((a, b) {
        final diff = a.balance.compareTo(b.balance);
        if (diff == 0) return a.id.compareTo(b.id);
        return _order == _BalanceOrder.high ? -diff : diff;
      });
    }
    final total = cards.fold<int>(0, (sum, c) => sum + c.balance);
    final peak = cards.map((c) => c.balance).reduce((a, b) => a > b ? a : b);
    final muted = AppColors.mutedText(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
      children: [
        _TotalBanner(cards.length, total),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              strings(context).comparingCount(cards.length),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            PopupMenuButton<_BalanceOrder>(
              key: const ValueKey('comparison-sort'),
              enabled: !_busy,
              tooltip: localized(context, '카드 정렬', 'Sort cards', '並べ替え'),
              initialValue: _order,
              onSelected: (order) => setState(() => _order = order),
              itemBuilder: (context) => [
                for (final order in _BalanceOrder.values)
                  PopupMenuItem(
                    value: order,
                    child: Text(order.label(context)),
                  ),
              ],
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_vert_rounded, color: muted, size: 18),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _order.label(context),
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                    ),
                    Icon(Icons.expand_more_rounded, color: muted, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
        for (final card in ordered)
          Container(
            key: ValueKey('compared-card-${card.id}'),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outline(context)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _busy ? null : () => _details(card),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 83),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _ComparedCardSummary(
                        card: card,
                        highest: cards.length > 1 && card.balance == peak,
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<_CardAction>(
                  tooltip: strings(
                    context,
                  ).cardMenu(_cardDisplayName(card, strings(context))),
                  enabled: !_busy,
                  onSelected: (action) async {
                    switch (action) {
                      case _CardAction.rename:
                        await _rename(card);
                      case _CardAction.rescan:
                        await _scan(replacingId: card.id);
                      case _CardAction.remove:
                        setState(() {
                          _session.remove(card.id);
                          if (_session.cards.isEmpty) {
                            _order = _BalanceOrder.added;
                          }
                        });
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _CardAction.rename,
                      child: Text(strings(context).rename),
                    ),
                    PopupMenuItem(
                      value: _CardAction.rescan,
                      child: Text(strings(context).scanAgain),
                    ),
                    PopupMenuItem(
                      value: _CardAction.remove,
                      child: Text(strings(context).delete),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                strings(context).tapCardHistory,
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _clear,
              style: TextButton.styleFrom(foregroundColor: muted),
              child: Text(strings(context).deleteAll),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = _session.cards;
    final empty = cards.isEmpty;
    final surface = AppColors.toolRegionBackground(context);
    return PopScope<void>(
      canPop: _allowExit || (!_busy && _session.cards.isEmpty),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_leave());
      },
      child: _scanning
          ? widget.scanScreenBuilder(() => unawaited(_cancel()))
          : Scaffold(
              backgroundColor: surface,
              appBar: AppBar(
                backgroundColor: surface,
                surfaceTintColor: Colors.transparent,
                title: Text(strings(context).compareBalances),
                leading: IconButton(
                  onPressed: _leave,
                  tooltip: strings(context).exitComparison,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                actions: [
                  IconButton(
                    onPressed: _help,
                    tooltip: strings(context).comparisonHelp,
                    icon: const Icon(Icons.help_outline_rounded),
                  ),
                ],
              ),

              body: SafeArea(
                bottom: false,
                child: empty ? const _ComparisonEmpty() : _list(cards),
              ),
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(
                    top: BorderSide(color: AppColors.outline(context)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                    child: cards.length >= CardComparisonSession.maxCards
                        ? Text(
                            strings(context).comparisonLimit,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.mutedText(context),
                            ),
                          )
                        : FilledButton.icon(
                            key: const ValueKey('comparison-add'),
                            onPressed: _busy ? null : () => _scan(),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(
                              empty
                                  ? localized(
                                      context,
                                      '첫 번째 카드 추가',
                                      'Add first card',
                                      '最初のカードを追加',
                                    )
                                  : strings(context).addCard,
                              textAlign: TextAlign.center,
                            ),
                          ),
                  ),
                ),
              ),
            ),
    );
  }
}

enum _BalanceOrder {
  added,
  high,
  low;

  String label(BuildContext context) => switch (this) {
    added => localized(context, '추가순', 'Order added', '追加順'),
    high => localized(context, '잔액 높은 순', 'Highest first', '残高が多い順'),
    low => localized(context, '잔액 낮은 순', 'Lowest first', '残高が少ない順'),
  };
}

final _balanceFormat = NumberFormat('#,##0', 'en_US');
String _balance(int value) => '¥${_balanceFormat.format(value)}';

class _CardFan extends StatelessWidget {
  const _CardFan({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    Widget face(
      CardBrandIdentity brand,
      double left,
      double top,
      double angle,
    ) => Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                offset: Offset(0, 4),
                color: Color(0x260D2341),
              ),
            ],
          ),
          child: CardBrandIcon(identity: brand, prominent: true),
        ),
      ),
    );
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: compact ? 201 : 245,
          height: compact ? 170 : 148,
          child: Stack(
            children: [
              face(
                CardBrandIdentity.icoca,
                compact ? 50 : 16,
                compact ? 19 : 24,
                compact ? -.26 : -.32,
              ),
              face(
                CardBrandIdentity.pasmo,
                compact ? 35 : 101,
                compact ? 54 : 23,
                compact ? -.12 : .26,
              ),
              face(
                CardBrandIdentity.suicaFamily,
                compact ? 19 : 58,
                compact ? 89 : 53,
                compact ? -.05 : 0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonEmpty extends StatelessWidget {
  const _ComparisonEmpty();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: size.maxHeight,
          minWidth: size.maxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 208, child: _CardFan()),
              const SizedBox(height: 20),
              Text(
                localized(
                  context,
                  '어떤 카드에 잔액이 많을까요?',
                  'Which card has the most left?',
                  '残高が一番多いカードは？',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                localized(
                  context,
                  '카드를 한 장씩 스캔해 주세요.\n최대 10장까지 비교할 수 있어요.',
                  'Scan one card at a time.\nCompare up to 10 cards.',
                  'カードを1枚ずつ読み取ってください。\n最大10枚まで比較できます。',
                ),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.65,
                  color: AppColors.mutedText(context),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TotalBanner extends StatelessWidget {
  const _TotalBanner(this.count, this.total);
  final int count, total;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFF22488E),
      borderRadius: BorderRadius.circular(20),
    ),
    child: LayoutBuilder(
      builder: (context, size) {
        final showArt =
            size.maxWidth >= MediaQuery.textScalerOf(context).scale(290);
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              if (showArt)
                const Positioned(
                  right: -4,
                  bottom: -8,
                  width: 122,
                  child: _CardFan(compact: true),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(19, 18, showArt ? 118 : 16, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localized(
                          context,
                          '카드 $count장 잔액 합계',
                          count == 1
                              ? 'Total for 1 card'
                              : 'Total for $count cards',
                          'カード$count枚の残高合計',
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFE1ECFF),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _balance(total),
                          key: const ValueKey('comparison-total'),
                          style: const TextStyle(
                            fontSize: 30,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _ComparedCardSummary extends StatelessWidget {
  const _ComparedCardSummary({required this.card, required this.highest});
  final ComparedCard card;
  final bool highest;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final date = card.result.scannedAt.toLocal();
      final time = formatDateTime(date);
      final stamp = DateUtils.isSameDay(date, DateTime.now())
          ? localized(
              context,
              '오늘 ${time.split(' ').last} 확인',
              'Today ${time.split(' ').last}',
              '本日 ${time.split(' ').last} 確認',
            )
          : strings(context).checkedAt(time);
      final amountStyle = TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: highest
            ? AppColors.accent(context)
            : Theme.of(context).colorScheme.onSurface,
      );
      final amountText = _balance(card.balance);
      final scaler = MediaQuery.textScalerOf(context);
      final painter = TextPainter(
        text: TextSpan(
          text: amountText,
          style: DefaultTextStyle.of(context).style.merge(amountStyle),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final stacked =
          constraints.maxWidth <
          58 + 12 + 12 + scaler.scale(16) * 5 + painter.width;
      painter.dispose();
      final identity = Row(
        children: [
          SizedBox(
            width: 58,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: CardBrandIcon(
                identity: card.brandIdentity,
                prominent: card.brandIdentity != null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _cardDisplayName(card, strings(context)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stamp,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
      final amount = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amountText, style: amountStyle),
          ),
          if (highest)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  child: Text(
                    localized(context, '최고 잔액', 'Highest', '最高残高'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
      if (stacked) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [identity, const SizedBox(height: 6), amount],
        );
      }
      return Row(
        children: [
          Expanded(child: identity),
          const SizedBox(width: 12),
          amount,
        ],
      );
    },
  );
}

class _HistoryLocations {
  const _HistoryLocations({this.pairs = const {}, this.locations = const {}});
  final Map<int, ResolvedStationPair> pairs;
  final Map<int, StationResolution> locations;
}

class _ComparisonHistoryPage extends StatefulWidget {
  const _ComparisonHistoryPage({
    required this.card,
    required this.stationDatabase,
    required this.stationNameDisplayMode,
    this.issueReportRepository,
  });
  final ComparedCard card;
  final Future<AssetStationDatabase> stationDatabase;
  final StationNameDisplayMode stationNameDisplayMode;
  final IssueReportRepository? issueReportRepository;
  @override
  State<_ComparisonHistoryPage> createState() => _ComparisonHistoryPageState();
}

class _ComparisonHistoryPageState extends State<_ComparisonHistoryPage> {
  late final _histories = const TransitHistoryParser().parse(
    widget.card.result.blocks,
  );
  late final Future<_HistoryLocations> _resolved = _resolve();

  Future<_HistoryLocations> _resolve() async {
    try {
      final database = await widget.stationDatabase;
      final pairs = <int, ResolvedStationPair>{};
      final locations = <int, StationResolution>{};
      for (final history in _histories) {
        if (history.transactionType == TransitTransactionType.rail) {
          pairs[history.rawBlock.index] = database.resolvePair(
            boardingCode: StationCode(
              regionCode: history.regionCode,
              lineCode: history.boardingLineCode,
              stationCode: history.boardingStationCode,
            ),
            alightingCode: StationCode(
              regionCode: history.regionCode,
              lineCode: history.alightingLineCode,
              stationCode: history.alightingStationCode,
            ),
          );
        }
        if (history.hasTransactionLocationCode) {
          locations[history.rawBlock.index] = database.resolve(
            StationCode(
              regionCode: history.transactionLocationRegionCode!,
              lineCode: history.transactionLocationLineCode!,
              stationCode: history.transactionLocationStationCode!,
            ),
          );
        }
      }
      return _HistoryLocations(pairs: pairs, locations: locations);
    } catch (_) {
      return const _HistoryLocations();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_cardDisplayName(widget.card, strings(context))),
    ),
    body: SafeArea(
      child: FutureBuilder<_HistoryLocations>(
        future: _resolved,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return HistoryListPage(
            histories: _histories,
            currentBalance: widget.card.balance,
            brandIdentity: widget.card.brandIdentity,
            stationPairs: snapshot.data!.pairs,
            transactionLocations: snapshot.data!.locations,
            stationNameDisplayMode: widget.stationNameDisplayMode,
            issueReportRepository: widget.issueReportRepository,
            onScan: () => Navigator.pop(context, true),
          );
        },
      ),
    ),
  );
}

String _cardDisplayName(ComparedCard card, AppLocalizations l10n) {
  if (card.isNameCustomized || l10n.localeName == 'ko') return card.name;
  final brand = card.brandIdentity;
  if (brand == null) {
    return l10n.defaultCardName(card.name.substring('카드 '.length));
  }
  return cardBrandName(brand, l10n) + card.name.substring(brand.label.length);
}
