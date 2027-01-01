import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/phone/phone_number.dart';

void main() {
  group('Egyptian numbers become +20…', () {
    const expected = '+201012345678';
    final inputs = <String, String>{
      '01012345678': 'local with 0',
      '1012345678': 'local without 0',
      '+201012345678': 'international',
      '00201012345678': '0020 prefix',
      '+20 10 1234 5678': 'spaces',
      '010-1234-5678': 'dashes',
      '(010) 1234 5678': 'brackets',
      '  010 1234 5678  ': 'outer spaces',
      '٠١٠١٢٣٤٥٦٧٨': 'Arabic-Indic digits',
      '+٢٠ ١٠ ١٢٣٤ ٥٦٧٨': 'Arabic digits with +20',
      '۰۱۰۱۲۳۴۵۶۷۸': 'Persian digits',
      '+20 010 1234 5678': 'trunk 0 after +20',
      '\u200E+20 10 1234 5678': 'invisible direction mark',
    };
    inputs.forEach((input, why) {
      test(why, () => expect(PhoneNumber.normalize(input), expected));
    });

    test('every Egyptian operator prefix', () {
      for (final p in ['010', '011', '012', '015']) {
        expect(PhoneNumber.normalize('${p}12345678'),
            '+20${p.substring(1)}12345678');
      }
    });
  });

  group('other countries are accepted as E.164', () {
    test('+ and 00', () {
      expect(PhoneNumber.normalize('+971 50 123 4567'), '+971501234567');
      expect(PhoneNumber.normalize('00971501234567'), '+971501234567');
    });
  });

  group('invalid numbers are refused before anything is sent', () {
    for (final bad in [
      '',
      '   ',
      'abc',
      '0101234567', // one digit short
      '010123456789', // one too many
      '01312345678', // not a mobile operator
      '02212345678', // landline
      '+20 10 1234', // too short
      '+0 123456789', // E.164 never starts with 0
      '+1234', // too short for E.164
      '+1234567890123456', // too long
      '010 1234 56a8',
      '++201012345678',
    ]) {
      test('"$bad"', () => expect(PhoneNumber.normalize(bad), isNull));
    }
  });

  test('digits in a code become ASCII', () {
    expect(PhoneNumber.digitsToAscii('١٢٣٤٥٦'), '123456');
    expect(PhoneNumber.digitsToAscii('12٣456'), '123456');
  });

  test('mask hides the middle of the number', () {
    expect(PhoneNumber.mask('+201012345678'), '+20 10•• ••• 678');
    expect(PhoneNumber.mask('+971501234567'), '+97••• 567');
  });
}
