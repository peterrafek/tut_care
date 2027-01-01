import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'tc_button.dart';
import 'tc_whole_words.dart';

/// Opens [builder]'s dialog over the current screen, dimming it like the
/// bottom sheets do.
///
/// The route itself is not dismissible; the [TcDialog] it shows decides what
/// a tap outside and the system Back do (so they can be switched off while a
/// request runs). Completes with what the dialog popped with, or null when it
/// was dismissed.
Future<T?> showTcDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final colors = context.tcColors;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierColor: colors.bgOverlay.withValues(alpha: TcDialog.scrim),
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// A modal dialog: a title, a message and two stacked buttons (primary on
/// top).
///
/// Screen readers move to the dialog when it opens and read the title and the
/// message; a message with [isAlert] is read again whenever it changes (an
/// error). Nothing closes it by itself.
class TcDialog extends StatelessWidget {
  const TcDialog({
    super.key,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    this.isAlert = false,
    this.busy = false,
    this.dismissible = true,
    this.onDismiss,
  });

  final String title;
  final String message;

  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  /// [message] is an error: announced when it appears, in the danger colour.
  final bool isAlert;

  /// A request started by the primary button is running: it shows a spinner
  /// and both buttons ignore taps. Tapping outside and Back are switched off
  /// too.
  final bool busy;

  /// Whether a tap outside the card and the system Back close the dialog.
  final bool dismissible;

  /// Called on a tap outside the card, when [dismissible] and not [busy].
  final VoidCallback? onDismiss;

  /// How much of `color/bg/overlay` darkens the screen behind the dialog.
  static const double scrim = 0.72;

  static const double maxWidth = 340;

  /// Space between the card and the screen's edges.
  static const double _margin = 24;

  bool get _canDismiss => dismissible && !busy;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    // The sides don't grow with large text, which needs the width.
    final side = math.min(1.0, scale);
    final screen = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: _canDismiss,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: '$title. $message',
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _canDismiss ? onDismiss : null,
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _margin * side,
                    vertical: _margin * scale,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth * scale,
                      maxHeight: screen.height - 2 * _margin * scale,
                    ),
                    child: Material(
                      color: c.bgSurfaceRaised,
                      shape: const RoundedRectangleBorder(
                        borderRadius: TcRadius.lgAll,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: TcSpacing.s24 * side,
                          vertical: TcSpacing.s24 * scale,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: TcWholeWords(
                                child: Text(
                                  title,
                                  style: t.titleMedium.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: TcSpacing.s8 * scale),
                            Semantics(
                              liveRegion: isAlert,
                              child: TcWholeWords(
                                child: Text(
                                  message,
                                  style: t.bodyMedium.copyWith(
                                    color: isAlert
                                        ? c.textDanger
                                        : c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: TcSpacing.s24 * scale),
                            TcButton(
                              label: primaryLabel,
                              loading: busy,
                              // While busy the button swallows taps and keeps its look.
                              onPressed: onPrimary,
                            ),
                            SizedBox(height: TcSpacing.s12 * scale),
                            TcButton(
                              label: secondaryLabel,
                              variant: TcButtonVariant.secondary,
                              onPressed: busy ? null : onSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
