import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/subscription/subscription_change.dart';
import 'billing_service.dart';
import 'store_products.dart';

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
    // Google Play is asked even when the app knows of no subscription (it was
    // just installed, for example): a second one is never bought beside it.
    final current = await _currentSubscription();
    if (current == null && change != null) {
      throw const BillingUnavailable('no subscription to change');
    }
    final started = await _store.buyNonConsumable(
      // Buying the same product again brings a cancelled subscription back.
      purchaseParam: current == null || current.productID == productId
          ? PurchaseParam(productDetails: product)
          : GooglePlayPurchaseParam(
              productDetails: product,
              changeSubscriptionParam: ChangeSubscriptionParam(
                oldPurchaseDetails: current,
                replacementMode: replacementModeFor(
                  change ?? _changeFrom(current.productID, productId),
                ),
              ),
            ),
    );
    if (!started) throw const BillingUnavailable('purchase did not start');
  }

  /// The subscription this Google account has for the app, if any.
  /// Not exercised on a device yet (needs Play Console products).
  Future<GooglePlayPurchaseDetails?> _currentSubscription() async {
    final addition =
        _store.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final past = await addition.queryPastPurchases();
    if (past.error != null) throw BillingUnavailable(past.error!.message);
    return past.pastPurchases
        .where((p) => !StoreProducts.topUps.containsValue(p.productID))
        .firstOrNull;
  }

  /// How the purchase replaces a subscription only Google Play knew about. A
  /// product that isn't ours to compare waits for the renewal: nothing the
  /// user paid for is lost.
  static SubscriptionChange _changeFrom(String oldId, String newId) {
    final from = StoreProducts.planOf(oldId);
    final to = StoreProducts.planOf(newId);
    return (from == null || to == null ? null : changeBetween(from, to)) ??
        SubscriptionChange.downgrade;
  }

  /// Google's recommended mode for each change. The prorated price is only
  /// allowed when the price per day goes up, which a longer period of the same
  /// plan doesn't do.
  static ReplacementMode replacementModeFor(SubscriptionChange change) =>
      switch (change) {
        SubscriptionChange.upgrade => ReplacementMode.chargeProratedPrice,
        SubscriptionChange.downgrade => ReplacementMode.deferred,
        SubscriptionChange.longerPeriod => ReplacementMode.chargeFullPrice,
      };

  @override
  Future<void> openSubscriptionPage(String productId) async {
    final app = await PackageInfo.fromPlatform();
    final page = Uri.https(
      'play.google.com',
      '/store/account/subscriptions',
      {'sku': productId, 'package': app.packageName},
    );
    if (!await launchUrl(page, mode: LaunchMode.externalApplication)) {
      throw const BillingUnavailable('subscription page did not open');
    }
  }

  @override
  Future<bool?> willRenew(String productId) async {
    try {
      final current = await _currentSubscription();
      return current?.productID == productId
          ? current!.billingClientPurchase.isAutoRenewing
          : null;
    } on Object {
      return null;
    }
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
