import '../../core/billing/billing_service.dart' show SubscriptionChange;
import 'subscription_plan.dart';

/// How choosing [to] replaces a subscription on [from]. Null when they are the
/// same: there is nothing to replace.
///
/// The plan decides first. On the same plan, a longer billing period starts
/// now and a shorter one waits for the renewal, as a lower plan does.
SubscriptionChange? changeBetween(
  (PlanId, BillingPeriod) from,
  (PlanId, BillingPeriod) to,
) {
  final (oldPlan, oldPeriod) = from;
  final (newPlan, newPeriod) = to;
  if (newPlan != oldPlan) {
    return newPlan.index > oldPlan.index
        ? SubscriptionChange.upgrade
        : SubscriptionChange.downgrade;
  }
  if (newPeriod == oldPeriod) return null;
  return newPeriod.index > oldPeriod.index
      ? SubscriptionChange.longerPeriod
      : SubscriptionChange.downgrade;
}
