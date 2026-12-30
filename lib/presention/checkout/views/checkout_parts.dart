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

/// The refund line under the methods: a clock and one sentence in a plain
/// bordered card (not a banner: there is no title and no accent).
class CheckoutNote extends StatelessWidget {
  const CheckoutNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(TcSpacing.cardPadding * scale),
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: TcRadius.mdAll,
          border: Border.all(color: c.borderSubtle, width: TcBorders.regular),
        ),
        child: Row(
          spacing: TcSpacing.s12 * scale,
          children: [
            TcIcon(AppIcons.clock, color: c.textBrand),
            Expanded(
              child: Text(
                text,
                style: context.tcText.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
