import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Digit localisation for Arabic screens.
///
/// The Arabic Figma frames use Eastern Arabic digits for times and dates
/// (e.g. "٤:٠٠ م"). Pass any display string through [localize] where the
/// design shows Arabic digits; English is returned unchanged.
abstract final class TcDigits {
  static const List<String> _eastern = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', //
  ];

  static final RegExp _western = RegExp('[0-9]');

  static String localize(String input, {required bool isArabic}) {
    if (!isArabic) return input;
    return input.replaceAllMapped(
      _western,
      (match) => _eastern[int.parse(match.group(0)!)],
    );
  }
}

extension TcLocaleContext on BuildContext {
  bool get isArabic => locale.languageCode == 'ar';

  /// Shortcut for [TcDigits.localize] with the current locale.
  String localDigits(String input) =>
      TcDigits.localize(input, isArabic: isArabic);
}
