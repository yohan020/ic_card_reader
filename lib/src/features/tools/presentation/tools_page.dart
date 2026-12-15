import 'package:flutter/material.dart';

import '../../../core/design/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/main_page_header.dart';

part 'tools_illustrations.dart';

class ToolsPage extends StatelessWidget {
  const ToolsPage({
    super.key,
    required this.onOpenPassComparison,
    required this.onOpenContactless,
    required this.onOpenCoinLocker,
    this.onOpenStationMaps,
    this.onOpenAlightingTimer,
  });

  final VoidCallback onOpenPassComparison;
  final VoidCallback onOpenContactless;
  final VoidCallback onOpenCoinLocker;
  final VoidCallback? onOpenStationMaps;
  final VoidCallback? onOpenAlightingTimer;

  @override
  Widget build(BuildContext context) {
    final l10n = strings(context);
    return AppPage(
      padding: MainPageHeader.pagePadding,
      children: [
        MainPageHeader(title: l10n.tools),
        LayoutBuilder(
          builder: (context, constraints) {
            final tiles = [
              _ToolTile(
                key: const ValueKey('tools-pass-comparison'),
                art: _ToolArt.passes,
                title: l10n.comparePasses,
                description: localized(
                  context,
                  '운임과 패스 가격 비교',
                  'Fares vs. pass prices',
                  '運賃とパス代を比較',
                ),
                semanticsHint: l10n.comparePassesHint,
                onTap: onOpenPassComparison,
              ),
              _ToolTile(
                key: const ValueKey('tools-contactless'),
                art: _ToolArt.contactless,
                title: l10n.contactlessRoutes,
                description: localized(
                  context,
                  '은행카드 터치 승차',
                  'Tap to ride with a bank card',
                  'クレジットカード等で乗車',
                ),
                onTap: onOpenContactless,
              ),
              _ToolTile(
                key: const ValueKey('tools-coin-locker'),
                art: _ToolArt.lockers,
                title: l10n.findLockers,
                description: localized(
                  context,
                  '역·공항별 위치 안내',
                  'Stations and airports',
                  '駅・空港別の案内',
                ),
                semanticsHint: l10n.findLockersHint,
                onTap: onOpenCoinLocker,
              ),
              if (onOpenStationMaps != null)
                _ToolTile(
                  key: const ValueKey('tools-station-maps'),
                  art: _ToolArt.map,
                  title: localized(context, '역 구내도', 'Station maps', '駅構内図'),
                  description: localized(
                    context,
                    '운영사 공식 도면',
                    'Official maps by operator',
                    '事業者別の公式図',
                  ),
                  onTap: onOpenStationMaps!,
                ),
            ];
            final oneColumn =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(16) > 22.4;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (onOpenAlightingTimer != null) ...[
                  _ToolTile(
                    key: const ValueKey('tools-alighting-timer'),
                    art: _ToolArt.alert,
                    title: localized(
                      context,
                      '하차 알림',
                      'Alighting alerts',
                      '降車通知',
                    ),
                    description: localized(
                      context,
                      '시간표 기준으로\n하차 알림을 예약해요',
                      'Set a reminder using\nthe train timetable',
                      '時刻表に合わせて\n降車通知を予約',
                    ),
                    onTap: onOpenAlightingTimer!,
                  ),
                  const SizedBox(height: 14),
                ],
                for (var i = 0; i < tiles.length; i += oneColumn ? 1 : 2) ...[
                  if (i > 0) const SizedBox(height: 12),
                  if (oneColumn || i + 1 == tiles.length)
                    tiles[i]
                  else
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: tiles[i]),
                          const SizedBox(width: 12),
                          Expanded(child: tiles[i + 1]),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 18),
                _ExternalLinksNote(hasMaps: onOpenStationMaps != null),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ExternalLinksNote extends StatelessWidget {
  const _ExternalLinksNote({required this.hasMaps});

  final bool hasMaps;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.mutedText(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.open_in_new_rounded, size: 16, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            hasMaps
                ? localized(
                    context,
                    '락커 안내와 구내도는 외부 링크로 열려요.',
                    'Locker guides and maps open in your browser.',
                    'ロッカー案内と構内図は外部サイトで開きます。',
                  )
                : localized(
                    context,
                    '락커 안내는 외부 링크로 열려요.',
                    'Locker guides open in your browser.',
                    'ロッカーの案内は外部サイトで開きます。',
                  ),
            style: TextStyle(fontSize: 13, height: 1.45, color: color),
          ),
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    super.key,
    required this.art,
    required this.title,
    required this.description,
    this.semanticsHint,
    required this.onTap,
  });

  final _ToolArt art;
  final String title;
  final String description;
  final String? semanticsHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: title,
    hint: (semanticsHint ?? description).replaceAll('\n', ' '),
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      borderRadius: BorderRadius.circular(20),
      color: art.surface(context),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: art == _ToolArt.alert
            ? _AlertFeature(title: title, description: description)
            : ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 168),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 10, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomPaint(
                        painter: _ToolPainter(art),
                        size: const Size.square(56),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          color: AppColors.mutedText(context),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}

/// One tap target. The white label is a visual affordance inside the tile.
class _AlertFeature extends StatelessWidget {
  const _AlertFeature({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scaled = MediaQuery.textScalerOf(context).scale(14);
      final stacked = scaled * 16 > constraints.maxWidth;
      final artworkFraction = usesEnglish(context) ? .36 : .44;
      final width = stacked
          ? 100.0
          : (constraints.maxWidth * artworkFraction).clamp(94.0, 145.0);
      final train = CustomPaint(
        painter: const _ToolPainter(_ToolArt.alert),
        size: Size(width, width * 118 / 145),
      );
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 164),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 10, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (stacked) train,
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 23,
                        height: 1.3,
                        letterSpacing: -.6,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DecoratedBox(
                      decoration: const ShapeDecoration(
                        color: Colors.white,
                        shape: StadiumBorder(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                localized(
                                  context,
                                  '알림 설정',
                                  'Set alert',
                                  '通知設定',
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.35,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.skyDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 17,
                              color: AppColors.skyDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!stacked) train,
          ],
        ),
      );
    },
  );
}
