import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../payment_data/payment_models.dart';
import '../../payment_method/views/payment_sheet.dart';

/// Opens "Remove Visa •••• 1234?" over the current screen. Completes with
/// true when the client confirms, and with false or null otherwise.
Future<bool?> showRemoveCardSheet(
  BuildContext context, {
  required SavedCard card,
}) =>
    showPaymentSheet<bool>(
      context,
      builder: (_) => RemoveCardSheet(card: card),
    );

/// Asks to confirm removing the saved Visa: Remove card or Cancel.
///
class RemoveCardSheet extends StatelessWidget {
  const RemoveCardSheet({super.key, required this.card});

  final SavedCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final title = LocaleKeys.removeCardTitle.tr(
      args: [
        LocaleKeys.paymentCardTitle.tr(args: [context.localDigits(card.last4)]),
      ],
    );
    return PaymentSheetSurface(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: t.titleMedium.copyWith(color: c.textPrimary),
          ),
        ),
        Text(
          LocaleKeys.removeCardMessage.tr(),
          style: t.caption.copyWith(color: c.textSecondary),
        ),
        TcButton(
          label: LocaleKeys.removeCardRemove.tr(),
          variant: TcButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        TcButton(
          label: LocaleKeys.removeCardCancel.tr(),
          variant: TcButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
