import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../accessibility/tc_focus_on_open.dart';
import '../theme/theme.dart';
import 'tc_content_width.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// A round icon, a title and a line of explanation, centred in the room it
/// is given; it scrolls when large text leaves too little.
///
/// Used by the full-screen outcomes ("No one is available yet", "Request
/// cancelled"). Figma: 96 circle holding the icon, 16 between the parts.
class TcStatusMessage extends StatelessWidget {
  const TcStatusMessage({
    super.key,
    required this.icon,
    required this.iconSize,
    required this.iconColor,
    required this.circleColor,
    required this.title,
    required this.message,
    this.messageSemantics,
    this.focusTitle = false,
    this.badge,
  });

  final String icon;

  /// Size of [icon] at 100%.
  final double iconSize;
  final Color iconColor;
  final Color circleColor;
  final String title;
  final String message;

  /// What a screen reader says instead of [message].
  final String? messageSemantics;

  /// Moves the screen reader to [title] when the screen opens.
  final bool focusTitle;

  /// Optional pill above the circle, e.g. a status chip.
  final Widget? badge;

  static const double circleSize = 96;
  static const double _gap = TcSpacing.s16;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final pad = TcSpacing.s16 * scale;
    final heading = TcWholeWords(
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: text.titleLarge.copyWith(color: colors.textPrimary),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: TcSpacing.s24 * scale,
          vertical: pad,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                box.hasBoundedHeight ? math.max(0, box.maxHeight - 2 * pad) : 0,
          ),
          child: Center(
            child: TcContentWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap * scale,
                children: [
                  if (badge != null) Center(child: badge),
                  Center(
                    child: ExcludeSemantics(
                      child: Container(
                        width: circleSize * scale,
                        height: circleSize * scale,
                        decoration: BoxDecoration(
                          color: circleColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: TcIcon(icon, size: iconSize, color: iconColor),
                      ),
                    ),
                  ),
                  if (focusTitle)
                    TcFocusOnOpen(child: heading)
                  else
                    Semantics(header: true, child: heading),
                  TcWholeWords(
                    child: Text(
                      message,
                      semanticsLabel: messageSemantics,
                      textAlign: TextAlign.center,
                      style:
                          text.bodyLarge.copyWith(color: colors.textSecondary),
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
