import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../core/cache/cached_files.dart';
import '../../core/cache/local_user_data.dart';
import '../../core/exceptions/response_exceptions.dart';
import '../client/api_error.dart';
import '../client/api_result.dart';
import '../client/session_store.dart';
import '../subscription/subscription_repository.dart';
import 'account_deletion.dart';

/// Deletes the account and, once the backend confirmed it, everything this
/// phone keeps about its owner.
@lazySingleton
class AccountRepository {
  AccountRepository(
    this._deletion,
    this._session,
    this._userData,
    this._subscriptions,
    this._files,
  );

  final AccountDeletion _deletion;
  final SessionStore _session;
  final LocalUserData _userData;
  final SubscriptionRepository _subscriptions;
  final CachedFiles _files;

  /// On a [Failure] nothing on the phone changes: the user is still signed in.
  Future<Result<void>> deleteAccount() async {
    Result<void> result;
    try {
      result = await _deletion.deleteAccount();
    } on Object {
      result = Failure(
        responseException: ResponseException.fromApiError(
          const ApiError(kind: ApiErrorKind.unknown),
        ),
      );
    }
    if (result is Success<void>) await _forgetUser();
    return result;
  }

  /// The account is gone, so a step that fails must not stop the others or
  /// look like a failed deletion. The tokens go first: if the app is closed
  /// half way, it opens signed out.
  ///
  /// The session is cleared, not ended: ending it opens Welcome, and the user
  /// first sees that the account is deleted.
  Future<void> _forgetUser() async {
    for (final step in [_session.clear, _userData.clear, _files.clear]) {
      try {
        await step();
      } on Object catch (e) {
        debugPrint('Clean-up after account deletion failed: ${e.runtimeType}');
      }
    }
    _subscriptions.forgetUser();
  }
}
