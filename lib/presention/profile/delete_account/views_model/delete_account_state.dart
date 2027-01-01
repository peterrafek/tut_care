import 'package:equatable/equatable.dart';

import '../../../../api/client/api_error.dart';

enum DeletionStatus {
  /// Nothing was sent, or it failed: the account is as it was.
  notDeleted,

  /// Waiting for the backend.
  deleting,

  /// Confirmed by the backend, and this phone is cleaned up.
  deleted,
}

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    required this.showSubscription,
    this.understood = false,
    this.status = DeletionStatus.notDeleted,
    this.error,
  });

  /// The user has a subscription, or it can't be checked.
  final bool showSubscription;

  /// The checkbox. It always starts unchecked.
  final bool understood;
  final DeletionStatus status;

  /// Why the last try failed; null once another one starts.
  final ApiError? error;

  bool get deleting => status == DeletionStatus.deleting;
  bool get canDelete => understood && status == DeletionStatus.notDeleted;

  @override
  List<Object?> get props => [showSubscription, understood, status, error];
}
