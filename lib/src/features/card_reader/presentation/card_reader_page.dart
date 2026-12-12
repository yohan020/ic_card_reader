import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import 'card_brand_name.dart';
import '../../contactless/presentation/contactless_page.dart';
import '../../alighting_timer/presentation/mita_timer_page.dart';
import '../../tools/presentation/tools_page.dart';
import '../../coin_locker/presentation/coin_locker_page.dart';
import '../../station_maps/presentation/station_map_page.dart';
import '../../station_stamps/domain/stamp_book_catalog.dart';
import '../../station_stamps/domain/station_stamp_session.dart';
import '../../station_stamps/data/stamp_collection_store.dart';
import '../../station_stamps/presentation/stamp_collection_delete_sheet.dart';
import '../../station_stamps/presentation/stamp_book_page.dart';
import '../../issue_report/domain/card_support_report.dart';
import '../../issue_report/presentation/card_support_page.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/main_page_header.dart';
import '../../app_update/data/play_app_update_service.dart';
import '../../app_update/domain/app_update_service.dart';
import '../../issue_report/domain/issue_report_repository.dart';
import '../../pass_comparison/presentation/pass_selection_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../station_resolver/data/asset_station_database.dart';
import '../../station_resolver/domain/station_resolution.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../../transaction_history/data/transit_history_parser.dart';
import '../../transaction_history/domain/amount_calculation.dart';
import '../../transaction_history/domain/parsed_transit_history.dart';
import '../../transaction_history/domain/transit_transaction_type.dart';
import '../../transaction_history/presentation/history_pages.dart';
import '../../transaction_history/presentation/transaction_history_labels.dart';
import '../data/nfc_manager_card_reader.dart';
import '../domain/card_reader.dart';
import '../domain/card_scan_result.dart';
import '../domain/current_gate_travel.dart';
import 'scan_guidance.dart';
import 'card_comparison_page.dart';
import 'card_diagnostics_page.dart';
import '../domain/card_diagnostics.dart';

class CardReaderPage extends StatefulWidget {
  const CardReaderPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.stationNameDisplayMode,
    required this.onStationNameDisplayModeChanged,
    super.key,
    this.appLanguage = AppLanguage.system,
    this.onAppLanguageChanged,
    this.reader,
    this.stationDatabase,
    this.issueReportRepository,
    this.appUpdateService,
  });

  final AppLanguage appLanguage;
  final ValueChanged<AppLanguage>? onAppLanguageChanged;
  final CardReader? reader;
  final AssetStationDatabase? stationDatabase;
  final IssueReportRepository? issueReportRepository;
  final AppUpdateService? appUpdateService;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final StationNameDisplayMode stationNameDisplayMode;
  final ValueChanged<StationNameDisplayMode> onStationNameDisplayModeChanged;

  @override
  State<CardReaderPage> createState() => _CardReaderPageState();
}

