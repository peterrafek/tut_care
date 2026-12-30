import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_plan.dart';
import '../../../api/subscription/subscription_repository.dart';
import '../../checkout/views_model/checkout_state.dart';
import 'top_up_intent.dart';
import 'top_up_state.dart';

class TopUpCubit extends Cubit<TopUpState> {
  TopUpCubit(this._repository)
      : super(
          TopUpState(
            canTopUp: SubscriptionCatalogue.plans
                .firstWhere((p) => p.id == _repository.currentPlan)
                .canTopUp,
            packs: _repository.initial.topUps,
          ),
        );

  final SubscriptionRepository _repository;
  StreamSubscription<PurchaseProgress>? _purchase;

  void doIntent({required TopUpIntent intent}) {
    switch (intent) {
      case BuyTopUpIntent(:final pack):
        _buy(pack);
    }
  }

  void _buy(TopUpPack pack) {
    if (!state.canTopUp || state.busy || _purchase != null) return;
    _purchase = _repository.topUp(pack).listen(
      (progress) {
        switch (progress) {
          case PurchaseConfirming():
            emit(state.copyWith(status: PurchaseStatus.confirming));
          case PurchaseToppedUp(:final balance):
            emit(
              state.copyWith(
                status: PurchaseStatus.subscribed,
                balance: balance,
              ),
            );
          case PurchasePending():
            emit(state.copyWith(status: PurchaseStatus.pending));
          case PurchaseFailed():
            emit(state.copyWith(status: PurchaseStatus.failed));
          case PurchaseClosed():
            emit(state.copyWith(status: PurchaseStatus.idle));
          case PurchaseSubscribed():
            break; // Never from a top-up.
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
