import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_backend.dart';
import '../../../api/subscription/subscription_repository.dart';
import '../../../core/billing/billing_service.dart' show BillingUnavailable;
import 'subscribed_intent.dart';

/// The subscription the screen shows.
class SubscribedCubit extends Cubit<ActiveSubscription> {
  SubscribedCubit(this._repository, super.subscription);

  final SubscriptionRepository _repository;

  Future<void> doIntent({required SubscribedIntent intent}) async {
    switch (intent) {
      case RefreshSubscriptionIntent():
        await _refresh();
      case CancelSubscriptionIntent():
        try {
          await _repository.openSubscriptionPage();
        } on BillingUnavailable {
          // Google Play didn't open: nothing was cancelled.
          return;
        }
        await _refresh();
    }
  }

  Future<void> _refresh() async {
    final subscription = await _repository.refresh();
    if (subscription != null && !isClosed) emit(subscription);
  }
}
