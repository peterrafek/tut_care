import '../../../core/billing/billing_service.dart' show SubscriptionChange;
import '../../subscription/views_model/subscription_plan.dart';

/// What the Plans screen hands to the upgrade / downgrade screen: the plan
/// picked, the billing period selected when it was picked, the price the user
/// was shown (debug: the brief's; release: the store's), and whether it is a
/// higher or a lower plan than the current one.
class CheckoutArgs {
  const CheckoutArgs({
    required this.plan,
    required this.period,
    required this.priceEgp,
    required this.change,
  });

  final PlanId plan;
  final BillingPeriod period;
  final int priceEgp;
  final SubscriptionChange change;
}
