import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/user/account_deletion.dart';
import 'package:tut_care/api/user/debug_account_deletion.dart';

void main() {
  tearDown(() => DebugAccountDeletion.simulateRelease = false);

  test('a debug build pretends that the account was deleted', () async {
    final deletion = accountDeletionForThisBuild();
    expect(deletion, isA<DebugAccountDeletion>());
    expect(await deletion.deleteAccount(), isA<Success<void>>());
  });

  group('a release build', () {
    setUp(() => DebugAccountDeletion.simulateRelease = true);

    test('can not create the pretend deletion', () {
      expect(DebugAccountDeletion.new, throwsUnsupportedError);
    });

    test('gets the one that never confirms a deletion', () async {
      final deletion = accountDeletionForThisBuild();
      expect(deletion, isA<UnavailableAccountDeletion>());
      final result = await deletion.deleteAccount();
      expect(
        (result as Failure<void>).responseException.error?.kind,
        ApiErrorKind.notConfigured,
      );
    });

    test('is wired to that choice, and nothing else makes the fake', () {
      String read(String path) => File(path).readAsStringSync();
      expect(
        read('lib/core/di/di.config.dart'),
        contains('() => _i9121.accountDeletionForThisBuild(),'),
      );
      // Constants, so that other builds don't even contain the fake.
      final fake = read('lib/api/user/debug_account_deletion.dart');
      expect(fake, contains('kDebugMode && !simulateRelease'));
      expect(fake, contains('kDebugMode && DebugAccountDeletion.isAvailable'));
      final users = [
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              file.readAsStringSync().contains('DebugAccountDeletion'))
            file.path.replaceAll(r'\', '/'),
      ];
      expect(users, ['lib/api/user/debug_account_deletion.dart']);
    });

    test('has no request that could delete an account', () {
      final users = <String>[];
      for (final file in Directory('lib/api').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final code = file.readAsStringSync();
        expect(code, isNot(contains("'/admin")), reason: file.path);
        // ApiHttp can send a DELETE, but nobody asks it to.
        if (RegExp(r'[hH]ttp\s*\.delete').hasMatch(code)) users.add(file.path);
      }
      expect(users, isEmpty);
    });
  });
}
