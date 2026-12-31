import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../core/billing/billing_service.dart';
import '../../core/billing/store_products.dart';
import '../../core/cache/local_user_data.dart';
import 'local_subscription_backend.dart';
import 'subscription_backend.dart';
import 'subscription_change.dart';
import 'subscription_plan.dart';
import 'usage.dart';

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

/// How a purchase is going, as the summary screen needs to tell the user.
sealed class PurchaseProgress {
  const PurchaseProgress();
}

/// The store took the payment; the backend is checking it.
final class PurchaseConfirming extends PurchaseProgress {
  const PurchaseConfirming();
}

/// Verified by the backend: the plan is active.
final class PurchaseSubscribed extends PurchaseProgress {
  const PurchaseSubscribed(this.subscription, {this.restored = false});

  final ActiveSubscription subscription;
  final bool restored;
}

/// The payment isn't final yet; the plan is not active.
final class PurchasePending extends PurchaseProgress {
  const PurchasePending();
}

/// A top-up was credited: the extra balance now.
final class PurchaseToppedUp extends PurchaseProgress {
  const PurchaseToppedUp(this.balance);

  final ExtraBalance balance;
}

final class PurchaseFailed extends PurchaseProgress {
  const PurchaseFailed();
}

/// The user closed the store's sheet. Not an error: no message.
final class PurchaseClosed extends PurchaseProgress {
  const PurchaseClosed();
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
  SubscriptionRepository(
    this._billing,
    this._backend, {
    LocalUserData? userData,
    @visibleForTesting bool? useLocal,
  }) : _useLocal = useLocal ?? !kReleaseMode {
    userData?.onClear(_forgetUser);
  }

  final BillingService _billing;
  final SubscriptionBackend _backend;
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

  /// When the free trial ends, while it runs. The trial is a backend trial
  /// (not a Google Play offer); the backend will say it, and until it has the
  /// endpoint there is none.
  DateTime? trialEndsOn;

  ActiveSubscription? _active;

  /// The subscription the backend verified, if any.
  ActiveSubscription? get activeSubscription => _active;

  /// Whether the user has a subscription. Null when it can't be checked: a
  /// release build only knows of one bought since the app was opened, until
  /// the backend has an endpoint for it.
  bool? get hasSubscription =>
      _active != null ? true : (_useLocal ? false : null);

  /// The store's product for the current subscription. Null without one, or
  /// while the product isn't defined in [StoreProducts].
  String? get activeStoreProduct => switch (_active) {
        final current? =>
          StoreProducts.subscriptions[(current.plan, current.period)],
        null => null,
      };

  /// Changes when the user does. A purchase that is still being checked then
  /// must not give its plan to the next person.
  Object _user = Object();

  /// Forgets the user's plan, balance and trial. The subscription in the store
  /// is not touched.
  void _forgetUser() {
    _user = Object();
    _active = null;
    _extra = null;
    trialEndsOn = null;
  }

  /// The plan the signed-in user is on: the verified subscription's, else
  /// Free. (The backend will also say it at sign-in once it has the endpoint.)
  PlanId get currentPlan => _active?.plan ?? PlanId.free;

  /// What the user has left. Debug builds and tests show made-up numbers for
  /// the current plan; a release build has nothing to show until the backend
  /// has a usage endpoint (the API file has none), so it returns null.
  Future<UsageSnapshot?> loadUsage() async {
    if (!_useLocal) return null;
    final subscription = _active;
    if (subscription == null) return null;
    final plan = SubscriptionCatalogue.plans
        .firstWhere((p) => p.id == subscription.plan);
    return UsageSnapshot(
      plan: plan.id,
      renewsOn: subscription.renewsOn,
      imagesLeftToday: plan.imagesPerDay - 1,
      imagesLeftMonth: plan.imagesPerMonth - 5,
      speechMinutesLeft:
          plan.speechMinutes == null ? null : plan.speechMinutes! - 3,
      voiceCommandsLeftToday: plan.voiceCommandsPerDay - 2,
      extra: _extra,
    );
  }

  ExtraBalance? _extra;

  /// How buying [plan] for [period] replaces the current subscription. Null
  /// for a first subscription, and for the one the user already has.
  SubscriptionChange? changeFor(PlanId plan, BillingPeriod period) {
    final current = _active;
    return current == null
        ? null
        : changeBetween((current.plan, current.period), (plan, period));
  }

