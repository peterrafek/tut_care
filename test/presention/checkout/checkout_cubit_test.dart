import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_cubit.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_intent.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_state.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

import '../../helpers/fake_services.dart';

CheckoutCubit _cubit(
  PlanId plan,
  BillingPeriod period,
  int price, {
  DateTime? now,
}) =>
    CheckoutCubit(
      CheckoutArgs(
        plan: plan,
        period: period,
        priceEgp: price,
        change: SubscriptionChange.upgrade,
      ),
      repository: SubscriptionRepository(
        FakeBillingService(),
        FakeSubscriptionBackend(),
        useLocal: true,
      ),
      now: () => now ?? DateTime(2026, 12, 30),
    );

void main() {
  purchaseTests();
  group('CheckoutCubit', () {
    test('keeps the plan, the period and the price it was given', () {
      final cubit = _cubit(PlanId.pro, BillingPeriod.monthly, 399);
      expect(cubit.state.plan.id, PlanId.pro);
      expect(cubit.state.period, BillingPeriod.monthly);
      expect(cubit.state.priceEgp, 399);
      cubit.close();
    });

    test('shows the price it was handed, not the catalogue price', () {
      // In a release build the price is the store's.
      final cubit = _cubit(PlanId.plus, BillingPeriod.monthly, 250);
      expect(cubit.state.priceEgp, 250);
      cubit.close();
    });

    test('renewal is one period after now', () {
      final now = DateTime(2026, 12, 30);
      expect(
        _cubit(PlanId.basic, BillingPeriod.weekly, 29, now: now)
            .state
            .renewalDate,
        DateTime(2027, 1, 6),
      );
      expect(
        _cubit(PlanId.pro, BillingPeriod.monthly, 399, now: now)
            .state
            .renewalDate,
        DateTime(2027, 1, 30),
      );
      expect(
        _cubit(PlanId.pro, BillingPeriod.yearly, 3990, now: now)
            .state
            .renewalDate,
        DateTime(2027, 12, 30),
      );
    });
  });
}

CheckoutCubit _buying(
  FakeBillingService billing,
  FakeSubscriptionBackend backend,
) =>
    CheckoutCubit(
      const CheckoutArgs(
        plan: PlanId.pro,
        period: BillingPeriod.monthly,
        priceEgp: 399,
        change: SubscriptionChange.upgrade,
      ),
      repository: SubscriptionRepository(billing, backend, useLocal: true),
      now: () => DateTime(2026, 12, 30),
    );

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void purchaseTests() {
  group('CheckoutCubit purchase', () {
    test('subscribes after the backend verified it', () async {
      final cubit = _buying(
        FakeBillingService(
          onBuy: (id) => [
            BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
          ],
        ),
        FakeSubscriptionBackend(renewsOn: DateTime(2027, 3, 14)),
      );
      final seen = <PurchaseStatus>[];
      final sub = cubit.stream.listen((s) => seen.add(s.status));
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(seen, [PurchaseStatus.confirming, PurchaseStatus.subscribed]);
      expect(cubit.state.subscription!.renewsOn, DateTime(2027, 3, 14));
      await sub.cancel();
      await cubit.close();
    });

    test('closing the sheet goes back to idle without a message', () async {
      final cubit = _buying(
        FakeBillingService(onBuy: (_) => [const BillingCancelled()]),
        FakeSubscriptionBackend(),
      );
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(cubit.state.status, PurchaseStatus.idle);
      expect(cubit.state.subscription, isNull);
      await cubit.close();
    });

    test('a refused purchase fails and does not subscribe', () async {
      final cubit = _buying(
        FakeBillingService(
          onBuy: (id) => [
            BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
          ],
        ),
        FakeSubscriptionBackend(fail: true),
      );
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(cubit.state.status, PurchaseStatus.failed);
      expect(cubit.state.subscription, isNull);
      await cubit.close();
    });

    test('a pending payment is pending, not subscribed', () async {
      final cubit = _buying(
        FakeBillingService(onBuy: (_) => [const BillingPending()]),
        FakeSubscriptionBackend(),
      );
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(cubit.state.status, PurchaseStatus.pending);
      await cubit.close();
    });

    test('a second tap while confirming does not buy twice', () async {
      final gate = Completer<void>();
      final billing = FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
        ],
      );
      final cubit = _buying(billing, FakeSubscriptionBackend(gate: gate));
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(cubit.state.busy, isTrue);
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(billing.bought, hasLength(1));
      gate.complete();
      await _settle();
      expect(cubit.state.status, PurchaseStatus.subscribed);
      await cubit.close();
    });

    test('can try again after a failure', () async {
      final billing = FakeBillingService(
        onBuy: (_) => [const BillingError('declined')],
      );
      final cubit = _buying(billing, FakeSubscriptionBackend());
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(cubit.state.status, PurchaseStatus.failed);
      cubit.doIntent(intent: const SubscribeIntent());
      await _settle();
      expect(billing.bought, hasLength(2));
      await cubit.close();
    });
  });
}
