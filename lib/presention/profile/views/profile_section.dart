import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A small heading over a rounded card of rows with hairlines between them.
class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
    this.label,
    required this.rows,
    required this.gap,
    required this.labelGap,
  });

  /// Null for a card without a heading.
  final String? label;
  final List<Widget> rows;

  /// Space above the heading (or the card), and between the heading and
  /// the card.
  final double gap;
  final double labelGap;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: gap * scale),
        if (label case final label?) ...[
          Semantics(
            header: true,
            child: Text(
              label,
              style: t.labelMedium.copyWith(color: c.textSecondary),
            ),
          ),
          SizedBox(height: labelGap * scale),
        ],
        Container(
          // The outline is drawn over the rows so their square corners never
          // cover it; the 1px padding keeps the rows inside it.
          padding: const EdgeInsets.all(1),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.bgSurfaceRaised,
            borderRadius: TcRadius.lgAll,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: TcRadius.lgAll,
            border: Border.all(color: c.borderSubtle),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: c.borderSubtle),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
