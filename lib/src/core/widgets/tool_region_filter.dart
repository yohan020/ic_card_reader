import 'package:flutter/material.dart';
import '../design/app_theme.dart';
import '../localization/app_strings.dart';

// A zero-duration AnimatedSize can notify during layout. Skip it entirely.
Widget _resize({
  required Duration duration,
  required Widget child,
  required Curve curve,
  Alignment alignment = Alignment.center,
}) => duration == Duration.zero
    ? child
    : AnimatedSize(
        duration: duration,
        curve: curve,
        alignment: alignment,
        child: child,
      );

class ToolRegionFilter extends StatefulWidget {
  const ToolRegionFilter({
    super.key,
    required this.label,
    required this.regions,
    required this.selected,
    required this.onSelect,
  });
  final String Function(String?) label;
  final List<String> regions;
  final String? selected;
  final ValueChanged<String?> onSelect;
  @override
  State<ToolRegionFilter> createState() => _ToolRegionFilterState();
}

class _ToolRegionFilterState extends State<ToolRegionFilter> {
  bool expanded = false;
  final keys = <String?, GlobalKey>{};
  void _collapse(String? region) {
    setState(() => expanded = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || expanded) return;
      final target = keys[region]?.currentContext;
      if (target != null) {
        Scrollable.of(target, axis: Axis.horizontal).position.ensureVisible(
          target.findRenderObject()!,
          alignment: .5,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final items = [
      for (final region in <String?>[null, ...widget.regions])
        _RegionButton(
          key: keys.putIfAbsent(region, () => GlobalKey()),
          region: region,
          label: widget.label(region),
          selected: region == widget.selected,
          duration: duration,
          onTap: () {
            FocusScope.of(context).unfocus();
            widget.onSelect(region);
            _collapse(region);
          },
        ),
    ];
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _resize(
              duration: duration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: expanded
                  ? Wrap(spacing: 6, children: items)
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(spacing: 6, children: items),
                    ),
            ),
          ),
          Semantics(
            expanded: expanded,
            child: IconButton(
              key: const ValueKey('guide-region-toggle'),
              tooltip: expanded
                  ? localized(context, '지역 접기', 'Collapse regions', '地域を閉じる')
                  : localized(
                      context,
                      '전체 지역 펼치기',
                      'Show all regions',
                      '地域をすべて表示',
                    ),
              onPressed: () {
                FocusScope.of(context).unfocus();
                if (expanded) {
                  _collapse(widget.selected);
                } else {
                  setState(() => expanded = true);
                }
              },
              icon: AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: duration,
                child: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionButton extends StatelessWidget {
  const _RegionButton({
    super.key,
    required this.region,
    required this.label,
    required this.selected,
    required this.duration,
    required this.onTap,
  });
  final String? region;
  final String label;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final ink = selected
        ? (dark ? AppColors.ink : Colors.white)
        : AppColors.mutedText(context);
    return Semantics(
      key: ValueKey('region-${region ?? 'all'}'),
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: selected
                    ? (dark ? AppColors.darkAccent : AppColors.hero(context))
                    : AppColors.panel(context),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _resize(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    child: selected
                        ? SizedBox(
                            width: 20,
                            child: Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: ink,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: ink,
                      ),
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
}
