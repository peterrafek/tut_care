import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import 'subscription_intent.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._repository)
      : super(SubscriptionState(catalogue: _repository.initial));

  final SubscriptionRepository _repository;

  Future<void> doIntent({required SubscriptionIntent intent}) async {
    switch (intent) {
      case SelectBillingPeriodIntent():
        emit(state.copyWith(period: intent.period));
      case LoadPricesIntent():
        emit(state.copyWith(loading: true));
        final catalogue = await _repository.load();
        if (isClosed) return;
        emit(state.copyWith(catalogue: catalogue, loading: false));
    }
  }
}
