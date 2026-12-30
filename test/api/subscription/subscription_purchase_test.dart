import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/subscription/local_subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';

import '../../helpers/fake_services.dart';

PurchaseReceipt _receipt(String id, {bool restored = false}) =>
    PurchaseReceipt(productId: id, token: 't-$id', restored: restored);

void main() {
  final proMonthly =
      LocalSubscriptionBackend.productId(PlanId.pro, BillingPeriod.monthly);

  Future<List<PurchaseProgress>> run(
    FakeBillingService billing,
    FakeSubscriptionBackend backend, {
    SubscriptionRepository? repo,
  }) {
    repo ??= SubscriptionRepository(billing, backend, useLocal: true);
    return repo.subscribe(PlanId.pro, BillingPeriod.monthly).toList();
  }

  test('a verified purchase confirms, then subscribes, then tells the store',
      () async {
    final billing = FakeBillingService(
      onBuy: (id) => [BillingPurchased(_receipt(id))],
    );
    final backend = FakeSubscriptionBackend(renewsOn: DateTime(2027, 5, 9));
    final repo = SubscriptionRepository(billing, backend, useLocal: true);

    final steps = await run(billing, backend, repo: repo);

    expect(steps[0], isA<PurchaseConfirming>());
    final done = steps[1] as PurchaseSubscribed;
    expect(steps, hasLength(2));
    expect(done.subscription.plan, PlanId.pro);
    expect(done.subscription.priceEgp, 399);
    // The renewal date is the backend's, not worked out in the app.
    expect(done.subscription.renewsOn, DateTime(2027, 5, 9));
    expect(done.restored, isFalse);
    expect(billing.bought, [proMonthly]);
    expect(billing.completed, hasLength(1));
    expect(repo.currentPlan, PlanId.pro);
  });

  test('the store is told "delivered" only after the backend verified',
      () async {
    final billing = FakeBillingService(
      onBuy: (id) => [BillingPurchased(_receipt(id))],
    );
    final backend = FakeSubscriptionBackend(fail: true);
    final repo = SubscriptionRepository(billing, backend, useLocal: true);

    final steps = await run(billing, backend, repo: repo);

    expect(steps.last, isA<PurchaseFailed>());
    expect(billing.completed, isEmpty);
    expect(repo.currentPlan, PlanId.free);
    expect(repo.activeSubscription, isNull);
  });

  test('a restored purchase is flagged restored', () async {
    final billing = FakeBillingService(
      onBuy: (id) => [BillingPurchased(_receipt(id, restored: true))],
    );
    final steps = await run(billing, FakeSubscriptionBackend());
    expect((steps.last as PurchaseSubscribed).restored, isTrue);
  });

  test('closing the store sheet is not an error', () async {
    final billing =
        FakeBillingService(onBuy: (_) => [const BillingCancelled()]);
    final steps = await run(billing, FakeSubscriptionBackend());
    expect(steps, [isA<PurchaseClosed>()]);
  });

  test('a payment that is still pending does not activate the plan', () async {
    final billing = FakeBillingService(onBuy: (_) => [const BillingPending()]);
    final backend = FakeSubscriptionBackend();
    final repo = SubscriptionRepository(billing, backend, useLocal: true);
    final steps = await run(billing, backend, repo: repo);
    expect(steps, [isA<PurchasePending>()]);
    expect(backend.verified, isEmpty);
    expect(repo.currentPlan, PlanId.free);
  });

  test('a store error is a failure', () async {
    final billing = FakeBillingService(
      onBuy: (_) => [const BillingError('declined')],
    );
    final steps = await run(billing, FakeSubscriptionBackend());
    expect(steps, [isA<PurchaseFailed>()]);
  });

  test('a sheet that cannot open is a failure', () async {
    final steps = await run(
      FakeBillingService(cannotOpenSheet: true),
      FakeSubscriptionBackend(),
    );
    expect(steps, [isA<PurchaseFailed>()]);
  });

  group('release build', () {
    test('has no store product yet, so nothing can be bought', () async {
      final billing = FakeBillingService();
      final repo = SubscriptionRepository(
        billing,
        const UnavailableSubscriptionBackend(),
        useLocal: false,
      );
      final steps =
          await repo.subscribe(PlanId.pro, BillingPeriod.monthly).toList();
      expect(steps, [isA<PurchaseFailed>()]);
      expect(billing.bought, isEmpty);
      expect(repo.currentPlan, PlanId.free);
    });

    test('the release backend never verifies, so it never unlocks a plan', () {
      expect(
        () => const UnavailableSubscriptionBackend()
            .verifyPurchase(_receipt('x')),
        throwsA(isA<VerificationFailed>()),
      );
    });
  });

  group('LocalSubscriptionBackend (debug and tests only)', () {
    test('verifies a local product and works the renewal out', () async {
      final backend =
          LocalSubscriptionBackend(now: () => DateTime(2027, 1, 31));
      final sub = await backend.verifyPurchase(
        _receipt(
          LocalSubscriptionBackend.productId(
              PlanId.basic, BillingPeriod.monthly),
        ),
      );
      expect(sub.priceEgp, 109);
      expect(sub.renewsOn, DateTime(2027, 2, 28));
    });

    test('refuses a product it does not know', () {
      expect(
        LocalSubscriptionBackend().verifyPurchase(_receipt('com.real.product')),
        throwsA(isA<VerificationFailed>()),
      );
    });
  });
}
