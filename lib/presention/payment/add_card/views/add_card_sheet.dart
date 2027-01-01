import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../payment_method/views/payment_sheet.dart';
import '../views_model/card_input_formatters.dart';

/// Opens "Add new Visa" over the current screen.
///
/// Completes with the last four digits of the card when the client saves it,
/// and with null when they cancel or dismiss the sheet. Only those four
/// digits leave the sheet: the full number, the name, the expiry and the CVV
/// stay in its text fields and are dropped with them.
Future<String?> showAddCardSheet(BuildContext context) =>
    showPaymentSheet<String>(
      context,
      builder: (_) => const AddCardSheet(),
    );

/// "Add new Visa": card number, name, expiry and CVV, then Save or Cancel.
///
/// Save is off until the number has 16 digits, the name is filled in, the
/// expiry has four digits and the CVV has three or four.
class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key});

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _number = TextEditingController();
  final _name = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();

  /// The sheet's result: the card's last four digits, or null while the form
  /// isn't complete.
  String? get _last4 {
    final number = _number.text.replaceAll(RegExp(r'\D'), '');
    final expiry = _expiry.text.replaceAll(RegExp(r'\D'), '');
    final complete = number.length == 16 &&
        _name.text.trim().isNotEmpty &&
        expiry.length == 4 &&
        _cvv.text.length >= 3;
    return complete ? number.substring(12) : null;
  }

  @override
  void dispose() {
    _number.dispose();
    _name.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;

    return PaymentSheetSurface(
      children: [
        Semantics(
          header: true,
          child: Text(
            LocaleKeys.addCardTitle.tr(),
            style: context.tcText.titleMedium.copyWith(
              color: c.textPrimary,
            ),
          ),
        ),
        TcTextField(
          label: LocaleKeys.addCardCardNumber.tr(),
          hint: LocaleKeys.addCardCardNumberHint.tr(),
          controller: _number,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.creditCardNumber],
          inputFormatters: const [cardNumberFormatter],
        ),
        TcTextField(
          label: LocaleKeys.addCardName.tr(),
          hint: LocaleKeys.addCardNameHint.tr(),
          controller: _name,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.creditCardName],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TcSpacing.s12 * scale,
          children: [
            Expanded(
              child: TcTextField(
                label: LocaleKeys.addCardExpiry.tr(),
                hint: LocaleKeys.addCardExpiryHint.tr(),
                controller: _expiry,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.creditCardExpirationDate,
                ],
                inputFormatters: const [expiryFormatter],
              ),
            ),
            Expanded(
              child: TcTextField(
                label: LocaleKeys.addCardCvv.tr(),
                hint: LocaleKeys.addCardCvvHint.tr(),
                controller: _cvv,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [
                  AutofillHints.creditCardSecurityCode,
                ],
                inputFormatters: cvvFormatters,
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_number, _name, _expiry, _cvv]),
          builder: (context, _) {
            final last4 = _last4;
            return TcButton(
              label: LocaleKeys.addCardSave.tr(),
              onPressed: last4 == null
                  ? null
                  : () => Navigator.of(context).pop(last4),
            );
          },
        ),
        TcButton(
          label: LocaleKeys.addCardCancel.tr(),
          variant: TcButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
