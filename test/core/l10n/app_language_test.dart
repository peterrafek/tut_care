import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';

void main() {
  group('AppLanguage', () {
    test('lists the six languages in the Language screen order', () {
      expect(AppLanguage.values.map((l) => l.code), [
        'ar',
        'en',
        'de',
        'fr',
        'it',
        'es',
      ]);
    });

    test('only Arabic reads right to left', () {
      for (final language in AppLanguage.values) {
        expect(
          language.isRtl,
          language == AppLanguage.arabic,
          reason: '$language',
        );
      }
    });

    test('supportedLocales has one locale per language', () {
      expect(AppLanguage.supportedLocales, [
        const Locale('ar'),
        const Locale('en'),
        const Locale('de'),
        const Locale('fr'),
        const Locale('it'),
        const Locale('es'),
      ]);
    });

    test('fromLocale finds the language by its code', () {
      expect(AppLanguage.fromLocale(const Locale('de')), AppLanguage.german);
      expect(
        AppLanguage.fromLocale(const Locale('fr', 'CA')),
        AppLanguage.french,
      );
      expect(
        AppLanguage.fromLocale(const Locale('ar', 'EG')),
        AppLanguage.arabic,
      );
    });

    test('an unknown locale falls back to English', () {
      expect(AppLanguage.fromLocale(const Locale('tr')), AppLanguage.english);
      expect(AppLanguage.fallback, AppLanguage.english);
    });

    test('each language has its own name key', () {
      expect(AppLanguage.arabic.nameKey, LocaleKeys.languageArabic);
      expect(AppLanguage.english.nameKey, LocaleKeys.languageEnglish);
      expect(AppLanguage.german.nameKey, LocaleKeys.languageGerman);
      expect(AppLanguage.french.nameKey, LocaleKeys.languageFrench);
      expect(AppLanguage.italian.nameKey, LocaleKeys.languageItalian);
      expect(AppLanguage.spanish.nameKey, LocaleKeys.languageSpanish);
      expect(
        AppLanguage.values.map((l) => l.nameKey).toSet(),
        hasLength(AppLanguage.values.length),
      );
    });
  });
}
