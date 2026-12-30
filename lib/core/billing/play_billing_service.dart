import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

import 'billing_service.dart';

/// Google Play Billing through `in_app_purchase`.
///
/// Prices only for now; buying comes with the purchase flow.
@LazySingleton(as: BillingService)
class PlayBillingService implements BillingService {
  PlayBillingService([InAppPurchase? store])
      : _store = store ?? InAppPurchase.instance;

  final InAppPurchase _store;

  @override
  Future<Map<String, StorePrice>> loadPrices(Set<String> productIds) async {
    if (productIds.isEmpty) return const {};
    if (!await _store.isAvailable()) {
      throw const BillingUnavailable('store not available');
    }
    final response = await _store.queryProductDetails(productIds);
    if (response.error != null) {
      throw BillingUnavailable(response.error!.message);
    }
    return {
      for (final product in response.productDetails)
        product.id: StorePrice(
          productId: product.id,
          amount: product.rawPrice,
          currencyCode: product.currencyCode,
        ),
    };
  }
}
