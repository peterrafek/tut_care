import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../api/client/api_error.dart';
import '../../../../api/client/api_result.dart';
import '../../../../api/subscription/subscription_repository.dart';
import '../../../../api/user/account_repository.dart';
import 'delete_account_intent.dart';
import 'delete_account_state.dart';

/// Profile → Privacy & permissions → Delete account.
@injectable
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._account, SubscriptionRepository subscriptions)
      : storeProduct = subscriptions.activeStoreProduct,
        super(
          DeleteAccountState(
            showSubscription: subscriptions.hasSubscription ?? true,
          ),
        );

  final AccountRepository _account;

  /// The store's product for the user's subscription, when it is known.
  final String? storeProduct;

  Future<void> doIntent({required DeleteAccountIntent intent}) async {
    switch (intent) {
      case ToggleUnderstoodIntent():
        if (state.status != DeletionStatus.notDeleted) return;
        _emit(understood: !state.understood, error: state.error);
      case ConfirmDeletionIntent():
        if (!state.canDelete) return;
        _emit(status: DeletionStatus.deleting);
        final result = await _account.deleteAccount();
        if (isClosed) return;
        switch (result) {
          case Success():
            _emit(status: DeletionStatus.deleted);
          case Failure(:final responseException):
            _emit(
              error: responseException.error ??
                  const ApiError(kind: ApiErrorKind.unknown),
            );
        }
    }
  }

  void _emit({
    bool? understood,
    DeletionStatus status = DeletionStatus.notDeleted,
    ApiError? error,
  }) =>
      emit(
        DeleteAccountState(
          showSubscription: state.showSubscription,
          understood: understood ?? state.understood,
          status: status,
          error: error,
        ),
      );
}
