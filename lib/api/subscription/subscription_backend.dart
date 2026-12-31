import '../../core/billing/billing_service.dart';
import 'subscription_plan.dart';
import 'usage.dart';

/// A subscription the backend has verified: the only thing that makes a plan
/// "active" in the app.
class ActiveSubscription {
  const ActiveSubscription({
    required this.plan,
    required this.period,
    required this.priceEgp,
    required this.renewsOn,
    this.willRenew = true,
    this.next,
  });

  final PlanId plan;
  final BillingPeriod period;
  final int priceEgp;

  /// The next renewal, as the backend says (never worked out in the app).
  final DateTime renewsOn;

  /// False once the user cancelled: the plan stays active until [renewsOn],
  /// then ends.
  final bool willRenew;

  /// The lower plan (or shorter period) that takes over on [renewsOn], if the
  /// user picked one. Until then this subscription goes on.
  final (PlanId, BillingPeriod)? next;

  ActiveSubscription withRenewal({required bool willRenew}) =>
      ActiveSubscription(
        plan: plan,
        period: period,
        priceEgp: priceEgp,
        renewsOn: renewsOn,
        willRenew: willRenew,
        next: next,
      );
}

/// The backend refused the purchase, or can't verify purchases yet.
class VerificationFailed implements Exception {
  const VerificationFailed([this.reason]);

  final String? reason;

  @override
  String toString() => 'VerificationFailed(${reason ?? ''})';
}

/// Verifies a store purchase and returns the subscription it created.
///
/// Must be idempotent: the same purchase token again returns the same
/// subscription (restore, retry after a lost connection).
abstract interface class SubscriptionBackend {
  Future<ActiveSubscription> verifyPurchase(PurchaseReceipt receipt);

  /// Verifies a top-up and returns the user's extra balance after it was
  /// credited (valid for three months).
  Future<ExtraBalance> verifyTopUp(PurchaseReceipt receipt);
}

/// The release implementation until the backend has a verification endpoint
/// (the API file has none): it verifies nothing, so no plan is ever unlocked.
class UnavailableSubscriptionBackend implements SubscriptionBackend {
  const UnavailableSubscriptionBackend();

  @override
  Future<ActiveSubscription> verifyPurchase(PurchaseReceipt receipt) =>
      throw const VerificationFailed('no verification endpoint yet');

  @override
  Future<ExtraBalance> verifyTopUp(PurchaseReceipt receipt) =>
      throw const VerificationFailed('no verification endpoint yet');
}
