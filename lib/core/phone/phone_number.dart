/// Phone numbers as the API wants them: E.164, e.g. `+201012345678`.
abstract final class PhoneNumber {
  /// Accepts Egyptian numbers written as `010…`, `10…`, `+20…`, `0020…`,
  /// with spaces, dashes, brackets and Arabic-Indic digits (٠-٩), and other
  /// countries as `+…` or `00…`. Returns null when it is not a valid number.
  static String? normalize(String input) {
    var text = _asciiDigits(input);
    // Spaces, separators and invisible direction marks.
    text = text.replaceAll(
      RegExp('[\\s\\-.()\u00A0\u200E\u200F\u202A-\u202E\u2066-\u2069]'),
      '',
    );
    if (text.isEmpty) return null;

    var international = false;
    if (text.startsWith('+')) {
      international = true;
      text = text.substring(1);
    } else if (text.startsWith('00')) {
      international = true;
      text = text.substring(2);
    }
    if (!RegExp(r'^\d+$').hasMatch(text)) return null;

    if (international) {
      if (text.startsWith('20')) {
        var national = text.substring(2);
        // "+20 010…": the trunk 0 typed after the country code.
        if (national.startsWith('0')) national = national.substring(1);
        return _egyptMobile.hasMatch(national) ? '+20$national' : null;
      }
      // Any other country: 8-15 digits, no leading 0 (E.164).
      if (text.startsWith('0') || text.length < 8 || text.length > 15) {
        return null;
      }
      return '+$text';
    }

    // Local Egyptian mobile: 01XXXXXXXXX or 1XXXXXXXXX.
    final national = text.startsWith('0') ? text.substring(1) : text;
    return _egyptMobile.hasMatch(national) ? '+20$national' : null;
  }

  /// Egyptian mobile numbers: 1 + operator digit (0, 1, 2 or 5) + 8 digits.
  static final RegExp _egyptMobile = RegExp(r'^1[0125]\d{8}$');

  /// Arabic-Indic (٠-٩) and Persian (۰-۹) digits become 0-9.
  static String _asciiDigits(String input) {
    final out = StringBuffer();
    for (final unit in input.runes) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        out.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        out.writeCharCode(0x30 + unit - 0x06F0);
      } else {
        out.writeCharCode(unit);
      }
    }
    return out.toString();
  }

  /// Same conversion for a one-time code typed or pasted with Arabic digits.
  static String digitsToAscii(String input) => _asciiDigits(input);

  /// `+201012345678` → `+20 10•• ••• 678` (for "Code sent to …").
  static String mask(String e164) {
    if (e164.startsWith('+20') && e164.length == 13) {
      return '+20 ${e164.substring(3, 5)}•• ••• ${e164.substring(10)}';
    }
    if (e164.length <= 6) return e164;
    return '${e164.substring(0, 3)}••• ${e164.substring(e164.length - 3)}';
  }
}
