import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../subscription/views_model/subscription_plan.dart';
import 'checkout_args.dart';
import 'checkout_intent.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(
    CheckoutArgs args, {
    required SubscriptionRepository repository,
    DateTime Function()? now,
  })  : _repository = repository,
        super(
          CheckoutState(
            plan: SubscriptionCatalogue.plans
                .firstWhere((plan) => plan.id == args.plan),
            period: args.period,
            priceEgp: args.priceEgp,
            renewalDate: SubscriptionRepository.renewalDate(
              args.period,
              (now ?? DateTime.now)(),
            ),
            change: repository.changeFor(args.plan),
            currentRenewsOn: repository.activeSubscription?.renewsOn,
          ),
        );

  final SubscriptionRepository _repository;
  StreamSubscription<PurchaseProgress>? _purchase;

  void doIntent({required CheckoutIntent intent}) {
    switch (intent) {
      case SubscribeIntent():
        _subscribe();
    }
  }

  void _subscribe() {
    // One purchase at a time: a second tap while confirming does nothing.
    if (state.busy || _purchase != null) return;
    _purchase = _repository
        .subscribe(state.plan.id, state.period, change: state.change)
        .listen(
      (progress) {
        switch (progress) {
          case PurchaseConfirming():
            emit(state.copyWith(status: PurchaseStatus.confirming));
          case PurchaseSubscribed(:final subscription, :final restored):
            emit(
              state.copyWith(
                status: PurchaseStatus.subscribed,
                subscription: subscription,
                restored: restored,
              ),
            );
          case PurchaseToppedUp():
            break; // A top-up never comes from this screen.
          case PurchasePending():
            emit(state.copyWith(status: PurchaseStatus.pending));
          case PurchaseFailed():
            emit(state.copyWith(status: PurchaseStatus.failed));
          case PurchaseClosed():
            // The user closed Google Play's sheet: back to the summary, quietly.
            emit(state.copyWith(status: PurchaseStatus.idle));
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
