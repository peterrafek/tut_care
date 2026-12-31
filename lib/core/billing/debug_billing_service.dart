import 'dart:async';

import 'billing_service.dart';
import 'demo_store.dart';

/// A pretend store for debug builds and tests ONLY. It takes no money: a
/// subscription opens the demo payment sheet through [askToPay], and paying
/// there always "succeeds". A release build never uses it (see
/// `di.config.dart`) and can't create it; `--dart-define=REAL_BILLING=true`
/// makes a debug build use Google Play too.
class DebugBillingService implements BillingService {
  DebugBillingService({
    required this.askToPay,
    this.delay = const Duration(milliseconds: 600),
  }) {
    DemoStore.ensureAvailable();
  }

  /// Opens the demo payment sheet for a product. True when the user paid,
  /// false when they closed it.
  final Future<bool> Function(String productId) askToPay;

  /// How long a top-up takes: it has no sheet.
  final Duration delay;
  final _events = StreamController<BillingEvent>.broadcast();
  bool _cancelled = false;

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
    if (!await askToPay(productId)) {
      _events.add(const BillingCancelled());
      return;
    }
    _cancelled = false;
    _bought(productId);
  }

  @override
  Future<void> buyConsumable(String productId) async {
    Timer(delay, () => _bought(productId));
  }

  void _bought(String productId) => _events.add(
        BillingPurchased(
          PurchaseReceipt(productId: productId, token: 'debug-$productId'),
        ),
      );

  /// There is no page to open here, so it pretends the user cancelled on it.
  @override
  Future<void> openSubscriptionPage(String productId) async {
    _cancelled = true;
  }

  @override
  Future<bool?> willRenew(String productId) async => !_cancelled;

  @override
  Future<void> restorePurchases() async {}

  @override
  Future<void> completePurchase(PurchaseReceipt receipt) async {}
}
