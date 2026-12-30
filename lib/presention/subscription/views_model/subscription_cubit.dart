import 'package:flutter_bloc/flutter_bloc.dart';

import 'subscription_intent.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit() : super(const SubscriptionState());

  void doIntent({required SubscriptionIntent intent}) {
    switch (intent) {
      case SelectBillingPeriodIntent():
        emit(SubscriptionState(period: intent.period));
    }
  }
}
