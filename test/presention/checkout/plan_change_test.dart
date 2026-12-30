import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/checkout_view.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

Future<FakeBillingService> _open(
  WidgetTester tester, {
  required PlanId from,
  required PlanId to,
  Locale locale = const Locale('en'),
}) async {
  final billing = FakeBillingService(
    onBuy: (id) => [
      BillingPurchased(PurchaseReceipt(productId: id, token: 'tok-$id')),
    ],
  );
  final repo = await registerRepository(tester, plan: from, billing: billing);
  final price = SubscriptionCatalogue.plans
      .firstWhere((p) => p.id == to)
      .priceFor(BillingPeriod.monthly)!;
  setScreenSize(tester, const Size(390, 844));
  await pumpApp(
    tester,
    locale: locale,
    home: CheckoutView(
      args: CheckoutArgs(
          plan: to, period: BillingPeriod.monthly, priceEgp: price),
    ),
  );
  await settle(tester);
  expect(repo.activeSubscription, isNotNull);
  return billing;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('upgrade: title, note, and the store is asked to upgrade',
      (tester) async {
    final billing = await _open(tester, from: PlanId.basic, to: PlanId.pro);
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    expect(
      find.text(
        'Your new plan starts right away. Google Play shows the amount before you confirm.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TcButton, 'Subscribe'));
    await settle(tester);
    expect(billing.changes.last, SubscriptionChange.upgrade);
  });

  testWidgets('downgrade: the note says when the current plan ends',
      (tester) async {
    final billing = await _open(tester, from: PlanId.pro, to: PlanId.basic);
    expect(find.text('Change to Basic'), findsOneWidget);
    // The date is the backend's renewal date of the current plan.
    expect(
      find.text(
        'You keep your current plan until March 14, 2027, then Basic starts. No refund.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TcButton, 'Subscribe'));
    await settle(tester);
    expect(billing.changes.last, SubscriptionChange.downgrade);
  });

  testWidgets('a first subscription has no change note', (tester) async {
    final billing = FakeBillingService();
    await registerRepository(tester, billing: billing);
    setScreenSize(tester, const Size(390, 844));
    await pumpApp(
      tester,
      home: const CheckoutView(
        args: CheckoutArgs(
          plan: PlanId.pro,
          period: BillingPeriod.monthly,
          priceEgp: 399,
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Subscription summary'), findsOneWidget);
    expect(find.textContaining('Google Play shows'), findsNothing);
    expect(find.textContaining('No refund'), findsNothing);
  });

  testWidgets('Arabic copy', (tester) async {
    await _open(
      tester,
      from: PlanId.pro,
      to: PlanId.plus,
      locale: const Locale('ar'),
    );
    expect(find.text('التغيير إلى بلس'), findsOneWidget);
    expect(
      find.text(
        'هتفضل على باقتك الحالية لحد ١٤ مارس ٢٠٢٧، وبعدها تبدأ بلس. مفيش استرداد.',
      ),
      findsOneWidget,
    );
  });

  test('changeFor tells upgrade, downgrade and neither', () async {
    final repo = SubscriptionRepository(
      FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
        ],
      ),
      FakeSubscriptionBackend(),
      useLocal: true,
    );
    expect(repo.changeFor(PlanId.pro), isNull); // first subscription
    await repo.subscribe(PlanId.plus, BillingPeriod.monthly).toList();
    expect(repo.changeFor(PlanId.pro), SubscriptionChange.upgrade);
    expect(repo.changeFor(PlanId.basic), SubscriptionChange.downgrade);
    expect(repo.changeFor(PlanId.plus), isNull); // same plan
  });
}
