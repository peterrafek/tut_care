import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../views_model/subscription_plan.dart';

/// The Weekly / Monthly / Yearly switch above the plans.
///
/// Not in the Figma frames, so it is built from the design tokens in the
/// style of the other controls: a pill with a 1.5px `border/default` outline,
/// 48px tall segments, and the chosen segment filled with `bg/brand`.
/// Announced as a radio group ("Monthly, selected, 2 of 3").
class BillingToggle extends StatelessWidget {
  const BillingToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final BillingPeriod selected;
  final ValueChanged<BillingPeriod> onChanged;

  static String labelOf(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionPeriodWeekly.tr(),
        BillingPeriod.monthly => LocaleKeys.subscriptionPeriodMonthly.tr(),
        BillingPeriod.yearly => LocaleKeys.subscriptionPeriodYearly.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return Semantics(
      container: true,
      label: LocaleKeys.subscriptionBillingPeriod.tr(),
      child: Container(
        padding: EdgeInsets.symmetric(
          // The sides don't grow with large text, which needs the width.
          horizontal: TcSpacing.s4 * math.min(1, scale),
          vertical: TcSpacing.s4 * scale,
        ),
        decoration: BoxDecoration(
          color: colors.bgSurfaceRaised,
          borderRadius: TcRadius.fullAll,
          border: Border.all(
            color: colors.borderDefault,
            width: TcBorders.regular,
          ),
        ),
        child: Row(
          children: [
            for (final period in BillingPeriod.values)
              Expanded(
                child: _Segment(
                  label: labelOf(period),
                  selected: period == selected,
                  position: period.index + 1,
                  total: BillingPeriod.values.length,
                  onTap: () => onChanged(period),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.position,
    required this.total,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final int position;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return Semantics(
      container: true,
      button: true,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      hint: LocaleKeys.commonPositionOf.tr(args: ['$position', '$total']),
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: TcRadius.fullAll,
            child: Container(
              constraints: BoxConstraints(minHeight: TcSizes.touchMin * scale),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: TcSpacing.s8 * math.min(1, scale),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? colors.bgBrand : Colors.transparent,
                borderRadius: TcRadius.fullAll,
              ),
              // Three labels share one row at any text size: shrink rather
              // than clip or wrap.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: selected
                      ? text.labelMedium.copyWith(color: colors.textOnBrand)
                      : text.bodyMedium.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
