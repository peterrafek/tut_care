import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Opens a subscription bottom sheet over the current screen: dimmed
/// background, never wider than the content width, never taller than the
/// space under the status bar.
Future<T?> showSubscriptionSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final colors = context.tcColors;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    // No handle in the design; Back and a tap outside close it.
    enableDrag: false,
    // The sheet paints its own background, so it follows a light/dark switch
    // while it is open.
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: isDark
        ? colors.bgOverlay.withValues(alpha: TcDialog.scrim)
        : colors.textPrimary.withValues(alpha: SubscriptionSheet.lightScrim),
    constraints: const BoxConstraints(maxWidth: TcSizes.contentMaxWidth),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height -
            MediaQuery.paddingOf(sheetContext).top,
      ),
      child: builder(sheetContext),
    ),
  );
}

/// The sheet's surface: raised background, rounded top, scrolls when tall,
/// lifted over the keyboard. [children] set their own side margins
/// ([side]), so a line can run from edge to edge.
///
/// The sizes below are the design's own where no token has that value.
class SubscriptionSheet extends StatelessWidget {
  const SubscriptionSheet({super.key, required this.children});

  final List<Widget> children;

  /// How much the screen behind is darkened in light mode.
  static const double lightScrim = 0.43;

  static const double _margin = 22;

  /// The side margins. They don't grow with large text, which needs the width.
  static double side(BuildContext context) =>
      _margin * math.min(1, context.tcScale);

  static const double _bottomGap = 28;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final media = MediaQuery.of(context);

    return TcSystemUiRegion(
      // The navigation bar continues the sheet.
      navigationBarColor: colors.bgSurfaceRaised,
      child: Material(
        color: colors.bgSurfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TcRadius.xl),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _SheetColors(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              // From the screen's edge, and always clear of the system bar.
              bottom: media.viewInsets.bottom +
                  math.max(
                    _bottomGap * scale,
                    media.padding.bottom + TcSpacing.s4,
                  ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// The shared buttons are drawn for the canvas. On a sheet the design gives
/// them other tokens: the outlined one shows the sheet through and uses
/// `bg/brand` for its line and label, and the red one uses `text/danger`.
class _SheetColors extends StatelessWidget {
  const _SheetColors({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.tcColors;
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! TcColors),
          colors.copyWith(
            bgCanvas: colors.bgSurfaceRaised,
            borderStrong: colors.bgBrand,
            textBrand: colors.bgBrand,
            bgDanger: colors.textDanger,
          ),
        ],
      ),
      child: child,
    );
  }
}
