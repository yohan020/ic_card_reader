import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/widgets/main_page_header.dart';
import '../../../core/widgets/settings_delete_dialog.dart';
import '../../app_update/domain/app_update_service.dart';
import '../../card_reader/domain/card_scan_result.dart';
import '../../card_reader/domain/card_diagnostics.dart';
import '../../station_resolver/domain/station_name_display.dart';
import '../../transaction_history/data/transit_history_parser.dart';
import '../domain/installed_app_version.dart';
import 'privacy_policy_page.dart';
import 'settings_layout.dart';
import 'theme_landscape.dart';
import 'timetable_terms_page.dart';
import 'pass_data_sources_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onClearSession,
    required this.stationNameDisplayMode,
    required this.onStationNameDisplayModeChanged,
    super.key,
    this.appLanguage = AppLanguage.system,
    this.onAppLanguageChanged,
    this.result,
    this.appUpdateStatus = const AppUpdateStatus.unknown(),
    this.isCheckingForUpdate = false,
    this.onOpenCardDiagnostics,
    this.onPreviewStampBookTutorial,
    this.onOpenCardSupport,
    this.onClearStationStamps,
  });

  final AppLanguage appLanguage;
  final ValueChanged<AppLanguage>? onAppLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onClearSession;
  final StationNameDisplayMode stationNameDisplayMode;
  final ValueChanged<StationNameDisplayMode> onStationNameDisplayModeChanged;
  final CardScanResult? result;
  final AppUpdateStatus appUpdateStatus;
  final bool isCheckingForUpdate;
  final VoidCallback? onOpenCardDiagnostics;
  final VoidCallback? onPreviewStampBookTutorial;
  final VoidCallback? onOpenCardSupport;
  final VoidCallback? onClearStationStamps;

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: InstalledAppVersion.current,
    builder: (context, snapshot) => _buildPage(context, snapshot.data),
  );

  Widget _buildPage(BuildContext context, String? installedVersion) {
    final l10n = strings(context);
    final latest =
        !isCheckingForUpdate &&
        appUpdateStatus.availability == AppUpdateAvailability.latest;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ColoredBox(
            color: AppColors.hero(context),
            child: SettingsInset(
              child: Padding(
                padding: EdgeInsets.only(top: MainPageHeader.pagePadding.top),
                child: MainPageHeader(
                  title: l10n.settings,
                  foregroundColor: Colors.white,
                  bottomSpacing: 0,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Column(
                  key: const ValueKey('settings-language-group'),
                  children: [
                    _SettingsThemeSelector(
                      value: themeMode,
                      onChanged: onThemeModeChanged,
                    ),
                    SettingsInset(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            if (onAppLanguageChanged case final onChanged?) ...[
                              _SettingsChoice<AppLanguage>(
                                icon: Icons.translate_rounded,
                                title: strings(context).appLanguage,
                                value: appLanguage,
                                values: {
                                  AppLanguage.system: strings(
                                    context,
                                  ).deviceLanguage,
                                  AppLanguage.korean: '한국어',
                                  AppLanguage.english: 'English',
                                  AppLanguage.japanese: '日本語',
                                },
                                onChanged: onChanged,
                              ),
                              Divider(
                                height: 1,
                                indent: 46,
                                color: AppColors.outline(context),
                              ),
                            ],
                            _SettingsChoice<StationNameDisplayMode>(
                              icon: Icons.train_outlined,
                              mint: true,
                              title: strings(context).stationNames,
                              description: strings(context).stationFallbackHint,
                              value: stationNameDisplayMode,
                              values: {
                                StationNameDisplayMode.japanese: strings(
                                  context,
                                ).japanese,
                                StationNameDisplayMode.korean: strings(
                                  context,
                                ).korean,
                                StationNameDisplayMode.english: strings(
                                  context,
                                ).english,
                              },
                              onChanged: onStationNameDisplayModeChanged,
                            ),
                          ],
                        ),
                      ),
                    ),
                    ColoredBox(
                      color: AppColors.panel(context),
                      child: const SizedBox(height: 6, width: double.infinity),
                    ),
                  ],
                ),
                _SettingsSection(
                  key: const ValueKey('settings-app-info'),
                  title: l10n.appInfo,
                  first: true,
                  children: [
                    SettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: l10n.appVersion,
                      trailing: installedVersion ?? l10n.unknown,
                    ),
                    SettingsTile(
                      icon: Icons.phone_android_outlined,
                      title: l10n.appUpdate,
                      latest: latest,
                      trailing: latest
                          ? localized(context, '최신 버전', 'Up to date', '最新版')
                          : null,
                      subtitle: latest
                          ? null
                          : _updateSubtitle(
                              l10n,
                              appUpdateStatus,
                              isChecking: isCheckingForUpdate,
                            ),
                      checking: isCheckingForUpdate,
                    ),
                    SettingsTile(
                      key: const ValueKey('data-licenses-entry'),
                      icon: Icons.description_outlined,
                      title: DataLicensesPage.title(context),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DataLicensesPage(
                            installedVersion: installedVersion,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                _SettingsSection(
                  title: l10n.privacyData,
                  children: [
                    SettingsTile(
                      icon: Icons.verified_user_outlined,
                      title: strings(context).privacyPolicy,
                      subtitle: strings(context).privacyPolicyHint,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrivacyPolicyPage(),
                        ),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.delete_outline_rounded,
                      title: strings(context).clearCurrentHistory,
                      subtitle: result == null
                          ? strings(context).nothingToClear
                          : strings(context).transactionCount(
                              const TransitHistoryParser()
                                  .parse(result!.blocks)
                                  .length,
                            ),
                      destructive: true,
                      onTap: result == null
                          ? null
                          : () => _confirmClear(context),
                    ),
                    if (onClearStationStamps != null) ...[
                      SettingsTile(
                        icon: Icons.approval_outlined,
                        title: localized(
                          context,
                          '역 스탬프 전체 삭제',
                          'Delete all station stamps',
                          '駅スタンプの収集記録を削除',
                        ),
                        subtitle: localized(
                          context,
                          '기기에 저장된 수집 기록을 삭제해요.',
                          'Delete the collection saved on this device.',
                          'この端末に保存された収集記録を削除します。',
                        ),
                        destructive: true,
                        onTap: onClearStationStamps,
                      ),
                    ],
                  ],
                ),
                if (onOpenCardSupport != null)
                  _SettingsSection(
                    title: l10n.support,
                    children: [
                      SettingsTile(
                        icon: Icons.contact_support_outlined,
                        title: l10n.cardSupport,
                        subtitle: l10n.cardSupportHint,
                        onTap: onOpenCardSupport,
                      ),
                    ],
                  ),
                if ((cardDiagnosticsEnabled && onOpenCardDiagnostics != null) ||
                    (kDebugMode && onPreviewStampBookTutorial != null))
                  _SettingsSection(
                    title: l10n.developerTools,
                    children: [
                      if (cardDiagnosticsEnabled &&
                          onOpenCardDiagnostics != null)
                        SettingsTile(
                          icon: Icons.science_outlined,
                          title: strings(context).cardDiagnostics,
                          subtitle: strings(context).cardDiagnosticsHint,
                          onTap: onOpenCardDiagnostics,
                        ),
                      if (kDebugMode && onPreviewStampBookTutorial != null)
                        SettingsTile(
                          icon: Icons.play_circle_outline_rounded,
                          title: localized(
                            context,
                            '수첩 튜토리얼 1회 실행',
                            'Run the stamp book tutorial once',
                            'スタンプ帳のチュートリアルを1回表示',
                          ),
                          subtitle: localized(
                            context,
                            '첫 실행 기록을 바꾸지 않고 수첩에서 바로 시작해요.',
                            'Start in the book without changing first-run history.',
                            '初回表示の記録を変えずに、次回スタンプ帳で表示します。',
                          ),
                          onTap: onPreviewStampBookTutorial,
                        ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 32),
                  child: Text(
                    l10n.japanIcCards,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.mutedText(context),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    if (await showSettingsDeleteDialog(context, stamps: false) == true &&
        context.mounted) {
      onClearSession();
    }
  }
}

class DataLicensesPage extends StatelessWidget {
  const DataLicensesPage({super.key, this.installedVersion});

  final String? installedVersion;

  ThemeData _licenseTheme(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    return theme.copyWith(
      cardColor: surface,
      scaffoldBackgroundColor: surface,
      appBarTheme: theme.appBarTheme.copyWith(backgroundColor: surface),
      dividerColor: AppColors.outline(context),
      highlightColor: AppColors.softSurface(context),
      listTileTheme: theme.listTileTheme.copyWith(
        contentPadding: EdgeInsets.symmetric(
          horizontal: SettingsInset.gutter(context),
        ),
        minVerticalPadding: 8,
        titleTextStyle: theme.textTheme.titleSmall?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.mutedText(context),
          height: 1.45,
        ),
      ),
      textTheme: theme.textTheme.copyWith(
        bodyMedium: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
      ),
    );
  }

  static String title(BuildContext context) =>
      localized(context, '데이터·라이선스 안내', 'Data & licenses', 'データ・ライセンスのご案内');

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      title: Text(title(context)),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        child: SettingsInset(
          child: Column(
            children: [
              SettingsTile(
                key: const ValueKey('data-sources-entry'),
                icon: Icons.dataset_linked_outlined,
                title: strings(context).dataSources,
                subtitle: strings(context).dataSourcesHint,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PassDataSourcesPage(),
                  ),
                ),
              ),
              SettingsTile(
                key: const ValueKey('timetable-terms-entry'),
                icon: Icons.article_outlined,
                title: TimetableTermsPage.title(context),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TimetableTermsPage(),
                  ),
                ),
              ),
              // showLicensePage captures the theme from its calling context.
              Theme(
                data: _licenseTheme(context),
                child: Builder(
                  builder: (context) => SettingsTile(
                    key: const ValueKey('open-source-entry'),
                    icon: Icons.description_outlined,
                    title: strings(context).openSource,
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: strings(context).appTitle,
                      applicationVersion: installedVersion,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

String _updateSubtitle(
  AppLocalizations l10n,
  AppUpdateStatus status, {
  required bool isChecking,
}) {
  if (isChecking) return l10n.checkingUpdates;
  return switch (status.availability) {
    AppUpdateAvailability.unknown => l10n.automaticUpdateCheck,
    AppUpdateAvailability.latest => l10n.appUpToDate,
    AppUpdateAvailability.updateAvailable => l10n.updateShownOnHome,
    AppUpdateAvailability.unavailable => l10n.updateStatusUnavailable,
  };
}

class _SettingsChoice<T> extends StatelessWidget {
  const _SettingsChoice({
    required this.icon,
    required this.title,
    this.mint = false,
    this.description,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final IconData icon;
  final bool mint;
  final String title;
  final String? description;
  final T value;
  final Map<T, String> values;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SettingsTile(
    icon: icon,
    mint: mint,
    title: title,
    trailing: values[value],
    onTap: () => _choose(context),
  );

  Future<void> _choose(BuildContext context) async {
    final selected = await showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: false,
      constraints: const BoxConstraints(maxWidth: 560),
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 27),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: Theme.of(sheet).textTheme.titleLarge?.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: strings(sheet).close,
                    onPressed: () => Navigator.pop(sheet),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      foregroundColor: AppColors.mutedText(sheet),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              if (description case final hint?) ...[
                const SizedBox(height: 4),
                Text(
                  hint,
                  style: Theme.of(sheet).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText(sheet),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              for (final option in values.entries) ...[
                Material(
                  borderRadius: BorderRadius.circular(13),
                  clipBehavior: Clip.antiAlias,
                  color: option.key == value
                      ? AppColors.softSurface(sheet)
                      : Colors.transparent,
                  child: ListTile(
                    key: ValueKey(option.key),
                    minTileHeight: 52,
                    minVerticalPadding: 8,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                    title: Text(
                      option.value,
                      style: Theme.of(sheet).textTheme.bodyMedium?.copyWith(
                        color: option.key == value
                            ? AppColors.accent(sheet)
                            : null,
                        fontSize: 15,
                        fontWeight: option.key == value
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    selected: option.key == value,
                    selectedColor: AppColors.accent(sheet),
                    trailing: option.key == value
                        ? const ExcludeSemantics(
                            child: Icon(Icons.check_rounded, size: 20),
                          )
                        : null,
                    onTap: () => Navigator.pop(sheet, option.key),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (context.mounted && selected != null && selected != value) {
      onChanged(selected);
    }
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    super.key,
    required this.title,
    required this.children,
    this.first = false,
  });

  final String title;
  final List<Widget> children;
  final bool first;

  @override
  Widget build(BuildContext context) => SettingsInset(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first) ...[
          const SizedBox(height: 5),
          Divider(height: 1, color: AppColors.outline(context)),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 15, bottom: 4),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                height: 1.375,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        ...children,
      ],
    ),
  );
}

class _SettingsThemeSelector extends StatelessWidget {
  const _SettingsThemeSelector({required this.value, required this.onChanged});
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    final vertical = MediaQuery.textScalerOf(context).scale(14) > 17;
    final buttons = [
      for (final (mode, label) in [
        (ThemeMode.system, l10n.system),
        (ThemeMode.light, l10n.light),
        (ThemeMode.dark, l10n.dark),
      ])
        _ThemeOption(
          mode: mode,
          label: label,
          selected: value == mode,
          vertical: vertical,
          onTap: () {
            if (value != mode) onChanged(mode);
          },
        ),
    ];
    return DecoratedBox(
      key: const ValueKey('settings-theme-header'),
      decoration: BoxDecoration(
        color: AppColors.hero(context),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: SettingsInset(
        child: Padding(
          padding: EdgeInsets.only(bottom: vertical ? 16 : 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.theme,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: vertical ? 11 : 6),
              SizedBox(
                key: const ValueKey('theme-mode-selector'),
                child: vertical
                    ? Column(spacing: 8, children: buttons)
                    : Row(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final button in buttons) Expanded(child: button),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.vertical,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final bool vertical;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final landscape = ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: AspectRatio(aspectRatio: 1.5, child: ThemeLandscape(mode: mode)),
    );
    final caption = Text(
      label,
      textAlign: vertical ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: selected ? AppColors.skyDark : Colors.white,
        fontSize: usesEnglish(context) || usesJapanese(context) ? 13 : 14,
        height: 1.3,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    final check = Container(
      key: ValueKey('settings-theme-check-${mode.name}'),
      width: vertical ? 26 : 23,
      height: vertical ? 26 : 23,
      decoration: BoxDecoration(
        color: AppColors.skyDark,
        shape: BoxShape.circle,
        border: vertical ? null : Border.all(color: Colors.white, width: 3),
      ),
      child: Icon(
        Icons.check_rounded,
        size: vertical ? 19 : 15,
        color: Colors.white,
      ),
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            key: ValueKey('settings-theme-fill-${mode.name}'),
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              key: ValueKey('settings-theme-${mode.name}'),
              borderRadius: BorderRadius.circular(15),
              onTap: onTap,
              child: vertical
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
                      child: Row(
                        children: [
                          SizedBox(width: 72, child: landscape),
                          const SizedBox(width: 15),
                          Expanded(child: caption),
                          const SizedBox(width: 6),
                          if (selected) check else const SizedBox(width: 26),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          landscape,
                          const SizedBox(height: 2),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 22),
                            child: Center(child: caption),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          if (selected && !vertical)
            Positioned(top: -4, right: -3, child: IgnorePointer(child: check)),
        ],
      ),
    );
  }
}