class _CardReaderPageState extends State<CardReaderPage>
    with WidgetsBindingObserver {
  late final CardReader _reader = widget.reader ?? NfcManagerCardReader();
  late final AppUpdateService _appUpdateService =
      widget.appUpdateService ?? PlayAppUpdateService();
  late final Future<AssetStationDatabase> _stationDatabase =
      widget.stationDatabase != null
      ? Future.value(widget.stationDatabase)
      : AssetStationDatabase.load();
  static const _historyParser = TransitHistoryParser();

  CardScanResult? _result;
  final _stationStamps = StationStampSession(
    store: PreferencesStampCollectionStore(),
  );
  String? _message;
  CardScanFailureKind? _scanFailure;
  CardReaderAvailability? _nfcAvailability;
  int _availabilityRequest = 0;
  bool _scanInFlight = false;
  bool _failureSheetOpen = false;
  int _selectedTab = 0;
  final _visitedTabs = {0};
  _ReaderFlow _flow = _ReaderFlow.main;
  bool _cancelRequested = false;
  Map<int, ResolvedStationPair> _stationPairs = const {};
  Map<int, StationResolution> _transactionLocations = const {};
  CurrentGateTravel? _currentGateTravel;
  StationResolution? _currentGateEntryStation;
  AppUpdateStatus _appUpdateStatus = const AppUpdateStatus.unknown();
  bool _isCheckingForUpdate = false;
  bool _isStartingUpdate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _stationStamps.loadPreviewCount(stampBookStationIds);
      _checkForUpdate();
    });
    _refreshNfcStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stationStamps.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNfcStatus();
      _scheduleFailureSheet();
    }
  }

  void _scheduleFailureSheet() {
    final failure = _scanFailure;
    if (failure == null ||
        failure == CardScanFailureKind.cancelled ||
        (_selectedTab == 0 &&
            (failure == CardScanFailureKind.nfcUnavailable ||
                failure == CardScanFailureKind.noHistory))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted ||
          _failureSheetOpen ||
          _scanInFlight ||
          _flow != _ReaderFlow.main ||
          _scanFailure != failure) {
        return;
      }
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      _failureSheetOpen = true;
      setState(() => _scanFailure = null);
      final action = await showScanFailure(
        context,
        kind: failure,
        availability: _nfcAvailability,
      );
      _failureSheetOpen = false;
      if (!mounted) return;
      if (action == ScanFailureAction.retry) {
        await _startScan();
      } else if (action == ScanFailureAction.help) {
        await showScanHelp(context);
      } else if (action == ScanFailureAction.settings) {
        await _openNfcSettings();
      }
    });
  }

  Future<void> _refreshNfcStatus() async {
    final request = ++_availabilityRequest;
    CardReaderAvailability availability;
    try {
      availability = await _reader.checkAvailability();
    } catch (_) {
      availability = CardReaderAvailability.unknown;
    }
    if (!mounted || request != _availabilityRequest) return;
    setState(() => _nfcAvailability = availability);
  }

  Future<void> _openNfcSettings() async {
    bool opened;
    try {
      opened = await _reader.openNfcSettings();
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings(context).nfcSettingsError)),
      );
    }
    await _refreshNfcStatus();
  }

  List<ParsedTransitHistory> get _histories =>
      _result == null ? const [] : _historyParser.parse(_result!.blocks);

  int? get _currentBalance =>
      _result == null ? null : _historyParser.currentBalance(_result!.blocks);

  Future<void> _startScan() async {
    if (_scanInFlight) return;
    _scanInFlight = true;
    setState(() {
      _cancelRequested = false;
      _message = null;
      _scanFailure = null;
      _flow = _ReaderFlow.scanning;
    });

    try {
      final result = await _reader.scan();
      if (!mounted || _cancelRequested) return;
      final histories = _historyParser.parse(result.blocks);
      Map<int, ResolvedStationPair> stationPairs = const {};
      Map<int, StationResolution> transactionLocations = const {};
      StationResolution? currentGateEntryStation;
      try {
        final locations = await _resolveLocations(
          histories,
          result.currentGateTravel,
        );
        stationPairs = locations.stationPairs;
        transactionLocations = locations.transactionLocations;
        currentGateEntryStation = locations.currentGateEntryStation;
      } catch (_) {
        // Station enrichment must never turn a successful NFC read into an
        // error. Raw codes remain available as the safe fallback.
      }
      if (!mounted || _cancelRequested) return;
      setState(() {
        _result = result;
        _stationPairs = stationPairs;
        _transactionLocations = transactionLocations;
        _currentGateTravel = result.currentGateTravel;
        _currentGateEntryStation = currentGateEntryStation;
        _flow = _ReaderFlow.success;
      });
    } on CardScanException catch (error) {
      if (!mounted || _cancelRequested) return;
      setState(() {
        _scanFailure = error.kind == CardScanFailureKind.cancelled
            ? null
            : error.kind;
        _flow = _ReaderFlow.main;
      });
    } catch (_) {
      if (!mounted || _cancelRequested) return;
      setState(() {
        _scanFailure = CardScanFailureKind.unknown;
        _flow = _ReaderFlow.main;
      });
    } finally {
      _scanInFlight = false;
      if (mounted) {
        _refreshNfcStatus();
        _scheduleFailureSheet();
      }
    }
  }

  Future<void> _cancelScan() async {
    _cancelRequested = true;
    if (mounted) setState(() => _flow = _ReaderFlow.main);
    await _reader.cancel();
  }

  Future<
    ({
      Map<int, ResolvedStationPair> stationPairs,
      Map<int, StationResolution> transactionLocations,
      StationResolution? currentGateEntryStation,
    })
  >
  _resolveLocations(
    List<ParsedTransitHistory> histories,
    CurrentGateTravel? currentGateTravel,
  ) async {
    final database = await _stationDatabase;
    final stationPairs = <int, ResolvedStationPair>{};
    final transactionLocations = <int, StationResolution>{};
    for (final history in histories) {
      if (history.transactionType == TransitTransactionType.rail) {
        stationPairs[history.rawBlock.index] = database.resolvePair(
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
        transactionLocations[history.rawBlock.index] = database.resolve(
          StationCode(
            regionCode: history.transactionLocationRegionCode!,
            lineCode: history.transactionLocationLineCode!,
            stationCode: history.transactionLocationStationCode!,
          ),
        );
      }
    }
    final currentGateEntryStation = currentGateTravel == null
        ? null
        : database.resolve(
            StationCode(
              // 108F/10CB contains a line/station pair but not the normalized
              // region used in 090F. Only a globally unique match is shown.
              regionCode: -1,
              lineCode: currentGateTravel.entryLineCode,
              stationCode: currentGateTravel.entryStationCode,
            ),
          );
    return (
      stationPairs: stationPairs,
      transactionLocations: transactionLocations,
      currentGateEntryStation: currentGateEntryStation,
    );
  }

  void _selectTab(int index, {bool returnToMain = false}) {
    setState(() {
      if (returnToMain) _flow = _ReaderFlow.main;
      _selectedTab = index;
      _visitedTabs.add(index);
    });
  }

  void _openHistory() => _selectTab(1, returnToMain: true);

  void _openStampBook({bool previewTutorial = false}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StampBookPage(
          session: _stationStamps,
          candidates: StationStampSession.candidates(_stationPairs.values),
          hasScan: _result != null,
          enableTutorial: true,
          previewTutorial: previewTutorial,
        ),
      ),
    );
  }

  void _openPassComparison() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PassSelectionPage()));
  }

  Future<void> _openCardComparison() async {
    if (_scanInFlight) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CardComparisonPage(
          reader: _reader,
          stationDatabase: _stationDatabase,
          stationNameDisplayMode: widget.stationNameDisplayMode,
          issueReportRepository: widget.issueReportRepository,
          scanScreenBuilder: (onCancel) => _ScanScreen(onCancel: onCancel),
        ),
      ),
    );
    if (mounted) await _refreshNfcStatus();
  }

  void _clearSession() {
    setState(() {
      _result = null;
      _message = null;
      _scanFailure = null;
      _stationPairs = const {};
      _transactionLocations = const {};
      _currentGateTravel = null;
      _currentGateEntryStation = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings(context).sessionCleared)));
  }

  Future<void> _checkForUpdate() async {
    if (_isCheckingForUpdate) return;
    setState(() => _isCheckingForUpdate = true);
    final status = await _appUpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() {
      _appUpdateStatus = status;
      _isCheckingForUpdate = false;
    });
  }

  Future<void> _startUpdate() async {
    if (_isStartingUpdate || !_appUpdateStatus.hasUpdate) return;
    setState(() => _isStartingUpdate = true);
    try {
      await _appUpdateService.startUpdate(_appUpdateStatus);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings(context).updateStartError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isStartingUpdate = false);
        await _checkForUpdate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_flow == _ReaderFlow.scanning) {
      return _ScanScreen(onCancel: _cancelScan);
    }
    if (_flow == _ReaderFlow.success) {
      return _ScanSuccessScreen(
        result: _result!,
        histories: _histories,
        onOpenHistory: _openHistory,
        onScanAgain: _startScan,
        onClose: () => setState(() => _flow = _ReaderFlow.main),
      );
    }

    // Stable slots keep each visited tab's state alive without building the
    // other screens on startup (including their platform calls).
    final pages = <Widget>[
      _HomePage(
        result: _result,
        histories: _histories,
        stationPairs: _stationPairs,
        transactionLocations: _transactionLocations,
        currentGateTravel: _currentGateTravel,
        currentGateEntryStation: _currentGateEntryStation,
        stationNameDisplayMode: widget.stationNameDisplayMode,
        message: _message,
        scanFailure: _scanFailure,
        nfcAvailability: _nfcAvailability,
        onOpenNfcSettings: _openNfcSettings,
        onRefreshNfc: _refreshNfcStatus,
        appUpdateStatus: _appUpdateStatus,
        animateCard: _selectedTab == 0,
        onScan: _startScan,
        onOpenHistory: _openHistory,
        onOpenCardComparison: _openCardComparison,
        stationStamps: _stationStamps,
        onOpenStampBook: _openStampBook,
        onStartUpdate: _startUpdate,
        isStartingUpdate: _isStartingUpdate,
      ),
      if (_visitedTabs.contains(1))
        HistoryListPage(
          histories: _histories,
          brandIdentity: _result?.brandIdentity,
          currentBalance: _currentBalance,
          issueReportRepository: widget.issueReportRepository,
          stationPairs: _stationPairs,
          transactionLocations: _transactionLocations,
          stationNameDisplayMode: widget.stationNameDisplayMode,
          onScan: _startScan,
        )
      else
        const SizedBox.shrink(),
      if (_visitedTabs.contains(2))
        ToolsPage(
          onOpenPassComparison: _openPassComparison,
          onOpenAlightingTimer:
              !kIsWeb && defaultTargetPlatform == TargetPlatform.android
              ? () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => MitaTimerPage(
                      stationNameDisplayMode: widget.stationNameDisplayMode,
                    ),
                  ),
                )
              : null,
          onOpenStationMaps: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => StationMapPage(
                stationNameDisplayMode: widget.stationNameDisplayMode,
              ),
            ),
          ),
          onOpenCoinLocker: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CoinLockerPage(
                stationNameDisplayMode: widget.stationNameDisplayMode,
              ),
            ),
          ),
          onOpenContactless: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ContactlessPage(
                stationNameDisplayMode: widget.stationNameDisplayMode,
              ),
            ),
          ),
        )
      else
        const SizedBox.shrink(),
      if (_visitedTabs.contains(3))
        SettingsPage(
          onClearStationStamps: () async {
            if (await confirmClearStationStamps(context) == true && mounted) {
              await _stationStamps.restore();
              if (!mounted) return;
              if (!_stationStamps.ready) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        localized(
                          context,
                          '수집 기록을 불러오지 못해 삭제하지 않았어요. 역 스탬프에서 다시 시도해 주세요.',
                          'Could not load the collection. Nothing was deleted. Retry in Station stamps.',
                          '収集記録を読み込めなかったため、削除しませんでした。駅スタンプ画面からもう一度お試しください。',
                        ),
                      ),
                    ),
                  );
                }
                return;
              }
              _stationStamps.clear();
              await _stationStamps.pendingSave;
              if (context.mounted && _stationStamps.saveFailed) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      localized(
                        context,
                        '삭제 내용을 저장하지 못했어요. 다시 삭제해 주세요.',
                        'Could not save the deletion. Please try deleting again.',
                        '削除結果を保存できませんでした。もう一度お試しください。',
                      ),
                    ),
                  ),
                );
              }
            }
          },
          result: _result,
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
          stationNameDisplayMode: widget.stationNameDisplayMode,
          onStationNameDisplayModeChanged:
              widget.onStationNameDisplayModeChanged,
          appLanguage: widget.appLanguage,
          onAppLanguageChanged: widget.onAppLanguageChanged,
          onClearSession: _clearSession,
          appUpdateStatus: _appUpdateStatus,
          isCheckingForUpdate: _isCheckingForUpdate,
          onOpenCardSupport: () async {
            if (_scanInFlight) return;
            final repository = widget.issueReportRepository;
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => CardSupportPage(
                  reader: _reader,
                  repository: repository is CardSupportRepository
                      ? repository as CardSupportRepository
                      : null,
                ),
              ),
            );
            if (mounted) await _refreshNfcStatus();
          },
          onPreviewStampBookTutorial: kDebugMode
              ? () => _openStampBook(previewTutorial: true)
              : null,
          onOpenCardDiagnostics: cardDiagnosticsEnabled
              ? () async {
                  if (_scanInFlight) return;
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CardDiagnosticsPage(reader: _reader),
                    ),
                  );
                  if (mounted) await _refreshNfcStatus();
                }
              : null,
        )
      else
        const SizedBox.shrink(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _selectTab,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: strings(context).home,
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: strings(context).history,
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: strings(context).tools,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: strings(context).settings,
          ),
        ],
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.result,
    required this.histories,
    required this.stationPairs,
    required this.transactionLocations,
    required this.currentGateTravel,
    required this.currentGateEntryStation,
    required this.stationNameDisplayMode,
    required this.message,
    required this.scanFailure,
    required this.nfcAvailability,
    required this.onOpenNfcSettings,
    required this.onRefreshNfc,
    required this.appUpdateStatus,
    required this.animateCard,
    required this.onScan,
    required this.onOpenHistory,
    required this.onOpenCardComparison,
    required this.stationStamps,
    required this.onOpenStampBook,
    required this.onStartUpdate,
    required this.isStartingUpdate,
  });

  final CardScanResult? result;
  final List<ParsedTransitHistory> histories;
  final Map<int, ResolvedStationPair> stationPairs;
  final Map<int, StationResolution> transactionLocations;
  final CurrentGateTravel? currentGateTravel;
  final StationResolution? currentGateEntryStation;
  final StationNameDisplayMode stationNameDisplayMode;
  final String? message;
  final CardScanFailureKind? scanFailure;
  final CardReaderAvailability? nfcAvailability;
  final VoidCallback onOpenNfcSettings;
  final VoidCallback onRefreshNfc;
  final AppUpdateStatus appUpdateStatus;
  final bool animateCard;
  final VoidCallback onScan;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenCardComparison;
  final StationStampSession stationStamps;
  final VoidCallback onOpenStampBook;
  final Future<void> Function() onStartUpdate;
  final bool isStartingUpdate;

  @override
  Widget build(BuildContext context) {
    final latest = histories.isEmpty ? null : histories.first;
    final activeCurrentGateTravel = currentGateTravel;
    final latestStations = latest == null
        ? null
        : stationPairs[latest.rawBlock.index];
    final latestTransactionLocation = latest == null
        ? null
        : transactionLocations[latest.rawBlock.index];
    return AppPage(
      padding: MainPageHeader.pagePadding,
      children: [
        MainPageHeader(title: strings(context).homeTitle),
        if (appUpdateStatus.hasUpdate) ...[
          _HomeUpdateBanner(
            onStartUpdate: onStartUpdate,
            isStartingUpdate: isStartingUpdate,
          ),
          const SizedBox(height: 14),
        ],
        Center(child: IcCardArt(animated: animateCard, size: 300)),
        Text(
          strings(context).scanPrompt,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          strings(context).homeNfcHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 13),
        NfcStatusView(
          availability: nfcAvailability,
          onOpenSettings: onOpenNfcSettings,
          onRefresh: onRefreshNfc,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: nfcAvailability == CardReaderAvailability.unsupported
              ? null
              : onScan,
          icon: const Icon(Icons.nfc_rounded),
          label: Text(strings(context).scanCard),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onOpenCardComparison,
          icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
          label: Text(strings(context).compareBalances),
        ),
        TextButton.icon(
          onPressed: () => showScanHelp(context),
          icon: const Icon(Icons.help_outline_rounded, size: 18),
          label: Text(strings(context).whereToTap),
        ),
        if (scanFailure == CardScanFailureKind.noHistory) ...[
          const SizedBox(height: 8),
          NoticeBanner(
            title: strings(context).noReadableHistory,
            text: strings(context).noReadableHistoryHint,
          ),
        ],
        if (scanFailure == CardScanFailureKind.nfcUnavailable &&
            nfcAvailability == CardReaderAvailability.enabled) ...[
          const SizedBox(height: 8),
          NoticeBanner(text: strings(context).nfcStartRetry),
        ],
        if (message != null) ...[
          const SizedBox(height: 13),
          NoticeBanner(
            title: strings(context).notice,
            text: message!,
            tone: NoticeTone.danger,
          ),
        ],
        if (activeCurrentGateTravel != null) ...[
          const SizedBox(height: 18),
          _CurrentGateTravelCard(
            travel: activeCurrentGateTravel,
            station: currentGateEntryStation,
            stationNameDisplayMode: stationNameDisplayMode,
          ),
        ],
        const SizedBox(height: 26),
        SectionLabel(
          strings(context).recentHistory,
          trailing: result == null
              ? null
              : TextButton(
                  onPressed: onOpenHistory,
                  child: Text(strings(context).viewAll),
                ),
        ),
        if (result == null)
          AppSurface(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  Icon(Icons.history_rounded, color: AppColors.skyDark),
                  SizedBox(width: 12),
                  Expanded(child: Text(strings(context).noScannedCard)),
                ],
              ),
            ),
          )
        else if (latest == null)
          AppSurface(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(strings(context).noHistoryFound),
            ),
          )
        else
          AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.skySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.skyDark,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatDate(latest.usageDate),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _homeHistorySummary(
                              strings(context),
                              latest,
                              latestStations,
                              latestTransactionLocation,
                              stationNameDisplayMode,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _homeAmountText(
                        latest.amountCalculation,
                        strings(context),
                      ),
                      style: TextStyle(
                        fontSize:
                            latest.amountCalculation.status ==
                                AmountCalculationStatus.unavailable
                            ? 14
                            : 16,
                        fontWeight:
                            latest.amountCalculation.status ==
                                AmountCalculationStatus.unavailable
                            ? FontWeight.w500
                            : FontWeight.w900,
                        color:
                            latest.amountCalculation.status ==
                                AmountCalculationStatus.unavailable
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Divider(),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Text(
                      strings(context).balanceAfterLabel,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      yen(latest.balance),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        StampBookHomeCard(session: stationStamps, onTap: onOpenStampBook),
        const SizedBox(height: 16),
        AppSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings(context).supportedCards,
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 7),
              Text(
                strings(context).supportedCardsHint,
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 7),
              Text(
                strings(context).pitapaLimit,
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: AppColors.skyDark,
            ),
            SizedBox(width: 5),
            Flexible(
              child: Text(
                strings(context).localCardData,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.skyDark),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CurrentGateTravelCard extends StatelessWidget {
  const _CurrentGateTravelCard({
    required this.travel,
    required this.station,
    required this.stationNameDisplayMode,
  });

  final CurrentGateTravel travel;
  final StationResolution? station;
  final StationNameDisplayMode stationNameDisplayMode;

  @override
  Widget build(BuildContext context) {
    final resolvedStation = station?.station;
    final entryName = resolvedStation == null
        ? strings(context).stationCode(_gateStationCode(travel))
        : displayStationName(
            japanese: resolvedStation.stationName,
            korean: resolvedStation.stationNameKorean,
            english: resolvedStation.stationNameEnglish,
            mode: stationNameDisplayMode,
          );
    final detail = resolvedStation == null
        ? strings(context).entryStationUnknown
        : '${resolvedStation.operatorName} · ${resolvedStation.lineName}';

    return AppSurface(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.directions_railway_rounded,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings(context).tripInProgress,
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  strings(context).enteredAt(entryName),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _gateStationCode(CurrentGateTravel travel) =>
    '${travel.entryLineCode.toRadixString(16).padLeft(2, '0').toUpperCase()}-'
    '${travel.entryStationCode.toRadixString(16).padLeft(2, '0').toUpperCase()}';

class _HomeUpdateBanner extends StatelessWidget {
  const _HomeUpdateBanner({
    required this.onStartUpdate,
    required this.isStartingUpdate,
  });

  final Future<void> Function() onStartUpdate;
  final bool isStartingUpdate;

  @override
  Widget build(BuildContext context) => AppSurface(
    key: const ValueKey('home-update-banner'),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.skySoft,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.system_update_rounded,
            color: AppColors.skyDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings(context).newVersion,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 2),
              Text(
                strings(context).newVersionHint,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: isStartingUpdate ? null : onStartUpdate,
          child: Text(
            isStartingUpdate
                ? strings(context).opening
                : strings(context).update,
          ),
        ),
      ],
    ),
  );
}

class _ScanScreen extends StatefulWidget {
  const _ScanScreen({required this.onCancel});

  final VoidCallback onCancel;

  @override
  State<_ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<_ScanScreen>
    with SingleTickerProviderStateMixin {
  static const _scanDuration = Duration(seconds: 30);

  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: _scanDuration,
      animationBehavior: AnimationBehavior.preserve,
    )..forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: widget.onCancel,
        icon: const Icon(Icons.close_rounded),
        tooltip: strings(context).cancelScan,
      ),
      title: Text(strings(context).scanTitle),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
        children: [
          const Center(child: IcCardArt(animated: true, size: 250)),
          const SizedBox(height: 10),
          Center(
            child: StatusPill(
              key: ValueKey('scan-status-pill'),
              label: strings(context).holdTransitCard,
              icon: Icons.sync_rounded,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings(context).holdCardStill,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 9),
          Text(
            strings(context).scanWaitHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              final progress = _progressController.value;
              final remainingMilliseconds =
                  (_scanDuration.inMilliseconds * (1 - progress)).ceil();
              final remainingSeconds = (remainingMilliseconds / 1000).ceil();
              return Column(
                children: [
                  LinearProgressIndicator(
                    value: progress,
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    semanticsLabel: strings(context).scanTimeElapsed,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings(context).scanTimeLeft(remainingSeconds),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 42),
          OutlinedButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.close_rounded),
            label: Text(strings(context).cancelScan),
          ),
          const SizedBox(height: 12),
          Text(
            strings(context).retryWithoutClosing,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.outline,
              fontSize: 11,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScanSuccessScreen extends StatelessWidget {
  const _ScanSuccessScreen({
    required this.result,
    required this.histories,
    required this.onOpenHistory,
    required this.onScanAgain,
    required this.onClose,
  });

  final CardScanResult result;
  final List<ParsedTransitHistory> histories;
  final VoidCallback onOpenHistory;
  final VoidCallback onScanAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final unresolved = histories.where(_needsReview).length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(strings(context).scanComplete),
      ),
      body: AppPage(
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 46,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            result.brandIdentity?.label == null
                ? strings(context).cardRead
                : strings(context).brandCardRead(
                    cardBrandName(result.brandIdentity!, strings(context)),
                  ),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Text(
            formatDateTime(result.scannedAt),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          AppSurface(
            child: Row(
              children: [
                Expanded(
                  child: _SuccessMetric(
                    icon: Icons.view_module_outlined,
                    value: '${result.blocks.length}',
                    label: strings(context).blocksRead,
                  ),
                ),
                const SizedBox(height: 62, child: VerticalDivider()),
                Expanded(
                  child: _SuccessMetric(
                    icon: Icons.receipt_long_outlined,
                    value: '${histories.length}',
                    label: strings(context).decodedRecords,
                  ),
                ),
                const SizedBox(height: 62, child: VerticalDivider()),
                Expanded(
                  child: _SuccessMetric(
                    icon: Icons.help_outline_rounded,
                    value: '$unresolved',
                    label: strings(context).needsReview,
                  ),
                ),
              ],
            ),
          ),
          if (unresolved > 0) ...[
            const SizedBox(height: 14),
            NoticeBanner(
              title: strings(context).someDataUnconfirmed,
              text: strings(context).someDataUnconfirmedHint,
              tone: NoticeTone.warning,
            ),
          ],
          const SizedBox(height: 14),
          NoticeBanner(
            title: strings(context).historyOnDevice,
            text: strings(context).idmNotStored,
            tone: NoticeTone.privacy,
          ),
          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: onOpenHistory,
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(strings(context).viewHistory),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onScanAgain,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(strings(context).scanAgain),
          ),
        ],
      ),
    );
  }
}

class _SuccessMetric extends StatelessWidget {
  const _SuccessMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 11,
        ),
      ),
    ],
  );
}

