import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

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
