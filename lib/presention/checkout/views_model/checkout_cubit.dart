import 'package:flutter_bloc/flutter_bloc.dart';

import '../../subscription/views_model/subscription_plan.dart';
import 'checkout_args.dart';
import 'checkout_intent.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(CheckoutArgs args)
      : super(
          CheckoutState(
            plan: SubscriptionCatalogue.plans
                .firstWhere((plan) => plan.id == args.plan),
            period: args.period,
          ),
        );

  void doIntent({required CheckoutIntent intent}) {
    switch (intent) {
      case SelectCheckoutMethodIntent():
        if (intent.method != state.method) {
          emit(state.withMethod(intent.method));
        }
    }
  }
}
