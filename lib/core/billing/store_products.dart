import '../../api/subscription/subscription_plan.dart';

/// The store product behind each plan and billing period, and behind each
/// top-up pack.
///
/// The ids are created in Play Console and are not known yet, so the maps are
/// empty. A release build shows no prices (and sells nothing) until they are
/// filled in. A debug build ignores this file and uses the brief's prices.
abstract final class StoreProducts {
  /// Subscription base plans, e.g. `(PlanId.basic, BillingPeriod.monthly)`.
  static const Map<(PlanId, BillingPeriod), String> subscriptions = {};

  /// Top-up packs by `TopUpPack.id`.
  static const Map<String, String> topUps = {};

  /// The plan and period [productId] sells, or null when it isn't one of ours.
  static (PlanId, BillingPeriod)? planOf(String productId) =>
      subscriptions.entries
          .where((entry) => entry.value == productId)
          .firstOrNull
          ?.key;

  static Set<String> get allIds => {...subscriptions.values, ...topUps.values};
}
