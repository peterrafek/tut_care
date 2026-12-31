/// A price the store reports for one product.
class StorePrice {
  const StorePrice({
    required this.productId,
    required this.amount,
    required this.currencyCode,
  });

  final String productId;

  /// In the currency's main unit (109.0 for 109 EGP).
  final double amount;
  final String currencyCode;
}

/// The one door to the app store's billing.
///
/// Google Play implements it first (`PlayBillingService`); Apple's In-App
/// Purchase can implement the same interface later. Screens and the
/// repository only know this interface.
abstract interface class BillingService {
  /// What happens to a purchase: the store reports it here, after
  /// [buySubscription] or [restorePurchases]. Broadcast: listen before buying.
  Stream<BillingEvent> get events;

  /// Opens the store's own purchase sheet for [productId]. The outcome comes
  /// on [events]. Throws a [BillingUnavailable] when the sheet can't open.
  ///
  /// With [change], the purchase replaces the user's current subscription (see
  /// [SubscriptionChange]). The store never ends up with two subscriptions.
  Future<void> buySubscription(String productId, {SubscriptionChange? change});

  /// Opens the store's sheet for a top-up pack (a consumable). The outcome
  /// comes on [events], like [buySubscription].
  Future<void> buyConsumable(String productId);

  /// Opens the store's own page for the user's subscription to [productId],
  /// where they cancel it. The app can't cancel it itself. Throws a
  /// [BillingUnavailable] when the page can't open.
  Future<void> openSubscriptionPage(String productId);

  /// Whether the user's subscription to [productId] renews: false once it is
  /// cancelled, though it stays active until its end date. Null when the store
  /// can't say.
  Future<bool?> willRenew(String productId);

  /// Asks the store for purchases the user already owns. They come on
  /// [events] with `restored: true`.
  Future<void> restorePurchases();

  /// Tells the store the purchase is delivered (acknowledges it). Only call it
  /// after the backend verified the purchase; an unacknowledged purchase is
  /// refunded by Google Play after three days.
  Future<void> completePurchase(PurchaseReceipt receipt);

  /// The store's prices for [productIds]. Products the store doesn't know are
  /// left out. Fails with a [BillingUnavailable] when the store can't be
  /// reached.
  Future<Map<String, StorePrice>> loadPrices(Set<String> productIds);
}

class BillingUnavailable implements Exception {
  const BillingUnavailable([this.reason]);

  final String? reason;

  @override
  String toString() => 'BillingUnavailable(${reason ?? ''})';
}

/// How a new subscription replaces the current one.
enum SubscriptionChange {
  /// A higher plan: starts now, the store charges the difference.
  upgrade,

  /// A lower plan, or a shorter period: starts when the current period ends.
  downgrade,

  /// The same plan for a longer period: starts now, at the full price; the
  /// store adds the time that was left.
  longerPeriod,
}

/// What the store hands over for a purchase; the backend verifies it.
class PurchaseReceipt {
  const PurchaseReceipt({
    required this.productId,
    required this.token,
    this.restored = false,
  });

  final String productId;

  /// Play's purchase token.
  final String token;

  /// True when the user already owned it (restore, or an earlier purchase
  /// delivered again), not bought just now.
  final bool restored;
}

/// What the store reports about a purchase.
sealed class BillingEvent {
  const BillingEvent();
}

/// The payment is not final yet (for example, waiting for a bank).
final class BillingPending extends BillingEvent {
  const BillingPending();
}

/// The store took the payment. Not a plan until the backend verifies it.
final class BillingPurchased extends BillingEvent {
  const BillingPurchased(this.receipt);

  final PurchaseReceipt receipt;
}

final class BillingError extends BillingEvent {
  const BillingError([this.reason]);

  final String? reason;
}

/// The user closed the store's sheet. Not an error.
final class BillingCancelled extends BillingEvent {
  const BillingCancelled();
}
