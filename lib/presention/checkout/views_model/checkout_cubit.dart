import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../subscription/views_model/subscription_plan.dart';
import 'checkout_args.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(CheckoutArgs args, {DateTime Function()? now})
      : super(
          CheckoutState(
            plan: SubscriptionCatalogue.plans
                .firstWhere((plan) => plan.id == args.plan),
            period: args.period,
            priceEgp: args.priceEgp,
            renewalDate: SubscriptionRepository.renewalDate(
              args.period,
              (now ?? DateTime.now)(),
            ),
          ),
        );
}
