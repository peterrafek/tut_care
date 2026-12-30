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
