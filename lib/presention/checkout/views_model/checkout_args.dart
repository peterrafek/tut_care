import '../../subscription/views_model/subscription_plan.dart';

/// What the Subscription screen hands to Checkout: the plan picked and the
/// billing period that was selected when it was picked.
class CheckoutArgs {
  const CheckoutArgs({required this.plan, required this.period});

  final PlanId plan;
  final BillingPeriod period;
}
