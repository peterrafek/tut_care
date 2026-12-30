import '../../subscription/views_model/subscription_plan.dart';

/// What the Plans screen hands to the summary: the plan picked, the billing
/// period selected when it was picked, and the price the user was shown
/// (debug: the brief's; release: the store's).
class CheckoutArgs {
  const CheckoutArgs({
    required this.plan,
    required this.period,
    required this.priceEgp,
  });

  final PlanId plan;
  final BillingPeriod period;
  final int priceEgp;
}
