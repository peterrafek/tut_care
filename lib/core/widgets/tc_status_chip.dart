import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// A pill with a 16px icon and a word, e.g. "Payment failed".
///
/// Figma: 12 either side, 6 above and below the text (32 high in English),
/// 8 between the icon and the word, Caption text.
class TcStatusChip extends StatelessWidget {
  const TcStatusChip({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String icon;
  final String label;
  final Color background;

  /// Colour of the icon and the word.
  final Color foreground;

  static const double _iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        // The sides don't grow with large text, which needs the width.
        horizontal: TcSpacing.s12 * math.min(1, scale),
        vertical: 6 * scale,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: TcRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: TcSpacing.s8 * math.min(1, scale),
        children: [
          ExcludeSemantics(
            child: TcIcon(icon, size: _iconSize, color: foreground),
          ),
          Flexible(
            child: TcWholeWords(
              child: Text(
                label,
                style: context.tcText.caption.copyWith(color: foreground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
