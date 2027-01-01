import 'package:flutter/widgets.dart';

import 'locale_keys.dart';

/// The languages the app is translated into, in the order the Language
/// screen lists them. Each name is shown in its own language ("Deutsch",
/// "العربية"), whatever the app language is.
enum AppLanguage {
  arabic('ar', LocaleKeys.languageArabic),
  english('en', LocaleKeys.languageEnglish),
  german('de', LocaleKeys.languageGerman),
  french('fr', LocaleKeys.languageFrench),
  italian('it', LocaleKeys.languageItalian),
  spanish('es', LocaleKeys.languageSpanish);

  const AppLanguage(this.code, this.nameKey);

  /// ISO 639-1 code, also the name of the translation file.
  final String code;

  /// Translation key of the language's own name.
  final String nameKey;

  Locale get locale => Locale(code);

  /// Arabic reads right to left; the others left to right.
  bool get isRtl => this == AppLanguage.arabic;

  /// The app's fallback language.
  static const AppLanguage fallback = AppLanguage.english;

  /// Every locale the app supports (for EasyLocalization / MaterialApp).
  static List<Locale> get supportedLocales =>
      [for (final language in values) language.locale];

  /// Languages whose copy is complete in the app. The server may list more
  /// (it returns six); only these are offered until the others are
  /// translated.
  static const List<AppLanguage> shipped = [arabic, english];

  /// The languages to offer: those in [serverCodes] (the server's
  /// `supportedLanguages`) that are also [shipped]. When the server list is
  /// unknown or empty, the shipped ones are offered, never fewer than that.
  static List<AppLanguage> offered(Iterable<String>? serverCodes) {
    final codes = serverCodes?.toSet();
    if (codes == null || codes.isEmpty) return shipped;
    final result = [
      for (final language in shipped)
        if (codes.contains(language.code)) language,
    ];
    return result.isEmpty ? [fallback] : result;
  }

  /// The language for [locale]; English when it isn't one of ours.
  static AppLanguage fromLocale(Locale locale) => values.firstWhere(
        (language) => language.code == locale.languageCode,
        orElse: () => fallback,
      );
}
