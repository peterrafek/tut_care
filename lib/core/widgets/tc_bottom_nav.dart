import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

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
///
/// With large text a label of two words takes two lines, and each tab is as
/// wide as its words need. Only where the tabs still can't stand next to each
/// other do all labels stop growing, at the largest size that fits.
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

  /// Between two labels, where large text brings them together.
  static const double _labelGap = TcSpacing.s8;

  /// Figma (Profile frames): only the top corners are rounded.
  static const double _radius = 40;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final inset = MediaQuery.paddingOf(context);
    final pad = TcSpacing.s8 * scale;
    // The sides don't grow: the labels need the room.
    final side = TcSpacing.s8 * math.min(1, scale);
    // Docked: full width and down to the screen edge; the surface runs under
    // the system gesture area while the tabs stay above it.
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: _minHeight * scale + inset.bottom),
      padding: EdgeInsets.fromLTRB(
        side + inset.left,
        pad,
        side + inset.right,
        pad + inset.bottom,
      ),
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(_radius),
        ),
        boxShadow: TcShadows.bottomNav(c.shadow),
      ),
      child: isLargeText(context)
          ? Align(
              heightFactor: 1,
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _largeText(context, constraints.maxWidth),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < items.length; i++)
                  Flexible(child: _button(i)),
              ],
            ),
    );
  }

  _NavButton _button(int i, {TextScaler? largeText}) => _NavButton(
        item: items[i],
        selected: i == currentIndex,
        position: i + 1,
        total: items.length,
        largeText: largeText,
        onTap: () => onTap(i),
      );

  Widget _largeText(BuildContext context, double width) {
    final labels = [
      for (var i = 0; i < items.length; i++)
        measureText(
          context,
          items[i].label,
          _NavButton.labelStyle(context, selected: i == currentIndex),
        ),
    ];
    double tab(double text) => math.max(TcSizes.touchMin, text + _labelGap);

    // On one line each if that fits, otherwise a line for each word.
    var widths = [for (final l in labels) tab(l.line)];
    var fit = 1.0;
    if (widths.sum > width) {
      final words = [for (final l in labels) l.word];
      fit = _largestFit(words, width);
      widths = [for (final word in words) tab(word * fit)];
    }
    // The selected tab's indicator takes what is left.
    final indicator = _NavButton.indicatorWidth * context.tcScale;
    final missing = indicator - widths[currentIndex];
    if (missing > 0) {
      widths[currentIndex] += math.min(
        missing,
        math.max(0, width - widths.sum),
      );
    }

    final scaler = TextScaler.linear(
      MediaQuery.textScalerOf(context).scale(1) * fit,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // The icons stay on one line, however many lines the labels have.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          SizedBox(width: widths[i], child: _button(i, largeText: scaler)),
      ],
    );
  }

  /// The share of their size, at most 1, at which tabs with these [words] fit
  /// into [width] together. A tab is never narrower than a tap target.
  static double _largestFit(List<double> words, double width) {
    final growing = [...words];
    var left = width;
    while (growing.isNotEmpty) {
      final fit = (left - _labelGap * growing.length) / growing.sum;
      final narrow = [
        for (final word in growing)
          if (word * fit + _labelGap < TcSizes.touchMin) word,
      ];
      if (narrow.isEmpty) return fit.clamp(0.0, 1.0);
      narrow.forEach(growing.remove);
      left -= TcSizes.touchMin * narrow.length;
    }
    return 1;
  }
}

extension on List<double> {
  double get sum => fold(0, (a, b) => a + b);
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.position,
    required this.total,
    required this.onTap,
    this.largeText,
  });

  final TcNavItem item;
  final bool selected;
  final int position;
  final int total;
  final VoidCallback onTap;

  /// Set with large text: the label's size, at which each of its words fits.
  final TextScaler? largeText;

  static const double _itemHeight = 64;
  static const double indicatorWidth = 56;
  static const double _indicatorHeight = 32;

  static TextStyle labelStyle(BuildContext context, {required bool selected}) {
    final c = context.tcColors;
    final t = context.tcText;
    return selected
        ? t.labelMedium.copyWith(color: c.textBrand)
        : t.caption.copyWith(color: c.textSecondary);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final style = labelStyle(context, selected: selected);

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
            constraints: BoxConstraints(
              minHeight: largeText == null ? _itemHeight * scale : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: TcSpacing.s4 * scale,
              children: [
                Container(
                  width: indicatorWidth * scale,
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
                if (largeText == null)
                  // Five labels must fit one row on a narrow phone too.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(item.label, maxLines: 1, style: style),
                  )
                else
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    textScaler: largeText,
                    style: style,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
