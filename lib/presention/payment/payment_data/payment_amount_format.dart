import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import 'payment_models.dart';

extension PaymentAmountFormat on PaymentAmount {
  /// The number in the language's digits: "80" or "٨٠".
  String digits(BuildContext context) => context.localDigits('$amount');

  /// "80 EGP" or "٨٠ ج.م".
  String text(BuildContext context) =>
      '${digits(context)} ${LocaleKeys.paymentCurrency.tr()}';
}
