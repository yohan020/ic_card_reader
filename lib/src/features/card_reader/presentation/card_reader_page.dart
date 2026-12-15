import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;

import 'widgets/card_brand_icon.dart';
import 'widgets/reader_illustration.dart';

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
        balance: _currentBalance,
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
        currentBalance: _currentBalance,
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

    final blueHeader =
        _selectedTab == 0 || _selectedTab == 1 || _selectedTab == 3;
    final canvas = Theme.of(context).colorScheme.surface;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: blueHeader || AppColors.isDark(context)
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: blueHeader ? AppColors.hero(context) : canvas,
          child: SafeArea(
            bottom: false,
            child: Material(
              color: canvas,
              child: IndexedStack(index: _selectedTab, children: pages),
            ),
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: Divider.createBorderSide(context)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 1),
          child: NavigationBar(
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
        ),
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
    required this.currentBalance,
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
  final int? currentBalance;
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
    final l10n = strings(context);
    final muted = AppColors.mutedText(context);
    final large = MediaQuery.textScalerOf(context).scale(14) > 19;
    final help = TextButton.icon(
      onPressed: () => showScanHelp(context),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        minimumSize: const Size(48, 48),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: const Icon(Icons.help_outline_rounded, size: 18),
      label: Tooltip(
        message: l10n.whereToTap,
        child: Text(localized(context, '스캔 방법', 'How to scan', '読み取り方')),
      ),
    );
    return AppPage(
      padding: EdgeInsets.zero,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.hero(context),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
          ),
          child: _HomeInset(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                MainPageHeader(
                  title: l10n.homeTitle,
                  foregroundColor: Colors.white,
                  bottomSpacing: 0,
                  action: large
                      ? null
                      : ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * .46,
                          ),
                          child: help,
                        ),
                ),
                if (large) Align(alignment: Alignment.centerLeft, child: help),
                if (result == null) ...[
                  const ReaderIllustration(),
                  const SizedBox(height: 6),
                  Text(
                    l10n.scanPrompt,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    l10n.homeNfcHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Color(0xffedf4ff),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 22),
                  _ScannedBalance(result: result!, balance: currentBalance),
                ],
                const SizedBox(height: 7),
                NfcStatusView(
                  availability: nfcAvailability,
                  onOpenSettings: onOpenNfcSettings,
                  onRefresh: onRefreshNfc,
                  onBlue: true,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed:
                      nfcAvailability == CardReaderAvailability.unsupported
                      ? null
                      : onScan,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.skyDark,
                    disabledBackgroundColor: Colors.white24,
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    minimumSize: const Size.fromHeight(54),
                  ),
                  icon: const Icon(Icons.crop_free_rounded, size: 22),
                  label: Text(l10n.scanCard),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        _HomeInset(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextButton.icon(
                onPressed: onOpenCardComparison,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent(context),
                  minimumSize: const Size.fromHeight(58),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                icon: const Icon(Icons.layers_outlined, size: 21),
                label: Text(l10n.compareBalances, textAlign: TextAlign.center),
              ),
              if (appUpdateStatus.hasUpdate) ...[
                _HomeUpdateBanner(
                  onStartUpdate: onStartUpdate,
                  isStartingUpdate: isStartingUpdate,
                ),
                const SizedBox(height: 14),
              ],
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

              if (scanFailure != null ||
                  message != null ||
                  activeCurrentGateTravel != null)
                const SizedBox(height: 16),
              SectionLabel(
                l10n.recentHistory,
                trailing: result == null
                    ? null
                    : TextButton(
                        onPressed: onOpenHistory,
                        child: Text(l10n.viewAll),
                      ),
              ),
              if (latest == null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.panel(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 15,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 19,
                          color: muted,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            result == null
                                ? l10n.noScannedCard
                                : l10n.noHistoryFound,
                            style: TextStyle(fontSize: 14, color: muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                _RecentTransaction(
                  latest: latest,
                  summary: _homeHistorySummary(
                    l10n,
                    latest,
                    latestStations,
                    latestTransactionLocation,
                    stationNameDisplayMode,
                  ),
                ),
              const SizedBox(height: 16),
              StampBookHomeCard(session: stationStamps, onTap: onOpenStampBook),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 14),
              Text(
                l10n.supportedCards,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.supportedCardsHint,
                style: TextStyle(fontSize: 13, height: 1.5, color: muted),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.pitapaLimit,
                style: TextStyle(fontSize: 13, height: 1.5, color: muted),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, size: 15, color: muted),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      l10n.localCardData,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeInset extends StatelessWidget {
  const _HomeInset({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: child,
      ),
    ),
  );
}

class _ScannedBalance extends StatelessWidget {
  const _ScannedBalance({required this.result, required this.balance});
  final CardScanResult result;
  final int? balance;

  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    final brand = result.brandIdentity;
    final title = brand == null
        ? l10n.currentBalance
        : l10n.currentBrandBalance(cardBrandName(brand, l10n));
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      spacing: 12,
      overflowSpacing: 12,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              balance == null
                  ? l10n.unknown
                  : '¥${NumberFormat.decimalPattern('en_US').format(balance)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: balance == null ? 19 : 40,
                height: 1.18,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        if (brand != null)
          ExcludeSemantics(
            child: CardBrandIcon(identity: brand, prominent: true),
          )
        else
          const Icon(
            Icons.credit_card_rounded,
            size: 52,
            color: Colors.white70,
          ),
      ],
    );
  }
}

