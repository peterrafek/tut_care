import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/version/app_version.dart';

void main() {
  group('compare numerically', () {
    test('1.10.0 is newer than 1.9.0', () {
      expect(
        AppVersion.isBelowMinimum(current: '1.9.0', minimum: '1.10.0'),
        isTrue,
      );
      expect(
        AppVersion.isBelowMinimum(current: '1.10.0', minimum: '1.9.0'),
        isFalse,
      );
    });

    test('equal is not below; a missing part counts as 0', () {
      expect(
          AppVersion.isBelowMinimum(current: '1.2.0', minimum: '1.2'), false);
      expect(AppVersion.isBelowMinimum(current: '1.2', minimum: '1.2.1'), true);
      expect(AppVersion.isBelowMinimum(current: '2.0.0', minimum: '1.99.99'),
          false);
    });

    test('build number and pre-release tags are ignored, a leading v too', () {
      expect(AppVersion.tryParse('1.2.3+45').toString(), '1.2.3');
      expect(AppVersion.tryParse('v1.2.3-beta.1').toString(), '1.2.3');
      expect(AppVersion.isBelowMinimum(current: '1.0.0+9', minimum: '1.0.1'),
          true);
    });
  });

  group('never blocks when a version is missing or unreadable', () {
    for (final bad in [null, '', 'abc', '1.x.0', '..', '1..2', '-1.0']) {
      test('minimum "$bad"', () {
        expect(
            AppVersion.isBelowMinimum(current: '1.0.0', minimum: bad), false);
      });
      test('current "$bad"', () {
        expect(
            AppVersion.isBelowMinimum(current: bad, minimum: '9.0.0'), false);
      });
    }
  });
}
