import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/plural.dart';

void main() {
  group('Arabic plural forms', () {
    test('1 is singular, 2 is dual', () {
      expect(TcPlural.arabic(1), PluralForm.one);
      expect(TcPlural.arabic(2), PluralForm.two);
    });

    test('3 to 10 take the plural (٣ صور)', () {
      for (var n = 3; n <= 10; n++) {
        expect(TcPlural.arabic(n), PluralForm.few, reason: '$n');
      }
    });

    test('11 and more take the singular noun (١١ صورة)', () {
      for (final n in [11, 12, 20, 100, 360]) {
        expect(TcPlural.arabic(n), PluralForm.many, reason: '$n');
      }
    });

    test('0 takes the "many" form', () {
      expect(TcPlural.arabic(0), PluralForm.many);
    });
  });

  group('English plural forms', () {
    test('only 1 is singular', () {
      expect(TcPlural.english(1), PluralForm.one);
      expect(TcPlural.english(0), PluralForm.many);
      expect(TcPlural.english(2), PluralForm.many);
    });
  });

  test('of() picks by language', () {
    expect(TcPlural.of(2, isArabic: true), PluralForm.two);
    expect(TcPlural.of(2, isArabic: false), PluralForm.many);
  });
}
