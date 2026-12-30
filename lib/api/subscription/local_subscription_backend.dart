import '../../core/billing/billing_service.dart';
import 'subscription_backend.dart';
import 'subscription_plan.dart';

/// DEBUG BUILDS AND TESTS ONLY. Pretends to be the backend: it "verifies"
/// purchases of the local product ids and works the renewal date out itself.
/// A release build uses [UnavailableSubscriptionBackend] (see `di.config.dart`).
class LocalSubscriptionBackend implements SubscriptionBackend {
  LocalSubscriptionBackend({DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  /// The product id a debug build uses for a plan and billing period.
  static String productId(PlanId plan, BillingPeriod period) =>
      'local.${plan.name}.${period.name}';

  @override
  Future<ActiveSubscription> verifyPurchase(PurchaseReceipt receipt) async {
    final parts = receipt.productId.split('.');
    if (parts.length != 3 || parts.first != 'local') {
      throw const VerificationFailed('not a local product');
    }
    final plan = PlanId.values.where((p) => p.name == parts[1]).firstOrNull;
    final period =
        BillingPeriod.values.where((p) => p.name == parts[2]).firstOrNull;
    final price = plan == null || period == null
        ? null
        : SubscriptionCatalogue.plans
            .firstWhere((p) => p.id == plan)
            .priceFor(period);
    if (plan == null || period == null || price == null) {
      throw const VerificationFailed('unknown plan');
    }
    return ActiveSubscription(
      plan: plan,
      period: period,
      priceEgp: price,
      renewsOn: _renewal(period, _now()),
    );
  }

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
