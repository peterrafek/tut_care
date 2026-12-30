import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// One line of the summary: what it is, then its value at the end.
class CheckoutSummaryRow {
  const CheckoutSummaryRow({required this.label, required this.value});

  final String label;
  final String value;
}

/// The card at the top of Checkout: plan, total and renewal.
///
/// Figma: a bordered card, 16 padding, each row a quiet label at the start and
/// a bold value at the end. Read as one line per row, "Plan, Pro, monthly".
class CheckoutSummaryCard extends StatelessWidget {
  const CheckoutSummaryCard({super.key, required this.rows});

  final List<CheckoutSummaryRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(TcSpacing.cardPadding * scale),
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: TcRadius.mdAll,
        border: Border.all(color: c.borderSubtle, width: TcBorders.regular),
      ),
      child: Column(
        spacing: TcSpacing.s12 * scale,
        children: [
          for (final row in rows)
            MergeSemantics(
              child: Semantics(
                label: '${row.label}, ${row.value}',
                excludeSemantics: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TcSpacing.s16 * scale,
                  children: [
                    Text(
                      row.label,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                    Expanded(
                      child: Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: t.caption.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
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
  }
}

enum CheckoutNoticeKind { info, success, error }

/// One line about the purchase under the summary card: confirming, pending,
/// failed or restored. Same shape as `TcBanner` (accent on the start edge),
/// but with a single message. A live region, so a screen reader says it as
/// soon as it appears.
class CheckoutNotice extends StatelessWidget {
  const CheckoutNotice({super.key, required this.kind, required this.message});

  final CheckoutNoticeKind kind;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final (background, accent, foreground, icon) = switch (kind) {
      CheckoutNoticeKind.info => (
          c.bgBrandSubtle,
          c.bgBrand,
          c.textBrand,
          AppIcons.info,
        ),
      CheckoutNoticeKind.success => (
          c.bgSuccessSubtle,
          c.textSuccess,
          c.textSuccess,
          AppIcons.check,
        ),
      CheckoutNoticeKind.error => (
          c.bgDangerSubtle,
          c.borderDanger,
          c.textDanger,
          AppIcons.alert,
        ),
    };

    return Semantics(
      liveRegion: true,
      container: true,
      label: message,
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsetsDirectional.all(TcSpacing.s16 * scale),
        decoration: BoxDecoration(
          color: background,
          borderRadius: TcRadius.mdAll,
          border: BorderDirectional(
            start: BorderSide(color: accent, width: TcBorders.strong),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TcSpacing.s12 * scale,
          children: [
            TcIcon(icon, color: foreground),
            Expanded(
              child: Text(
                message,
                style: t.bodyMedium.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
