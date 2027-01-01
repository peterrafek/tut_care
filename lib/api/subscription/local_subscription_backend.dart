import '../../core/billing/billing_service.dart';
import '../../core/billing/store_products.dart';
import '../../core/cache/local_user_data.dart';
import 'subscription_backend.dart';
import 'subscription_change.dart';
import 'subscription_plan.dart';

/// DEBUG BUILDS AND TESTS ONLY. Pretends to be the backend: it "verifies"
/// purchases of the local product ids and works the renewal date out itself.
/// A release build uses [UnavailableSubscriptionBackend] (see `di.config.dart`).
class LocalSubscriptionBackend implements SubscriptionBackend {
  LocalSubscriptionBackend({LocalUserData? userData, DateTime Function()? now})
      : _now = now ?? DateTime.now {
    // It knows one user only: whoever is signed in.
    userData?.onClear(() => _current = null);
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
      renewsOn: renewalDate(offer.period, _now()),
    );
  }

  ActiveSubscription? _current;

  /// When a subscription bought at [from] renews: one period later. A month
  /// or a year later can land past the end of a shorter month ("31 Jan" + 1
  /// month), so it stops at that month's last day.
  static DateTime renewalDate(BillingPeriod period, DateTime from) {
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
