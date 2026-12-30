import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Opens a Payment bottom sheet (Add new Visa, Remove card) over the current
/// screen: dimmed background, never wider than the content width, never
/// taller than the space under the status bar.
Future<T?> showPaymentSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final colors = context.tcColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    // The sheet paints its own background, so it follows a light/dark switch
    // while it is open.
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: colors.bgOverlay.withValues(alpha: TcDialog.scrim),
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
/// lifted over the keyboard.
class PaymentSheetSurface extends StatelessWidget {
  const PaymentSheetSurface({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    return TcSystemUiRegion(
      // The navigation bar continues the sheet.
      navigationBarColor: c.bgSurfaceRaised,
      child: Material(
        color: c.bgSurfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TcRadius.lg),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              TcSpacing.s24 * scale,
              TcSpacing.s24 * scale,
              TcSpacing.s24 * scale,
              TcSpacing.s24 * scale + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TcSpacing.s12 * scale,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
