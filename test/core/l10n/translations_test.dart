import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/app_language.dart';

/// Every translation file, flattened to `group.key: text`.
Map<String, Map<String, String>> _load() => {
      for (final language in AppLanguage.values)
        language.code: _flatten(
          jsonDecode(
            File(
              'assets/translations/${language.code}.json',
            ).readAsStringSync(),
          ) as Map<String, dynamic>,
        ),
    };

Map<String, String> _flatten(Map<String, dynamic> json, [String prefix = '']) {
  final out = <String, String>{};
  json.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is Map<String, dynamic>) {
      out.addAll(_flatten(value, path));
    } else {
      out[path] = value as String;
    }
  });
  return out;
}

/// The keys the code uses (LocaleKeys constants).
Set<String> _codeKeys() {
  final source = File('lib/core/l10n/locale_keys.dart').readAsStringSync();
  return RegExp(
    r"=\s*'([^']+)';",
  ).allMatches(source).map((m) => m.group(1)!).toSet();
}

int _count(String text, String part) => part.allMatches(text).length;

/// Screens whose copy exists only in English and Arabic so far. German,
/// French, Italian and Spanish show the English text (easy_localization's
/// fallback) until translations are supplied.
const _englishArabicOnly = [
  'accountUnavailable.',
  'checkout.',
  'subscribed.',
  'units.',
  'cancelSubscription.',
  'demoStore.',
  'limit.',
  'liveAssist.',
  'camera.',
  'cameraAccess.',
  'deleteAccount.',
  'trial.',
  'helpSupport.',
  'logOut.',
  'servicesCard.',
  'aiSettings.',
  'bookings.',
  'tripMap.',
  'subscription.',
  'toPickup.',
  'inTrip.',
  'endTrip.',
  'terms.',
];

bool _untranslated(String code, String key) =>
    code != 'en' &&
    code != 'ar' &&
    _englishArabicOnly.any((group) => key.startsWith(group));

void main() {
  final files = _load();
  final english = files['en']!;

  test('there is a file for every app language', () {
    expect(files.keys.toSet(), AppLanguage.values.map((l) => l.code).toSet());
  });

  for (final MapEntry(key: code, value: texts) in files.entries) {
    group('$code.json', () {
      test('has exactly the English keys', () {
        expect(
          texts.keys.toSet().difference(english.keys.toSet()),
          isEmpty,
          reason: 'keys only in $code',
        );
        expect(
          english.keys
              .toSet()
              .difference(texts.keys.toSet())
              .where((key) => !_untranslated(code, key)),
          isEmpty,
          reason: 'keys missing from $code',
        );
      });

      test('has every key the code uses', () {
        expect(
          _codeKeys()
              .difference(texts.keys.toSet())
              .where((key) => !_untranslated(code, key)),
          isEmpty,
        );
      });

      test('keeps the {} placeholders and line breaks', () {
        for (final MapEntry(:key, :value) in english.entries) {
          if (!texts.containsKey(key)) continue;
          expect(_count(texts[key]!, '{}'), _count(value, '{}'), reason: key);
          expect(_count(texts[key]!, '\n'), _count(value, '\n'), reason: key);
        }
      });

      test('has no empty texts (except the map time suffix)', () {
        for (final MapEntry(:key, :value) in texts.entries) {
          if (key == 'requestPerson.mapTimeSuffix') continue;
          expect(value.trim(), isNotEmpty, reason: key);
        }
      });

      test('names every language in its own language', () {
        for (final language in AppLanguage.values) {
          expect(
            texts[language.nameKey],
            english[language.nameKey],
            reason: language.nameKey,
          );
        }
      });
    });
  }

  test('language names are their own (endonyms)', () {
    expect(
      [for (final l in AppLanguage.values) english[l.nameKey]],
      ['العربية', 'English', 'Deutsch', 'Français', 'Italiano', 'Español'],
    );
  });

  test('only the Arabic file uses Arabic-Indic digits', () {
    final arabicDigits = RegExp('[٠-٩]');
    for (final MapEntry(key: code, value: texts) in files.entries) {
      if (code == 'ar') continue;
      for (final MapEntry(:key, :value) in texts.entries) {
        expect(arabicDigits.hasMatch(value), isFalse, reason: '$code $key');
      }
    }
  });
}
