import '../../core/billing/billing_service.dart';
import '../../core/billing/store_products.dart';
import '../../core/cache/local_user_data.dart';
import 'subscription_backend.dart';
import 'subscription_change.dart';
import 'subscription_plan.dart';
import 'usage.dart';

/// DEBUG BUILDS AND TESTS ONLY. Pretends to be the backend: it "verifies"
/// purchases of the local product ids and works the renewal date out itself.
/// A release build uses [UnavailableSubscriptionBackend] (see `di.config.dart`).
class LocalSubscriptionBackend implements SubscriptionBackend {
  LocalSubscriptionBackend({LocalUserData? userData, DateTime Function()? now})
      : _now = now ?? DateTime.now {
    // It knows one user only: whoever is signed in.
    userData?.onClear(() {
      _current = null;
      _images = 0;
      _minutes = 0;
    });
  }

  final DateTime Function() _now;

  /// The product id a debug build uses for a plan and billing period.
  static String productId(PlanId plan, BillingPeriod period) =>
      'local.${plan.name}.${period.name}';

  /// The plan and period [productId] sells and its price in the brief: what
  /// the demo payment sheet shows. Null for any other product.
  static ({SubscriptionPlan plan, BillingPeriod period, int priceEgp})? offerOf(
    String productId,
  ) {
    for (final plan in SubscriptionCatalogue.plans) {
      if (plan.isFree) continue;
      for (final MapEntry(key: period, value: price) in plan.prices.entries) {
        if (LocalSubscriptionBackend.productId(plan.id, period) == productId ||
            StoreProducts.subscriptions[(plan.id, period)] == productId) {
          return (plan: plan, period: period, priceEgp: price);
        }
      }
    }
    return null;
  }

  /// The product id a debug build uses for a top-up pack.
  static String topUpProductId(String packId) => 'local.topup.$packId';

  int _images = 0;
  int _minutes = 0;

  @override
  Future<ExtraBalance> verifyTopUp(PurchaseReceipt receipt) async {
    const prefix = 'local.topup.';
    if (!receipt.productId.startsWith(prefix)) {
      throw const VerificationFailed('not a local top-up');
    }
    final id = receipt.productId.substring(prefix.length);
    final pack =
        SubscriptionCatalogue.topUps.where((p) => p.id == id).firstOrNull;
    if (pack == null) throw const VerificationFailed('unknown pack');
    if (pack.kind == TopUpKind.images) {
      _images += pack.amount;
    } else {
      _minutes += pack.amount;
    }
    final now = _now();
    return ExtraBalance(
      images: _images,
      speechMinutes: _minutes,
      // Valid for three months.
      validUntil: DateTime(now.year, now.month + 3, now.day),
    );
  }

  @override
  Future<ActiveSubscription> verifyPurchase(PurchaseReceipt receipt) async {
    final offer = offerOf(receipt.productId);
    if (offer == null) throw const VerificationFailed('unknown plan');
    final bought = (offer.plan.id, offer.period);
    final current = _current;
    if (current != null && _now().isBefore(current.renewsOn)) {
      final change = changeBetween((current.plan, current.period), bought);
      // Paid for until the renewal: a lower one takes over then, and the same
      // one just goes on renewing.
      if (change == null || change == SubscriptionChange.downgrade) {
        return _current = ActiveSubscription(
          plan: current.plan,
          period: current.period,
          priceEgp: current.priceEgp,
          renewsOn: current.renewsOn,
          next: change == null ? null : bought,
        );
      }
    }
    return _current = ActiveSubscription(
      plan: offer.plan.id,
      period: offer.period,
      priceEgp: offer.priceEgp,
      renewsOn: _renewal(offer.period, _now()),
    );
  }

  ActiveSubscription? _current;

  static DateTime _renewal(BillingPeriod period, DateTime from) {
    int months(int n) => from.month - 1 + n;
    DateTime addMonths(int n) {
      final year = from.year + months(n) ~/ 12;
      final month = months(n) % 12 + 1;
      final last = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, from.day > last ? last : from.day);
    }

    return switch (period) {
      BillingPeriod.weekly => DateTime(from.year, from.month, from.day + 7),
      BillingPeriod.monthly => addMonths(1),
      BillingPeriod.yearly => addMonths(12),
    };
  }
}
