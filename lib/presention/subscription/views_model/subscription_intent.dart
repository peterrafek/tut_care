import 'subscription_plan.dart';

sealed class SubscriptionIntent {
  const SubscriptionIntent();
}

final class SelectBillingPeriodIntent extends SubscriptionIntent {
  const SelectBillingPeriodIntent({required this.period});

  final BillingPeriod period;
}
