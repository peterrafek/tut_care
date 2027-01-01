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
import 'package:tut_care/presention/checkout/views/checkout_parts.dart';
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
      expect(find.byType(PlanCard), findsNWidgets(4));
      // A second tap while the sheet is open doesn't buy twice.
      await _get(tester, plan);
      expect(billing.bought, hasLength(1));
    });
  }

  testWidgets('with a paid plan, Continue with Free opens the subscription',
      (tester) async {
    await _open(tester, billing: FakeBillingService(onBuy: _paid));
    await tester.runAsync(
      () => getIt<SubscriptionRepository>()
          .subscribe(PlanId.basic, BillingPeriod.monthly)
          .drain<void>(),
    );
    await tester.pump();
    await _get(tester, PlanId.free);
    await settle(tester);
    expect(find.byType(SubscribedView), findsOneWidget);
    // Nothing was cancelled by that alone.
    expect(getIt<SubscriptionRepository>().currentPlan, PlanId.basic);
  });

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
    Future<void> tryAgain(WidgetTester tester, FakeBillingService store) async {
      // The billing stream's cancel completes outside the test's fake clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      await _get(tester, PlanId.basic);
      await settle(tester);
      expect(store.bought, hasLength(2));
    }

    testWidgets(
        'a failed payment stays on the plans with the notice in view, and can '
        'be tried again (${locale.languageCode})', (tester) async {
      final billing = FakeBillingService(onBuy: (_) => const [BillingError()]);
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
      await tryAgain(tester, billing);
    });

    testWidgets(
        'closing the store says nothing, and can be tried again '
        '(${locale.languageCode})', (tester) async {
      final billing =
          FakeBillingService(onBuy: (_) => const [BillingCancelled()]);
      await _open(tester, billing: billing, locale: locale);
      await _get(tester, PlanId.pro);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
      expect(find.byType(CheckoutNotice), findsNothing);
      await tryAgain(tester, billing);
    });
  }

  group('a subscriber', () {
    Future<FakeBillingService> openAsPlusMonthly(WidgetTester tester) async {
      final billing = FakeBillingService(onBuy: _paid);
      await _open(tester, billing: billing);
      await tester.runAsync(
        () => getIt<SubscriptionRepository>()
            .subscribe(PlanId.plus, BillingPeriod.monthly)
            .toList(),
      );
      return billing;
    }

    for (final (plan, period, change) in [
      (PlanId.pro, 'Monthly', SubscriptionChange.upgrade),
      (PlanId.basic, 'Monthly', SubscriptionChange.downgrade),
      (PlanId.plus, 'Yearly', SubscriptionChange.longerPeriod),
      (PlanId.plus, 'Weekly', SubscriptionChange.downgrade),
    ]) {
      testWidgets('choosing ${plan.name} $period replaces the subscription',
          (tester) async {
        final billing = await openAsPlusMonthly(tester);
        await tester.tap(find.text(period));
        await tester.pump();
        await _get(tester, plan);
        await settle(tester);
        expect(billing.changes, [null, change]);
        expect(find.byType(SubscribedView), findsOneWidget);
      });
    }

    testWidgets('choosing the plan they have buys nothing and shows it',
        (tester) async {
      final billing = await openAsPlusMonthly(tester);
      await _get(tester, PlanId.plus);
      await settle(tester);
      expect(billing.bought, hasLength(1));
      expect(find.byType(SubscribedView), findsOneWidget);
      expect(find.text('Cancel subscription'), findsOneWidget);
    });
  });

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
