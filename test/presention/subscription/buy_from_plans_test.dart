import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/local_subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/checkout_view.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/subscription/views/plan_card.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

List<BillingEvent> _paid(String id) =>
    [BillingPurchased(PurchaseReceipt(productId: id, token: 't'))];

Future<void> _open(
  WidgetTester tester, {
  required FakeBillingService billing,
  FakeSubscriptionBackend? backend,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
}) async {
  if (getIt.isRegistered<SubscriptionRepository>()) {
    getIt.unregister<SubscriptionRepository>();
  }
  getIt.registerSingleton<SubscriptionRepository>(
    SubscriptionRepository(
      billing,
      backend ?? FakeSubscriptionBackend(),
      useLocal: true,
    ),
  );
  addTearDown(() {
    if (getIt.isRegistered<SubscriptionRepository>()) {
      getIt.unregister<SubscriptionRepository>();
    }
  });
  setScreenSize(tester, size);
  await pumpApp(tester, locale: locale, home: const SubscriptionView());
  await settle(tester);
}

Future<void> _get(WidgetTester tester, PlanId plan) async {
  final button = find.descendant(
    of: find.byKey(ValueKey(plan)),
    matching: find.byType(TcButton),
  );
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final plan in [PlanId.basic, PlanId.plus, PlanId.pro]) {
    testWidgets('Get ${plan.name} opens the store directly, on the period',
        (tester) async {
      final billing = FakeBillingService(onBuy: (_) => []);
      await _open(tester, billing: billing);
      await tester.tap(find.text('Yearly'));
      await tester.pump();
      await _get(tester, plan);
      expect(
        billing.bought,
        [LocalSubscriptionBackend.productId(plan, BillingPeriod.yearly)],
      );
      expect(find.byType(CheckoutView), findsNothing);
      expect(find.byType(PlanCard), findsNWidgets(4));
      // A second tap while the sheet is open doesn't buy twice.
      await _get(tester, plan);
      expect(billing.bought, hasLength(1));
    });
  }

  testWidgets('Subscribed opens only after the backend confirmed it',
      (tester) async {
    final gate = Completer<void>();
    await _open(
      tester,
      billing: FakeBillingService(onBuy: _paid),
      backend: FakeSubscriptionBackend(gate: gate),
    );
    await _get(tester, PlanId.pro);
    expect(find.byType(SubscribedView), findsNothing);
    expect(
      find.text('Confirming your subscription, one moment'),
      findsOneWidget,
    );
    gate.complete();
    await settle(tester);
    expect(find.byType(SubscribedView), findsOneWidget);
    expect(find.text('Pro, monthly'), findsOneWidget);
    expect(find.text('March 14, 2027'), findsOneWidget);
  });

  for (final (locale, message) in const [
    (Locale('en'), "Payment didn't go through. Try again."),
    (Locale('ar'), 'الدفع ماتمش. جرب تاني.'),
  ]) {
    for (final (name, events) in <(String, List<BillingEvent>)>[
      ('cancelling', const [BillingCancelled()]),
      ('a failed payment', const [BillingError()]),
    ]) {
      testWidgets(
          '$name stays on the plans with the notice in view, and can '
          'be tried again (${locale.languageCode})', (tester) async {
        final billing = FakeBillingService(onBuy: (_) => events);
        await _open(tester, billing: billing, locale: locale);
        await _get(tester, PlanId.pro);
        await settle(tester);
        expect(find.byType(SubscriptionView), findsOneWidget);
        expect(find.byType(SubscribedView), findsNothing);
        expect(find.text(message).hitTestable(), findsOneWidget);
        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(find.text(message)),
          matchesSemantics(label: message, isLiveRegion: true),
        );
        handle.dispose();
        // The billing stream's cancel completes outside the test's fake clock.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        await _get(tester, PlanId.basic);
        await settle(tester);
        expect(billing.bought, hasLength(2));
      });
    }
  }

  testWidgets('a purchase the backend refuses unlocks nothing', (tester) async {
    await _open(
      tester,
      billing: FakeBillingService(onBuy: _paid),
      backend: FakeSubscriptionBackend(fail: true),
    );
    await _get(tester, PlanId.pro);
    await settle(tester);
    expect(find.text("Payment didn't go through. Try again."), findsOneWidget);
    expect(find.byType(SubscribedView), findsNothing);
    expect(getIt<SubscriptionRepository>().currentPlan, PlanId.free);
  });

  testWidgets('a pending payment says so', (tester) async {
    await _open(
      tester,
      billing: FakeBillingService(onBuy: (_) => [const BillingPending()]),
    );
    await _get(tester, PlanId.pro);
    await settle(tester);
    expect(find.textContaining('Your payment is pending.'), findsOneWidget);
    expect(find.byType(SubscribedView), findsNothing);
  });

  testWidgets('the notice fits at 200% text on a small screen', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(
      tester,
      billing: FakeBillingService(onBuy: (_) => [const BillingPending()]),
      size: const Size(320, 640),
    );
    await _get(tester, PlanId.basic);
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
