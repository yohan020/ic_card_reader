import 'package:flutter/material.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/localization/app_strings.dart';

class SettingsInset extends StatelessWidget {
  const SettingsInset({super.key, required this.child});

  final Widget child;

  static double gutter(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 356 ? 15 : 20;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter(context)),
        child: child,
      ),
    ),
  );
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.mint = false,
    this.destructive = false,
    this.latest = false,
    this.checking = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback? onTap;
  final bool mint;
  final bool destructive;
  final bool latest;
  final bool checking;

  @override
  Widget build(BuildContext context) {
    final disabled = destructive && onTap == null;
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    final positive = AppColors.positive(context);
    final action = onTap != null;
    final iconColor = disabled
        ? muted
        : destructive
        ? Theme.of(context).colorScheme.error
        : mint
        ? positive
        : accent;
    final iconFill = disabled
        ? AppColors.panel(context)
        : (destructive || mint)
        ? iconColor.withValues(alpha: .1)
        : AppColors.softSurface(context);
    final valueColor = latest
        ? positive
        : action
        ? accent
        : muted;
    final stacked =
        MediaQuery.textScalerOf(context).scale(14) > 17 ||
        (action && usesEnglish(context));
    final value = trailing == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (latest) ...[
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: positive,
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  trailing!,
                  textAlign: stacked ? TextAlign.start : TextAlign.end,
                  style: TextStyle(
                    color: valueColor,
                    fontWeight: latest || action
                        ? FontWeight.w600
                        : FontWeight.w500,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          );
    final detail = subtitle != null
        ? Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              subtitle!,
              style: TextStyle(fontSize: 12, height: 1.45, color: muted),
            ),
          )
        : stacked
        ? value
        : null;
    final showValue = !stacked && value != null;
    return ListTile(
      enabled: !disabled,
      contentPadding: EdgeInsets.zero,
      titleAlignment: ListTileTitleAlignment.center,
      minTileHeight: detail != null
          ? 57
          : action && trailing != null
          ? 56
          : 52,
      minVerticalPadding: 8,
      minLeadingWidth: 34,
      horizontalTitleGap: 12,
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: iconFill,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          height: 1.33,
          fontWeight: FontWeight.w700,
          color: disabled ? muted : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      subtitle: detail,
      trailing: checking
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : !showValue && !action
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width.clamp(0, 720) * .45,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showValue) Flexible(child: value),
                  if (showValue && action) const SizedBox(width: 6),
                  if (action)
                    Icon(Icons.chevron_right_rounded, size: 18, color: muted),
                ],
              ),
            ),
      onTap: onTap,
    );
  }
}

class SettingsDocument extends StatelessWidget {
  const SettingsDocument({
    super.key,
    required this.title,
    required this.children,
    this.selectable = false,
  });
  final String title;
  final List<Widget> children;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      child: SettingsInset(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(backgroundColor: surface, title: Text(title)),
      body: SafeArea(child: selectable ? SelectionArea(child: body) : body),
    );
  }
}

class DocumentHeading extends StatelessWidget {
  const DocumentHeading(this.title, {super.key, this.first = false});
  final String title;
  final bool first;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!first) ...[
        const SizedBox(height: 16),
        Divider(height: 1, color: AppColors.outline(context)),
      ],
      Padding(
        padding: EdgeInsets.only(top: first ? 6 : 16, bottom: 6),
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
    ],
  );
}
