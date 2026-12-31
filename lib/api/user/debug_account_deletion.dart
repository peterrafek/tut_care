import 'package:flutter/foundation.dart';

import '../client/api_result.dart';
import 'account_deletion.dart';

/// DEBUG BUILDS ONLY. Pretends that the backend deleted the account, so the
/// whole flow can be tried. It sends nothing: the real account stays.
///
/// A profile or release build can't create it, and doesn't contain it (see
/// [accountDeletionForThisBuild]).
class DebugAccountDeletion implements AccountDeletion {
  DebugAccountDeletion({this.delay = const Duration(milliseconds: 900)}) {
    if (!isAvailable) {
      throw UnsupportedError(
        'The pretend account deletion is for debug builds only.',
      );
    }
  }

  /// How long the pretend answer takes, so the loading state can be seen.
  final Duration delay;

  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  static bool get isAvailable => kDebugMode && !simulateRelease;

  @override
  Future<Result<void>> deleteAccount() async {
    await Future<void>.delayed(delay);
    return Success(null);
  }
}

/// What the app deletes accounts with. Outside debug it is always the one that
/// fails, until the endpoint exists. [kDebugMode] is a constant, so the fake is
/// left out of every other build.
AccountDeletion accountDeletionForThisBuild() =>
    kDebugMode && DebugAccountDeletion.isAvailable
        ? DebugAccountDeletion()
        : const UnavailableAccountDeletion();
