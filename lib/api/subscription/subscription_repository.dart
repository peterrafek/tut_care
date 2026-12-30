import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../core/billing/billing_service.dart';
import '../../core/billing/store_products.dart';
import 'subscription_plan.dart';

/// The plans, the top-up packs and the trial, as the screens show them.
class PlanCatalogue {
  const PlanCatalogue({
    required this.plans,
    required this.topUps,
    required this.trialDays,
    this.pricesFromStore = false,
  });

  final List<SubscriptionPlan> plans;
  final List<TopUpPack> topUps;
  final int trialDays;

  /// True when the prices came from the store (a release build).
  final bool pricesFromStore;

  SubscriptionPlan plan(PlanId id) => plans.firstWhere((p) => p.id == id);
}

/// The one place the screens get plans, prices and top-ups from.
///
/// - Debug builds and tests: the brief's numbers (`SubscriptionCatalogue`).
/// - Release builds: the store's prices only. A plan without a store price is
///   "not available", so nothing can be bought, or unlocked, from local data.
///
/// Limits are enforced by the backend; the app only displays them. Unlocking
/// a plan is never done here: it needs the backend to verify the purchase.
@lazySingleton
class SubscriptionRepository {
  SubscriptionRepository(this._billing, {@visibleForTesting bool? useLocal})
      : _useLocal = useLocal ?? !kReleaseMode;

  final BillingService _billing;
  final bool _useLocal;

  static const PlanCatalogue _local = PlanCatalogue(
    plans: SubscriptionCatalogue.plans,
    topUps: SubscriptionCatalogue.topUps,
    trialDays: SubscriptionCatalogue.trialDays,
  );

  /// What can be shown before the store answers: the local numbers in debug,
  /// no prices at all in release.
  PlanCatalogue get initial => _useLocal ? _local : _withoutPrices;

  static final PlanCatalogue _withoutPrices = PlanCatalogue(
    plans: [
      for (final plan in SubscriptionCatalogue.plans)
        plan.isFree ? plan : plan.withPrices(const {}),
    ],
    topUps: SubscriptionCatalogue.topUps,
    trialDays: SubscriptionCatalogue.trialDays,
  );

  /// Loads the catalogue. In release the prices are the store's; if the store
  /// can't be reached the plans come back without prices.
  Future<PlanCatalogue> load() async {
    if (_useLocal) return _local;
    try {
      final ids = StoreProducts.allIds;
      final prices = await _billing.loadPrices(ids);
      int? egp(String? productId) {
        final price = prices[productId];
        if (price == null || price.currencyCode != 'EGP') return null;
        return price.amount.round();
      }

      return PlanCatalogue(
        plans: [
          for (final plan in SubscriptionCatalogue.plans)
            if (plan.isFree)
              plan
            else
              plan.withPrices({
                for (final period in BillingPeriod.values)
                  // ignore: use_null_aware_elements
                  if (egp(StoreProducts.subscriptions[(plan.id, period)])
                      case final amount?)
                    period: amount,
              }),
        ],
        topUps: [
          for (final pack in SubscriptionCatalogue.topUps)
            if (egp(StoreProducts.topUps[pack.id]) case final amount?)
              pack.withPrice(amount),
        ],
        trialDays: SubscriptionCatalogue.trialDays,
        pricesFromStore: true,
      );
    } on BillingUnavailable {
      return _withoutPrices;
    }
  }

  /// The plan the signed-in user is on. The backend will say; until it has
  /// the endpoint everyone is on Free.
  PlanId get currentPlan => PlanId.free;

  /// When a subscription bought at [from] renews: one period later. A month
  /// or a year later can land past the end of a shorter month ("31 Jan" + 1
  /// month), so it stops at that month's last day.
  static DateTime renewalDate(BillingPeriod period, DateTime from) =>
      switch (period) {
        BillingPeriod.weekly => DateTime(from.year, from.month, from.day + 7),
        BillingPeriod.monthly => _addMonths(from, 1),
        BillingPeriod.yearly => _addMonths(from, 12),
      };

  static DateTime _addMonths(DateTime date, int months) {
    final total = date.month - 1 + months;
    final year = date.year + total ~/ 12;
    final month = total % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
  }
}
