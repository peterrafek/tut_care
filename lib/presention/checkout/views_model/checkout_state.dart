import '../../subscription/views_model/subscription_plan.dart';

/// The two ways to pay for a plan. Visa renews by itself; Fawry is paid with
/// a code, so it is renewed by hand.
enum CheckoutMethod { visa, fawry }

final class CheckoutState {
  const CheckoutState({
    required this.plan,
    required this.period,
    this.method = CheckoutMethod.visa,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final CheckoutMethod method;

  /// What is charged, in EGP. Null when the plan isn't sold on [period].
  int? get price => plan.priceFor(period);

  /// Only Visa renews on its own.
  bool get autoRenews => method == CheckoutMethod.visa;

  CheckoutState withMethod(CheckoutMethod value) =>
      CheckoutState(plan: plan, period: period, method: value);
}
