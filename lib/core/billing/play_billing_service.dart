import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'billing_service.dart';

/// Google Play Billing through `in_app_purchase`.
///
/// The purchase sheet is Google's own; the app never draws it and never sees
/// card details.
class PlayBillingService implements BillingService {
  PlayBillingService([InAppPurchase? store])
      : _store = store ?? InAppPurchase.instance {
    _updates = _store.purchaseStream.listen(_onPurchases, onError: (Object e) {
      _events.add(BillingError('$e'));
    });
  }

  final InAppPurchase _store;
  late final StreamSubscription<List<PurchaseDetails>> _updates;
  final _events = StreamController<BillingEvent>.broadcast();
  final _open = <String, PurchaseDetails>{};
  bool _restoring = false;

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<Map<String, StorePrice>> loadPrices(Set<String> productIds) async {
    if (productIds.isEmpty) return const {};
    final response = await _query(productIds);
    return {
      for (final product in response.productDetails)
        product.id: StorePrice(
          productId: product.id,
          amount: product.rawPrice,
          currencyCode: product.currencyCode,
        ),
    };
  }

  Future<ProductDetailsResponse> _query(Set<String> ids) async {
    if (!await _store.isAvailable()) {
      throw const BillingUnavailable('store not available');
    }
    final response = await _store.queryProductDetails(ids);
    if (response.error != null) {
      throw BillingUnavailable(response.error!.message);
    }
    return response;
  }

  @override
  Future<void> buySubscription(
    String productId, {
    SubscriptionChange? change,
  }) async {
    final response = await _query({productId});
    if (response.productDetails.isEmpty) {
      throw BillingUnavailable('unknown product $productId');
    }
    final product = response.productDetails.first;
    final started = await _store.buyNonConsumable(
      purchaseParam: change == null
          ? PurchaseParam(productDetails: product)
          : GooglePlayPurchaseParam(
              productDetails: product,
              changeSubscriptionParam: await _replacing(change),
            ),
    );
    if (!started) throw const BillingUnavailable('purchase did not start');
  }

  /// The user's current Play subscription and how it is replaced: an upgrade
  /// charges the difference now, a downgrade waits for the period's end.
  /// Not exercised on a device yet (needs Play Console products).
  Future<ChangeSubscriptionParam> _replacing(SubscriptionChange change) async {
    final addition =
        _store.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final past = await addition.queryPastPurchases();
    final old = past.pastPurchases.whereType<GooglePlayPurchaseDetails>();
    if (old.isEmpty) {
      throw const BillingUnavailable('no subscription to change');
    }
    return ChangeSubscriptionParam(
      oldPurchaseDetails: old.first,
      replacementMode: change == SubscriptionChange.upgrade
          ? ReplacementMode.chargeProratedPrice
          : ReplacementMode.deferred,
    );
  }

  @override
  Future<void> buyConsumable(String productId) async {
    final response = await _query({productId});
    if (response.productDetails.isEmpty) {
      throw BillingUnavailable('unknown product $productId');
    }
    // Not consumed here: it is consumed (completed) once the backend has
    // credited the balance, so a lost connection never loses a paid top-up.
    final started = await _store.buyConsumable(
      purchaseParam:
          PurchaseParam(productDetails: response.productDetails.first),
      autoConsume: false,
    );
    if (!started) throw const BillingUnavailable('purchase did not start');
  }

  @override
  Future<void> restorePurchases() async {
    _restoring = true;
    await _store.restorePurchases();
  }

  @override
  Future<void> completePurchase(PurchaseReceipt receipt) async {
    final details = _open.remove(receipt.token);
    if (details != null && details.pendingCompletePurchase) {
      await _store.completePurchase(details);
    }
  }

  void _onPurchases(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _events.add(const BillingPending());
        case PurchaseStatus.canceled:
          _events.add(const BillingCancelled());
        case PurchaseStatus.error:
          _events.add(BillingError(purchase.error?.message));
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final token = purchase.verificationData.serverVerificationData;
          _open[token] = purchase;
          _events.add(
            BillingPurchased(
              PurchaseReceipt(
                productId: purchase.productID,
                token: token,
                restored:
                    purchase.status == PurchaseStatus.restored || _restoring,
              ),
            ),
          );
      }
    }
    _restoring = false;
  }

  Future<void> dispose() async {
    await _updates.cancel();
    await _events.close();
  }
}
