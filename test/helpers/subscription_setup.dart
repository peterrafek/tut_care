import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/di/di.dart';

import 'fake_services.dart';

/// Registers a repository for the screens to find, and removes it after the
/// test. With [plan] the user has bought that plan (through the fakes).
Future<SubscriptionRepository> registerRepository(
  WidgetTester tester, {
  PlanId? plan,
  FakeBillingService? billing,
  FakeSubscriptionBackend? backend,
}) async {
  final store = billing ??
      FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 'tok-$id')),
        ],
      );
  final repository = SubscriptionRepository(
    store,
    backend ?? FakeSubscriptionBackend(),
    useLocal: true,
  );
  if (plan != null) {
    await tester.runAsync(
      () => repository.subscribe(plan, BillingPeriod.monthly).toList(),
    );
  }
  if (getIt.isRegistered<SubscriptionRepository>()) {
    getIt.unregister<SubscriptionRepository>();
  }
  getIt.registerSingleton<SubscriptionRepository>(repository);
  addTearDown(() {
    if (getIt.isRegistered<SubscriptionRepository>()) {
      getIt.unregister<SubscriptionRepository>();
    }
  });
  return repository;
}
