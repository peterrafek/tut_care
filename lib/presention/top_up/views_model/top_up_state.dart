import '../../../api/subscription/subscription_plan.dart';
import '../../../api/subscription/usage.dart';
import '../../checkout/views_model/checkout_state.dart';

final class TopUpState {
  const TopUpState({
    required this.canTopUp,
    required this.packs,
    this.status = PurchaseStatus.idle,
    this.balance,
  });

  /// Top-ups are for subscribers: a Free user is told to choose a plan.
  final bool canTopUp;
  final List<TopUpPack> packs;

  /// Same steps as a subscription purchase; [PurchaseStatus.subscribed] here
  /// means "the top-up was credited".
  final PurchaseStatus status;

  /// The extra balance after the last top-up.
  final ExtraBalance? balance;

  bool get busy => status == PurchaseStatus.confirming;

  TopUpState copyWith({PurchaseStatus? status, ExtraBalance? balance}) =>
      TopUpState(
        canTopUp: canTopUp,
        packs: packs,
        status: status ?? this.status,
        balance: balance ?? this.balance,
      );
}