class _RecentTransaction extends StatelessWidget {
  const _RecentTransaction({required this.latest, required this.summary});
  final ParsedTransitHistory latest;
  final String summary;
  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    final muted = AppColors.mutedText(context);
    final status = latest.amountCalculation.status;
    final unconfirmed =
        status == AmountCalculationStatus.unavailable ||
        status == AmountCalculationStatus.suspicious;
    final icon = switch (latest.transactionType) {
      TransitTransactionType.rail => Icons.train_outlined,
      TransitTransactionType.bus => Icons.directions_bus_outlined,
      TransitTransactionType.purchase => Icons.shopping_bag_outlined,
      TransitTransactionType.charge => Icons.add_circle_outline,
      TransitTransactionType.unknown => Icons.help_outline_rounded,
      _ => Icons.receipt_long_outlined,
    };
    final amount = Text(
      _homeAmountText(latest.amountCalculation, l10n),
      style: TextStyle(
        color: unconfirmed
            ? muted
            : status == AmountCalculationStatus.balanceIncrease
            ? AppColors.positive(context)
            : null,
        fontSize: unconfirmed ? 14 : 17,
        fontWeight: FontWeight.w700,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          latest.usageDate == null
              ? l10n.unknown
              : formatDate(latest.usageDate),
          style: TextStyle(
            color: muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.softSurface(context),
              child: Icon(icon, size: 20, color: AppColors.accent(context)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OverflowBar(
                    spacing: 8,
                    overflowSpacing: 4,
                    alignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        summary,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      amount,
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    children: [
                      Text(
                        l10n.balanceAfterLabel,
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                      Text(
                        yen(latest.balance),
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ],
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
              color: AppColors.positive(context).withValues(alpha: .13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.directions_railway_rounded,
              color: AppColors.positive(context),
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
                    fontSize: 12,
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
  static const _motionCycle = Duration(milliseconds: 2400);

  late final AnimationController _progressController;

  // Reuse the scan timer so an illustration loop never restarts NFC or the
  // countdown. Pause at the phone long enough to show where to hold the card.
  double get _cardPosition {
    final elapsed = _progressController.lastElapsedDuration ?? Duration.zero;
    final phase =
        (elapsed.inMicroseconds % _motionCycle.inMicroseconds) /
        _motionCycle.inMicroseconds;
    const approach = Interval(0, .30, curve: Curves.easeInOutCubic);
    const withdraw = Interval(.72, .96, curve: Curves.easeInOutCubic);
    return approach.transform(phase) - withdraw.transform(phase);
  }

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
          if (MediaQuery.disableAnimationsOf(context))
            const ReaderIllustration(scanPosition: 1)
          else
            AnimatedBuilder(
              animation: _progressController,
              builder: (context, _) =>
                  ReaderIllustration(scanPosition: _cardPosition),
            ),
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
                      color: AppColors.mutedText(context),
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
            style: TextStyle(color: AppColors.mutedText(context), fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _ScanSuccessScreen extends StatefulWidget {
  const _ScanSuccessScreen({
    required this.result,
    required this.balance,
    required this.histories,
    required this.onOpenHistory,
    required this.onScanAgain,
    required this.onClose,
  });
  final CardScanResult result;
  final int? balance;
  final List<ParsedTransitHistory> histories;
  final VoidCallback onOpenHistory, onScanAgain, onClose;
  @override
  State<_ScanSuccessScreen> createState() => _ScanSuccessScreenState();
}

class _ScanSuccessScreenState extends State<_ScanSuccessScreen> {
  bool _expanded = false;
  final _detailsKey = GlobalKey();

  void _toggleDetails() {
    setState(() => _expanded = !_expanded);
    if (!_expanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _detailsKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final surface = AppColors.toolRegionBackground(context);
    final muted = AppColors.mutedText(context);
    final brand = widget.result.brandIdentity;
    final balance = widget.balance;
    final unresolved = widget.histories.where(_needsReview).length;
    final date = widget.result.scannedAt.toLocal();
    final time = formatDateTime(date).split(' ').last;
    final stamp = DateUtils.isSameDay(date, DateTime.now())
        ? localized(context, '오늘 $time 확인', 'Today at $time', '本日 $time 確認')
        : l.checkedAt(formatDateTime(date));
    final title = brand == null
        ? l.currentBalance
        : l.currentBrandBalance(cardBrandName(brand, l));
    final compact = MediaQuery.sizeOf(context).height < 750;
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: widget.onClose,
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(l.scanComplete),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, space) {
            final actions = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: widget.onOpenHistory,
                  icon: const Icon(Icons.receipt_long_rounded, size: 20),
                  label: Text(l.viewHistory, textAlign: TextAlign.center),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: widget.onScanAgain,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(l.scanAgain, textAlign: TextAlign.center),
                ),
              ],
            );
            final pin =
                space.maxHeight >= MediaQuery.textScalerOf(context).scale(275);
            final content = SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: compact ? 16 : 36),
                  Center(
                    child: _ScanSuccessArt(
                      result: widget.result,
                      surface: surface,
                    ),
                  ),
                  SizedBox(height: compact ? 18 : 30),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (balance != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '¥${NumberFormat.decimalPattern('en_US').format(balance)}',
                        key: const ValueKey('scan-balance'),
                        style: const TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    )
                  else
                    Text(
                      localized(
                        context,
                        '잔액을 확인할 수 없어요',
                        'Balance unavailable',
                        '残高を確認できません',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    stamp,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                  if (unresolved > 0) ...[
                    const SizedBox(height: 16),
                    _reviewNotice(context, unresolved),
                  ],
                  SizedBox(height: compact || unresolved > 0 ? 16 : 30),
                  _scanDetails(context, unresolved),
                  const SizedBox(height: 18),
                  if (!pin) ...[
                    _privacy(context),
                    const SizedBox(height: 12),
                    actions,
                  ],
                ],
              ),
            );
            if (!pin) return content;
            return Column(
              children: [
                Expanded(child: content),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _privacy(context),
                      const SizedBox(height: 14),
                      actions,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _reviewNotice(BuildContext context, int unresolved) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.warning.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 19,
            color: AppColors.isDark(context)
                ? const Color(0xFFFFCC84)
                : AppColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              localized(
                context,
                '이용내역 $unresolved건은 일부 정보가 정확하지 않을 수 있어요.',
                'Some details may be inaccurate in ${unresolved == 1 ? "1 transaction" : "$unresolved transactions"}.',
                '利用履歴のうち$unresolved件は一部の情報が正しくない可能性があります。',
              ),
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _scanDetails(BuildContext context, int unresolved) {
    final count = widget.histories.length;
    final muted = AppColors.mutedText(context);
    final l = strings(context);
    return Material(
      color: AppColors.panel(context),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              key: const ValueKey('scan-details'),
              onTap: _toggleDetails,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          color: AppColors.accent(context),
                          size: 19,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            localized(
                              context,
                              '이용내역 $count건',
                              count == 1
                                  ? '1 transaction'
                                  : '$count transactions',
                              '利用履歴 $count件',
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            localized(
                              context,
                              '스캔 상세 정보',
                              'Scan details',
                              '読み取り詳細',
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                        ),
                        Icon(
                          _expanded ? Icons.expand_less : Icons.expand_more,
                          color: muted,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              key: _detailsKey,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 12),
                  for (final metric in [
                    (l.blocksRead, widget.result.blocks.length),
                    (l.decodedRecords, count),
                    (l.needsReview, unresolved),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              metric.$1,
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ),
                          Text(
                            '${metric.$2}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    l.idmNotStored,
                    style: TextStyle(fontSize: 12, height: 1.5, color: muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _privacy(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        Icons.shield_outlined,
        color: AppColors.mutedText(context),
        size: 16,
      ),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          localized(
            context,
            '이용내역은 이 기기에서만 확인할 수 있어요.',
            'Your transactions stay on this device.',
            '利用履歴はこの端末でのみ確認できます。',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.mutedText(context)),
        ),
      ),
    ],
  );
}

class _ScanSuccessArt extends StatelessWidget {
  const _ScanSuccessArt({required this.result, required this.surface});
  final CardScanResult result;
  final Color surface;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 440),
        child: SizedBox(
          width: 168,
          child: FittedBox(
            child: CardBrandIcon(
              identity: result.brandIdentity,
              prominent: true,
            ),
          ),
        ),
        builder: (context, t, face) {
          final pop = Curves.easeOutCubic.transform((t / .75).clamp(0.0, 1.0));
          final check = Curves.easeOutBack.transform(
            ((t - .33) / .67).clamp(0.0, 1.0),
          );
          return Transform.scale(
            scale: .92 + .08 * pop,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                face!,
                Positioned(
                  right: -11,
                  bottom: -10,
                  child: Transform.scale(
                    scale: check,
                    child: CircleAvatar(
                      radius: 21,
                      backgroundColor: surface,
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundColor: AppColors.success,
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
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
