import 'subscription_plan.dart';

final class SubscriptionState {
  const SubscriptionState({this.period = SubscriptionCatalogue.defaultPeriod});

  /// The billing period picked with the toggle.
  final BillingPeriod period;
}
