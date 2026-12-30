import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';

/// One tab of [TcBottomNav].
@immutable
class TcNavItem {
  const TcNavItem({required this.icon, required this.label});

  /// Asset from `AppIcons`.
  final String icon;
  final String label;
}

/// Figma components "Bottom Nav" (218:174) + "Nav Item" (218:85).
///
/// Full-width bar docked to the bottom edge (top radius 40, padding 8, min
/// height 88 above the system inset) with icon + always-visible label.
/// Active tab = filled 56×32 indicator + bold brand-coloured label +
/// "selected" semantics.
///
/// Client: Live · Bookings · Home · Smart Scan · Profile.
/// Assistant: Requests · Jobs · Earnings · Profile.
/// Tab order follows the reading direction, so it mirrors in Arabic.
class TcBottomNav extends StatelessWidget {
  const TcBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<TcNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double _minHeight = 88;

  /// Figma (Profile frames): only the top corners are rounded.
  static const double _radius = 40;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final inset = MediaQuery.paddingOf(context);
    final pad = TcSpacing.s8 * scale;
    // Docked: full width and down to the screen edge; the surface runs under
    // the system gesture area while the tabs stay above it.
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: _minHeight * scale + inset.bottom),
      padding: EdgeInsets.fromLTRB(
        pad + inset.left,
        pad,
        pad + inset.right,
        pad + inset.bottom,
      ),
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(_radius),
        ),
        boxShadow: TcShadows.bottomNav(c.shadow),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < items.length; i++)
            Flexible(
              child: _NavButton(
                item: items[i],
                selected: i == currentIndex,
                position: i + 1,
                total: items.length,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.position,
    required this.total,
    required this.onTap,
  });

  final TcNavItem item;
  final bool selected;
  final int position;
  final int total;
  final VoidCallback onTap;

  static const double _itemHeight = 64;
  static const double _indicatorWidth = 56;
  static const double _indicatorHeight = 32;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    final labelStyle = selected
        ? t.labelMedium.copyWith(color: c.textBrand)
        : t.caption.copyWith(color: c.textSecondary);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: item.label,
      hint: LocaleKeys.navTabPosition.tr(args: ['$position', '$total']),
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: TcRadius.fullAll,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _itemHeight * scale),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: TcSpacing.s4 * scale,
              children: [
                Container(
                  width: _indicatorWidth * scale,
                  height: _indicatorHeight * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? c.bgBrandSubtle : null,
                    borderRadius: TcRadius.fullAll,
                  ),
                  child: TcIcon(
                    item.icon,
                    color: selected ? c.textBrand : c.textPrimary,
                  ),
                ),
                // Five labels must fit one row even at large text sizes;
                // shrink instead of clipping or wrapping.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(item.label, maxLines: 1, style: labelStyle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
