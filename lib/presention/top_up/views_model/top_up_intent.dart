import '../../../api/subscription/subscription_plan.dart';

sealed class TopUpIntent {
  const TopUpIntent();
}

/// The user picked a pack: open the store's sheet for it.
final class BuyTopUpIntent extends TopUpIntent {
  const BuyTopUpIntent(this.pack);

  final TopUpPack pack;
}