  /// Whether the user already has [plan] for [period], or it takes over at the
  /// renewal: there is nothing to buy. A cancelled one can be bought again.
  bool alreadyHas(PlanId plan, BillingPeriod period) {
    final current = _active;
    if (current == null || !current.willRenew) return false;
    return (current.next ?? (current.plan, current.period)) == (plan, period);
  }

  /// Opens the store's page for the current subscription, where the user
  /// cancels it. Call [refresh] when they come back.
  Future<void> openSubscriptionPage() async {
    final productId = _activeProduct;
    if (productId != null) await _billing.openSubscriptionPage(productId);
  }

  /// Asks the store whether the subscription still renews, and returns it. If
  /// the store can't say, nothing changes. This never makes a plan active:
  /// only a verified purchase does.
  Future<ActiveSubscription?> refresh() async {
    final current = _active;
    final productId = _activeProduct;
    if (current == null || productId == null) return current;
    final willRenew = await _billing.willRenew(productId);
    if (willRenew != null && identical(_active, current)) {
      _active = current.withRenewal(willRenew: willRenew);
    }
    return _active;
  }

  String? get _activeProduct => switch (_active) {
        final current? => productFor(current.plan, current.period),
        null => null,
      };

  /// The store product to buy for [plan] and [period]. Debug builds fall back
  /// to local ids; a release build with no product defined returns null.
  String? productFor(PlanId plan, BillingPeriod period) =>
      StoreProducts.subscriptions[(plan, period)] ??
      (_useLocal ? LocalSubscriptionBackend.productId(plan, period) : null);

  /// Buys [plan] for [period]: opens the store's sheet and follows the
  /// purchase to the end. It replaces the current subscription, if there is
  /// one. The plan is only active once the backend verified it; the store is
  /// told the purchase is delivered after that, never before.
  Stream<PurchaseProgress> subscribe(PlanId plan, BillingPeriod period) {
    final productId = productFor(plan, period);
    final change = changeFor(plan, period);
    final user = _user;
    return _purchase(
      productId,
      open: (id) => _billing.buySubscription(id, change: change),
      verify: (receipt) async {
        final subscription = await _backend.verifyPurchase(receipt);
        await _billing.completePurchase(receipt);
        if (identical(user, _user)) _active = subscription;
        return PurchaseSubscribed(subscription, restored: receipt.restored);
      },
    );
  }

  /// The store product for a top-up pack (debug: a local id).
  String? topUpProductFor(TopUpPack pack) =>
      StoreProducts.topUps[pack.id] ??
      (_useLocal ? LocalSubscriptionBackend.topUpProductId(pack.id) : null);

  /// Buys a top-up pack, like [subscribe]. The balance is credited by the
  /// backend; the store is told it is delivered only after that.
  Stream<PurchaseProgress> topUp(TopUpPack pack) {
    final user = _user;
    return _purchase(
      topUpProductFor(pack),
      open: _billing.buyConsumable,
      verify: (receipt) async {
        final balance = await _backend.verifyTopUp(receipt);
        await _billing.completePurchase(receipt);
        if (identical(user, _user)) _extra = balance;
        return PurchaseToppedUp(balance);
      },
    );
  }

  Stream<PurchaseProgress> _purchase(
    String? productId, {
    required Future<void> Function(String productId) open,
    required Future<PurchaseProgress> Function(PurchaseReceipt receipt) verify,
  }) async* {
    if (productId == null) {
      yield const PurchaseFailed();
      return;
    }
    final events = StreamController<BillingEvent>();
    final listener = _billing.events.listen(events.add);
    try {
      try {
        await open(productId);
      } on BillingUnavailable {
        yield const PurchaseFailed();
        return;
      }
      await for (final event in events.stream) {
        switch (event) {
          case BillingCancelled():
            yield const PurchaseClosed();
            return;
          case BillingError():
            yield const PurchaseFailed();
            return;
          case BillingPending():
            yield const PurchasePending();
            return;
          case BillingPurchased(:final receipt):
            yield const PurchaseConfirming();
            try {
              yield await verify(receipt);
            } on Object {
              // Not verified: nothing is unlocked or credited and the
              // purchase is left open, so the store does not treat it as
              // delivered.
              yield const PurchaseFailed();
            }
            return;
        }
      }
    } finally {
      await listener.cancel();
      unawaited(events.close());
    }
  }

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
