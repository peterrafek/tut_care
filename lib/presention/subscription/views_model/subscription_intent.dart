import 'subscription_plan.dart';

sealed class SubscriptionIntent {
  const SubscriptionIntent();
}

final class SelectBillingPeriodIntent extends SubscriptionIntent {
  const SelectBillingPeriodIntent({required this.period});

  final BillingPeriod period;
}

/// Asks the store for the prices again (after they couldn't be loaded).
final class LoadPricesIntent extends SubscriptionIntent {
  const LoadPricesIntent();
}
