import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../subscription/views/subscription_sheet.dart';

/// Asks before leaving for Google Play to cancel. Completes with true for
/// "Yes, cancel subscription"; closing the sheet any other way keeps the plan.
Future<bool> showCancelSubscriptionSheet(
  BuildContext context, {
  required String planName,
  required String endDate,
}) async =>
    await showSubscriptionSheet<bool>(
      context,
      builder: (_) =>
          CancelSubscriptionSheet(planName: planName, endDate: endDate),
    ) ??
    false;

/// "Cancel your {plan} subscription?": what happens next, then the two
/// answers. Google Play does the cancelling, not the app.
class CancelSubscriptionSheet extends StatelessWidget {
  const CancelSubscriptionSheet({
    super.key,
    required this.planName,
    required this.endDate,
  });

  final String planName;

  /// The day the plan is paid up to, in the language's digits.
  final String endDate;

  static const double _top = 23;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return SubscriptionSheet(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            SubscriptionSheet.side(context),
            _top * scale,
            SubscriptionSheet.side(context),
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TcFocusOnOpen(
                child: TcWholeWords(
                  child: Text(
                    LocaleKeys.cancelSubscriptionTitle.tr(args: [planName]),
                    style: text.titleMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: TcSpacing.s8 * scale),
              Text(
                LocaleKeys.cancelSubscriptionMessage.tr(
                  args: [planName, endDate],
                ),
                style: text.bodyMedium.copyWith(color: colors.textSecondary),
              ),
              SizedBox(height: TcSpacing.s20 * scale),
              TcButton(
                label: LocaleKeys.cancelSubscriptionConfirm.tr(),
                variant: TcButtonVariant.danger,
                labelStyle: text.labelMedium,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              SizedBox(height: TcSpacing.s12 * scale),
              TcButton(
                label: LocaleKeys.cancelSubscriptionKeep.tr(),
                variant: TcButtonVariant.secondary,
                labelStyle: text.labelMedium,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
