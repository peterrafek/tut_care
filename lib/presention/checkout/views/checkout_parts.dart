import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

enum CheckoutNoticeKind { info, success, error }

/// One line about the subscription: a purchase that is being confirmed, is
/// pending or failed, the trial, or a limit that was reached. Same shape as
/// `TcBanner` (accent on the start edge), but with a single message and, if
/// there is something to do about it, an action under it. The message is a
/// live region, so a screen reader says it as soon as it appears.
class CheckoutNotice extends StatelessWidget {
  const CheckoutNotice({
    super.key,
    required this.kind,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final CheckoutNoticeKind kind;
  final String message;

  /// The action's label; shown when [onAction] is set too.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final (background, accent, foreground, icon) = switch (kind) {
      CheckoutNoticeKind.info => (
          c.bgBrandSubtle,
          c.bgBrand,
          c.textBrand,
          AppIcons.info,
        ),
      CheckoutNoticeKind.success => (
          c.bgSuccessSubtle,
          c.textSuccess,
          c.textSuccess,
          AppIcons.check,
        ),
      CheckoutNoticeKind.error => (
          c.bgDangerSubtle,
          c.borderDanger,
          c.textDanger,
          AppIcons.alert,
        ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.symmetric(
        // The sides don't grow with large text, which needs the width.
        horizontal: TcSpacing.s16 * math.min(1, scale),
        vertical: TcSpacing.s16 * scale,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: TcRadius.mdAll,
        border: BorderDirectional(
          start: BorderSide(color: accent, width: TcBorders.strong),
        ),
      ),
      child: Column(
        spacing: TcSpacing.s12 * scale,
        children: [
          TcWordRow(
            alignTop: true,
            gap: TcSpacing.s12 * scale,
            leading: TcIcon(icon, color: foreground),
            child: Semantics(
              liveRegion: true,
              container: true,
              label: message,
              excludeSemantics: true,
              child: Text(
                message,
                style: t.bodyMedium.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TcButton(
              label: actionLabel!,
              variant: TcButtonVariant.secondary,
              minHeight: TcSizes.touchMin,
              labelStyle: t.labelMedium,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
