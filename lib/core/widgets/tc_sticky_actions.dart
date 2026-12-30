import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Figma "Sticky actions": the action pinned below a screen's scrolling
/// content, with a 1px `border/subtle` line on top.
class TcStickyActions extends StatelessWidget {
  const TcStickyActions({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgCanvas,
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            TcSpacing.s24 * scale,
            TcSpacing.s16 * scale,
            TcSpacing.s24 * scale,
            TcSpacing.s20 * scale,
          ),
          child: child,
        ),
      ),
    );
  }
}
