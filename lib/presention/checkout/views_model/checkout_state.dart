import '../../../api/subscription/subscription_backend.dart';
import '../../subscription/views_model/subscription_plan.dart';

/// Where the purchase is. Only [subscribed] means the plan is active.
enum PurchaseStatus {
  /// Nothing started, or the user closed the store's sheet (no message).
  idle,

  /// The store took the payment; the backend is checking it.
  confirming,

  /// Verified by the backend.
  subscribed,

  /// The payment isn't final yet.
  pending,

  failed,
}

final class CheckoutState {
  const CheckoutState({
    required this.plan,
    required this.period,
    required this.priceEgp,
    required this.renewalDate,
    this.status = PurchaseStatus.idle,
    this.restored = false,
    this.subscription,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final int priceEgp;

  /// When the plan renews if it is bought now (an estimate for the summary;
  /// the subscribed screen shows the backend's date).
  final DateTime renewalDate;

  final PurchaseStatus status;

  /// The subscription came back from an earlier purchase (restored).
  final bool restored;

  /// Set when [status] is [PurchaseStatus.subscribed]: the backend's answer.
  final ActiveSubscription? subscription;

  bool get busy => status == PurchaseStatus.confirming;

  CheckoutState copyWith({
    PurchaseStatus? status,
    bool? restored,
    ActiveSubscription? subscription,
  }) =>
      CheckoutState(
        plan: plan,
        period: period,
        priceEgp: priceEgp,
        renewalDate: renewalDate,
        status: status ?? this.status,
        restored: restored ?? this.restored,
        subscription: subscription ?? this.subscription,
      );
}
