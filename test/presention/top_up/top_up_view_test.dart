import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/top_up/views/top_up_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

Future<FakeBillingService> _open(
  WidgetTester tester, {
  PlanId? plan,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  List<BillingEvent> Function(String id)? onBuy,
  FakeSubscriptionBackend? backend,
}) async {
  List<BillingEvent> purchased(String id) => [
        BillingPurchased(PurchaseReceipt(productId: id, token: 'tok-$id')),
      ];
  // The plan is bought with a working store; then the store behaves as the
  // test wants.
  final billing = FakeBillingService(onBuy: purchased);
  await registerRepository(
    tester,
    plan: plan,
    billing: billing,
    backend: backend,
  );
  billing.bought.clear();
  billing.onBuy = onBuy ?? purchased;
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    home: const TopUpView(),
  );
  await settle(tester);
  return billing;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Top-up (English)', () {
    testWidgets('lists the four packs with their prices', (tester) async {
      await _open(tester, plan: PlanId.plus);
      for (final text in [
        'Add extra balance',
        '50 images', '35 EGP',
        '100 images', '65 EGP',
        '15 minutes of speech', '29 EGP',
        '45 minutes of speech', '79 EGP', //
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a Free user is told to choose a plan first', (tester) async {
      await _open(tester);
      expect(
        find.text('Top-ups are for subscribers. Choose a plan first.'),
        findsOneWidget,
      );
      expect(find.text('50 images'), findsNothing);
      expect(find.text('See plans'), findsOneWidget);
    });

    testWidgets('buying a pack credits the balance the backend returned',
        (tester) async {
      final billing = await _open(tester, plan: PlanId.plus);
      await tester.tap(find.text('50 images'));
      await settle(tester);
      expect(billing.bought, ['local.topup.topup_images_50']);
      expect(billing.completed, hasLength(2)); // plan + top-up
      expect(
        find.text('Extra balance: 50 images, valid until March 30, 2027'),
        findsOneWidget,
      );
    });

    testWidgets('closing the Google Play sheet says nothing', (tester) async {
      await _open(
        tester,
        plan: PlanId.plus,
        onBuy: (_) => [const BillingCancelled()],
      );
      await tester.tap(find.text('100 images'));
      await settle(tester);
      for (final text in [
        'Payment didn\'t go through. Try again.',
        'Confirming your subscription, one moment',
      ]) {
        expect(find.text(text), findsNothing);
      }
      expect(find.textContaining('Extra balance'), findsNothing);
    });

    testWidgets('a refused purchase credits nothing and says so',
        (tester) async {
      await _open(
        tester,
        plan: PlanId.plus,
        backend: FakeSubscriptionBackend(),
        onBuy: (id) => [const BillingError()],
      );
      await tester.tap(find.text('50 images'));
      await settle(tester);
      expect(
          find.text("Payment didn't go through. Try again."), findsOneWidget);
    });

    testWidgets('each pack is one button, read with its price', (tester) async {
      await _open(tester, plan: PlanId.plus);
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('50 images')),
        matchesSemantics(
          label: '50 images, 35 EGP',
          isButton: true,
          hasTapAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('tap targets are at least 48 high', (tester) async {
      await _open(tester, plan: PlanId.plus);
      final box = tester.getSize(
        find.ancestor(
          of: find.text('50 images'),
          matching: find.byType(InkWell),
        ),
      );
      expect(box.height, greaterThanOrEqualTo(TcSizes.touchMin));
    });

    testWidgets('text at 200% does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, plan: PlanId.plus, size: const Size(320, 640));
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark mode uses the theme background', (tester) async {
      await _open(tester, plan: PlanId.plus, mode: ThemeMode.dark);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        TcColors.dark.bgCanvas,
      );
    });

    testWidgets('tablet: See plans button keeps the maximum width',
        (tester) async {
      await _open(tester, size: const Size(1024, 1366));
      expect(
        tester.getSize(find.byType(TcButton)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  });

  group('Top-up (Arabic)', () {
    testWidgets('shows the Arabic copy and digits', (tester) async {
      await _open(tester, plan: PlanId.plus, locale: const Locale('ar'));
      for (final text in [
        'شحن رصيد إضافي',
        '٥٠ صورة',
        '١٠٠ صورة',
        '١٥ دقيقة كلام',
        '٤٥ دقيقة كلام',
        '٣٥ ج',
        '٧٩ ج',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('Free user prompt', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      expect(
        find.text('الشحن متاح للمشتركين. اختار باقة الأول.'),
        findsOneWidget,
      );
      expect(find.text('شوف الباقات'), findsOneWidget);
    });
  });
}
