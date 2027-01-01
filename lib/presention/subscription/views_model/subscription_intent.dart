import 'subscription_plan.dart';

sealed class SubscriptionIntent {
  const SubscriptionIntent();
}

final class SelectBillingPeriodIntent extends SubscriptionIntent {
  const SelectBillingPeriodIntent({required this.period});

  final BillingPeriod period;
}

/// The user picked a paid plan: open Google Play's sheet for it, on the period
/// that is selected, and follow the purchase.
final class BuyPlanIntent extends SubscriptionIntent {
  const BuyPlanIntent({required this.plan});

  final PlanId plan;
}

/// Asks the store for the prices again (after they couldn't be loaded).
final class LoadPricesIntent extends SubscriptionIntent {
  const LoadPricesIntent();
}