enum _ReaderFlow { main, scanning, success }

bool _needsReview(ParsedTransitHistory history) {
  if (history.usageDate == null ||
      history.transactionType == TransitTransactionType.unknown) {
    return true;
  }
  return switch (history.amountCalculation.status) {
    AmountCalculationStatus.suspicious => true,
    AmountCalculationStatus.unavailable =>
      history.amountCalculation.unavailableReason !=
          AmountUnavailableReason.noOlderRecord,
    AmountCalculationStatus.calculated ||
    AmountCalculationStatus.balanceIncrease => false,
  };
}

String _homeAmountText(AmountCalculation calculation, AppLocalizations l10n) =>
    switch (calculation.status) {
      AmountCalculationStatus.calculated =>
        calculation.amount == 0 ? yen(0) : '-${yen(calculation.amount!)}',
      AmountCalculationStatus.balanceIncrease => '+${yen(calculation.amount!)}',
      AmountCalculationStatus.unavailable => l10n.unavailableAmount,
      AmountCalculationStatus.suspicious => l10n.needsReview,
    };

String _homeHistorySummary(
  AppLocalizations l10n,
  ParsedTransitHistory history,
  ResolvedStationPair? stations,
  StationResolution? transactionLocation,
  StationNameDisplayMode stationNameDisplayMode,
) => switch (history.transactionType) {
  TransitTransactionType.rail =>
    '${_stationLabel(stations?.boarding, _stationCode(history, boarding: true), stationNameDisplayMode, l10n)}'
        '  →  '
        '${_stationLabel(stations?.alighting, _stationCode(history, boarding: false), stationNameDisplayMode, l10n)}',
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
  TransitTransactionType.unknown => l10n.unknownTransaction,
};

String _stationCode(ParsedTransitHistory history, {required bool boarding}) =>
    '${hexByte(history.regionCode)}-'
    '${hexByte(boarding ? history.boardingLineCode : history.alightingLineCode)}-'
    '${hexByte(boarding ? history.boardingStationCode : history.alightingStationCode)}';

String _stationLabel(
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
