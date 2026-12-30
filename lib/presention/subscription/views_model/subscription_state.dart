import '../../../api/subscription/subscription_repository.dart';
import 'subscription_plan.dart';

final class SubscriptionState {
  const SubscriptionState({
    required this.catalogue,
    this.period = SubscriptionCatalogue.defaultPeriod,
    this.loading = false,
  });

  /// The plans, prices and top-ups to show.
  final PlanCatalogue catalogue;

  /// The billing period picked with the toggle.
  final BillingPeriod period;

  /// True while the store's prices are being asked for (release builds).
  final bool loading;

  SubscriptionState copyWith({
    PlanCatalogue? catalogue,
    BillingPeriod? period,
    bool? loading,
  }) =>
      SubscriptionState(
        catalogue: catalogue ?? this.catalogue,
        period: period ?? this.period,
        loading: loading ?? this.loading,
      );
}
