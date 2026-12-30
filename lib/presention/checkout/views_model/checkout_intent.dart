sealed class CheckoutIntent {
  const CheckoutIntent();
}

/// The user tapped Subscribe: open the store's sheet and follow the purchase.
final class SubscribeIntent extends CheckoutIntent {
  const SubscribeIntent();
}
