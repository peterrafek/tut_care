import '../../../api/subscription/subscription_repository.dart';
import '../../../api/subscription/subscription_backend.dart';
import '../../checkout/views_model/checkout_state.dart' show PurchaseStatus;
import 'subscription_plan.dart';

final class SubscriptionState {
  const SubscriptionState({
    required this.catalogue,
    this.period = SubscriptionCatalogue.defaultPeriod,
    this.loading = false,
    this.purchase = PurchaseStatus.idle,
    this.subscription,
    this.restored = false,
  });

  /// The plans, prices and top-ups to show.
  final PlanCatalogue catalogue;

  /// The billing period picked with the toggle.
  final BillingPeriod period;

  /// True while the store's prices are being asked for (release builds).
  final bool loading;

  /// Where the purchase started from this screen is.
  final PurchaseStatus purchase;

  /// Set when [purchase] is [PurchaseStatus.subscribed]: the backend's answer.
  final ActiveSubscription? subscription;

  /// The subscription came back from an earlier purchase.
  final bool restored;

  SubscriptionState copyWith({
    PlanCatalogue? catalogue,
    BillingPeriod? period,
    bool? loading,
    PurchaseStatus? purchase,
    ActiveSubscription? subscription,
    bool? restored,
  }) =>
      SubscriptionState(
        catalogue: catalogue ?? this.catalogue,
        period: period ?? this.period,
        loading: loading ?? this.loading,
        purchase: purchase ?? this.purchase,
        subscription: subscription ?? this.subscription,
        restored: restored ?? this.restored,
      );
}
