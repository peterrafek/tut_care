import 'package:flutter/services.dart';

/// Keeps digits only, at most [maxDigits], and puts [separator] between
/// groups: `4242424242424242` becomes `4242 4242 4242 4242`.
class _GroupedDigitsFormatter extends TextInputFormatter {
  const _GroupedDigitsFormatter({
    required this.maxDigits,
    required this.groupSize,
    required this.separator,
  });

  final int maxDigits;
  final int groupSize;
  final String separator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    // Deleting the separator deletes the digit before it.
    if (newValue.text.length < oldValue.text.length &&
        oldValue.text.startsWith(newValue.text) &&
        oldValue.text.substring(newValue.text.length) == separator &&
        digits.isNotEmpty) {
      digits = digits.substring(0, digits.length - 1);
    }
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % groupSize == 0) out.write(separator);
      out.write(digits[i]);
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Card number: 16 digits in groups of four.
const TextInputFormatter cardNumberFormatter = _GroupedDigitsFormatter(
  maxDigits: 16,
  groupSize: 4,
  separator: ' ',
);

/// Expiry: four digits shown as `MM/YY`.
const TextInputFormatter expiryFormatter = _GroupedDigitsFormatter(
  maxDigits: 4,
  groupSize: 2,
  separator: '/',
);

/// CVV: three or four digits.
final List<TextInputFormatter> cvvFormatters = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];
