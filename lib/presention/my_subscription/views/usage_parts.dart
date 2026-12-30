import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A bordered card holding the lines of [children], one under the other.
///
/// Same card as the subscription summary: raised surface, 16 padding, subtle
/// border.
class UsageCard extends StatelessWidget {
  const UsageCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: TcSpacing.s12 * scale,
        children: children,
      ),
    );
  }
}

/// One sentence about what is left ("4 images left today"), read as a whole.
class UsageLine extends StatelessWidget {
  const UsageLine(this.text, {super.key, this.strong = false});

  final String text;

  /// The plan name line: a title, not a quiet sentence.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    return Semantics(
      container: true,
      label: text,
      header: strong,
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          style: strong
              ? t.titleMedium.copyWith(color: c.textPrimary)
              : t.bodyMedium.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}
