import '../../subscription/views_model/subscription_plan.dart';

final class CheckoutState {
  const CheckoutState({
    required this.plan,
    required this.period,
    required this.priceEgp,
    required this.renewalDate,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final int priceEgp;

  /// When the plan renews if it is bought now.
  final DateTime renewalDate;
}
