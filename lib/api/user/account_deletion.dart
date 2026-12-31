import '../../core/exceptions/response_exceptions.dart';
import '../client/api_error.dart';
import '../client/api_result.dart';

/// Asks the backend to delete the signed-in user's account.
///
/// The API has no endpoint for this yet: only an admin can delete a user. The
/// request is in `docs/backend-requests.md`. If it needs a code first, that
/// step belongs here too.
abstract interface class AccountDeletion {
  /// [Success] only when the server confirmed that the account is deleted.
  /// No answer, or one that can't be read, is a [Failure].
  Future<Result<void>> deleteAccount();
}

/// Used in every build but debug until the endpoint exists: it sends nothing
/// and always fails, so nobody is told that an account is deleted when it
/// isn't.
class UnavailableAccountDeletion implements AccountDeletion {
  const UnavailableAccountDeletion();

  @override
  Future<Result<void>> deleteAccount() async => Failure(
        responseException: ResponseException.fromApiError(
          const ApiError(
            kind: ApiErrorKind.notConfigured,
            message: 'no account deletion endpoint yet',
          ),
        ),
      );
}
