import 'dart:async';

import 'billing_service.dart';

/// A pretend store for debug builds and tests ONLY. It has no sheet and takes
/// no money: [buySubscription] "succeeds" after a moment. A release build
/// never uses it (see `di.config.dart`); `--dart-define=REAL_BILLING=true`
/// makes a debug build use Google Play too.
class DebugBillingService implements BillingService {
  DebugBillingService({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;
  final _events = StreamController<BillingEvent>.broadcast();

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<Map<String, StorePrice>> loadPrices(Set<String> productIds) async =>
      const {};

  @override
  Future<void> buySubscription(
    String productId, {
    SubscriptionChange? change,
  }) async {
    Timer(delay, () {
      _events.add(
        BillingPurchased(
          PurchaseReceipt(productId: productId, token: 'debug-$productId'),
        ),
      );
    });
  }

  @override
  Future<void> buyConsumable(String productId) => buySubscription(productId);

  @override
  Future<void> restorePurchases() async {}

  @override
  Future<void> completePurchase(PurchaseReceipt receipt) async {}
}
