import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import 'purchase_status.dart';
import 'subscription_intent.dart';
import 'subscription_plan.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._repository)
      : super(SubscriptionState(catalogue: _repository.initial));

  final SubscriptionRepository _repository;
  StreamSubscription<PurchaseProgress>? _purchase;

  Future<void> doIntent({required SubscriptionIntent intent}) async {
    switch (intent) {
      case SelectBillingPeriodIntent():
        emit(state.copyWith(period: intent.period));
      case BuyPlanIntent():
        _buy(intent.plan);
      case LoadPricesIntent():
        emit(state.copyWith(loading: true));
        final catalogue = await _repository.load();
        if (isClosed) return;
        emit(state.copyWith(catalogue: catalogue, loading: false));
    }
  }

  void _buy(PlanId plan) {
    // One purchase at a time: a second tap while one is open does nothing.
    if (_purchase != null) return;
    // The last purchase's message goes away when a new one starts.
    emit(state.copyWith(purchase: PurchaseStatus.idle));
    _purchase = _repository.subscribe(plan, state.period).listen(
      (progress) {
        switch (progress) {
          case PurchaseConfirming():
            emit(state.copyWith(purchase: PurchaseStatus.confirming));
          case PurchaseSubscribed(:final subscription, :final restored):
            emit(
              state.copyWith(
                purchase: PurchaseStatus.subscribed,
                subscription: subscription,
                restored: restored,
              ),
            );
          case PurchaseToppedUp():
            break; // A top-up never comes from this screen.
          case PurchasePending():
            emit(state.copyWith(purchase: PurchaseStatus.pending));
          case PurchaseFailed():
            emit(state.copyWith(purchase: PurchaseStatus.failed));
          case PurchaseClosed():
            // The user closed the store's sheet: back to the plans, quietly.
            emit(state.copyWith(purchase: PurchaseStatus.idle));
        }
      },
      onDone: () => _purchase = null,
    );
  }

  @override
  Future<void> close() async {
    await _purchase?.cancel();
    return super.close();
  }
}
