import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/checkout_view.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/presention/checkout/views_model/subscribed_args.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

const _args = CheckoutArgs(
  plan: PlanId.pro,
  period: BillingPeriod.monthly,
  priceEgp: 399,
  change: SubscriptionChange.upgrade,
);

class _Words {
  const _Words({
    required this.confirming,
    required this.pending,
    required this.failed,
    required this.restored,
    required this.title,
    required this.plan,
    required this.next,
    required this.start,
    required this.active,
    required this.amount,
    required this.manage,
    required this.price,
    required this.date,
  });

  final String confirming;
  final String pending;
  final String failed;
  final String restored;
  final String title;
  final String plan;
  final String next;
  final String start;
  final String active;
  final String amount;
  final String manage;
  final String price;
  final String date;
}

const _en = _Words(
  confirming: 'Confirming your subscription, one moment',
  pending:
      "Your payment is pending. We'll activate your plan once it's confirmed.",
  failed: "Payment didn't go through. Try again.",
  restored: 'Your subscription is restored',
  title: "You're subscribed to Pro",
  plan: 'Pro, monthly',
  next: 'Next renewal',
  start: 'Start using the app',
  active: 'Your subscription is active and all plan features are on.',
  amount: 'Amount',
  manage: 'You can manage or cancel anytime in Subscriptions on Google Play.',
  price: '399 EGP / month',
  date: 'March 14, 2027',
);

const _ar = _Words(
  confirming: 'بنأكد اشتراكك، استنى لحظة',
  pending: 'الدفع لسه معلق. هنفعّل باقتك أول ما يتأكد.',
  failed: 'الدفع ماتمش. جرب تاني.',
  restored: 'رجعنا اشتراكك',
  title: 'اشتركت في برو',
  plan: 'برو، شهري',
  next: 'التجديد الجاي',
  start: 'ابدأ استخدام التطبيق',
  active: 'اشتراكك شغال وكل مميزات الباقة متاحة دلوقتي.',
  amount: 'المبلغ',
  manage: 'تقدر تدير اشتراكك أو تلغيه في أي وقت من الاشتراكات في Google Play.',
  price: '٣٩٩ ج.م / شهريًا',
  date: '١٤ مارس ٢٠٢٧',
);

List<BillingEvent> _bought(String id, {bool restored = false}) => [
      BillingPurchased(
        PurchaseReceipt(productId: id, token: 't', restored: restored),
      ),
    ];

Future<void> _open(
  WidgetTester tester, {
  required FakeBillingService billing,
  FakeSubscriptionBackend? backend,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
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
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    home: const CheckoutView(args: _args),
  );
  await settle(tester);
}

Future<void> _tapSubscribe(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(TcButton, label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final w = locale.languageCode == 'ar' ? _ar : _en;
    final subscribe = locale.languageCode == 'ar' ? 'اشترك' : 'Subscribe';

    group('Purchase from the upgrade screen (${locale.languageCode})', () {
      testWidgets('closing the Google Play sheet says nothing', (tester) async {
        final billing = FakeBillingService(
          onBuy: (_) => [const BillingCancelled()],
        );
        await _open(tester, billing: billing, locale: locale);
        await _tapSubscribe(tester, subscribe);
        await settle(tester);
        for (final text in [w.confirming, w.pending, w.failed]) {
          expect(find.text(text), findsNothing);
        }
        expect(find.byType(CheckoutView), findsOneWidget);
        expect(billing.bought, hasLength(1));
        // The button works again.
        expect(
          tester.widget<TcButton>(find.byType(TcButton)).loading,
          isFalse,
        );
      });

      testWidgets(
          'shows "confirming" while the backend checks, then opens '
          'the subscribed screen', (tester) async {
        final gate = Completer<void>();
        await _open(
          tester,
          billing: FakeBillingService(onBuy: _bought),
          backend: FakeSubscriptionBackend(gate: gate),
          locale: locale,
        );
        await _tapSubscribe(tester, subscribe);
        expect(find.text(w.confirming), findsOneWidget);
        expect(tester.widget<TcButton>(find.byType(TcButton)).loading, isTrue);

        gate.complete();
        await settle(tester);
        expect(find.byType(SubscribedView), findsOneWidget);
        expect(find.byType(CheckoutView), findsNothing);
        expect(find.text(w.title), findsOneWidget);
      });

      testWidgets('a refused purchase shows the failure and stays here',
          (tester) async {
        await _open(
          tester,
          billing: FakeBillingService(onBuy: _bought),
          backend: FakeSubscriptionBackend(fail: true),
          locale: locale,
        );
        await _tapSubscribe(tester, subscribe);
        await settle(tester);
        expect(find.text(w.failed), findsOneWidget);
        expect(find.byType(SubscribedView), findsNothing);
      });

      testWidgets('a pending payment shows the pending message',
          (tester) async {
        await _open(
          tester,
          billing: FakeBillingService(onBuy: (_) => [const BillingPending()]),
          locale: locale,
        );
        await _tapSubscribe(tester, subscribe);
        await settle(tester);
        expect(find.text(w.pending), findsOneWidget);
        expect(find.byType(SubscribedView), findsNothing);
      });

      testWidgets('a store error shows the failure', (tester) async {
        await _open(
          tester,
          billing: FakeBillingService(onBuy: (_) => [const BillingError()]),
          locale: locale,
        );
        await _tapSubscribe(tester, subscribe);
        await settle(tester);
        expect(find.text(w.failed), findsOneWidget);
      });

      testWidgets('messages are live regions a screen reader announces',
          (tester) async {
        await _open(
          tester,
          billing: FakeBillingService(onBuy: (_) => [const BillingError()]),
          locale: locale,
        );
        await _tapSubscribe(tester, subscribe);
        await settle(tester);
        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(find.text(w.failed)),
          matchesSemantics(label: w.failed, isLiveRegion: true),
        );
        handle.dispose();
      });
    });

    group('Subscribed screen (${locale.languageCode})', () {
      Future<void> openSubscribed(
        WidgetTester tester, {
        bool restored = false,
        ThemeMode mode = ThemeMode.light,
        Size size = const Size(390, 844),
      }) async {
        setScreenSize(tester, size);
        await pumpApp(
          tester,
          locale: locale,
          themeMode: mode,
          home: SubscribedView(
            args: SubscribedArgs(
              ActiveSubscription(
                plan: PlanId.pro,
                period: BillingPeriod.monthly,
                priceEgp: 399,
                renewsOn: DateTime(2027, 3, 14),
              ),
              restored: restored,
            ),
          ),
        );
        await settle(tester);
      }

      testWidgets(
          'shows the design\'s text, with the backend\'s price and '
          'renewal date, and no back button', (tester) async {
        await openSubscribed(tester);
        for (final text in [
          locale.languageCode == 'ar' ? 'الاشتراك' : 'Subscription',
          w.title,
          w.active,
          w.plan,
          w.amount,
          w.price,
          w.next,
          w.date,
          w.manage,
          w.start,
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        expect(find.byType(IconButton), findsNothing);
      });

      testWidgets('has no payment method row', (tester) async {
        await openSubscribed(tester);
        for (final gone in [
          'Payment method', 'Visa', 'طريقة الدفع', 'فيزا', //
        ]) {
          expect(find.textContaining(gone), findsNothing, reason: gone);
        }
      });

      testWidgets('reads top to bottom in the design\'s order', (tester) async {
        await openSubscribed(tester);
        double top(String text) => tester.getTopLeft(find.text(text).first).dy;
        final order = [
          w.title,
          w.active,
          w.plan,
          w.amount,
          w.next,
          w.manage,
          w.start,
        ].map(top).toList();
        expect(order, orderedEquals([...order]..sort()));
      });

      testWidgets('the title is a header and a live region', (tester) async {
        await openSubscribed(tester);
        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(find.text(w.title)),
          matchesSemantics(
            label: w.title,
            isHeader: true,
            isLiveRegion: true,
          ),
        );
        handle.dispose();
      });

      testWidgets('says "restored" when the purchase came back',
          (tester) async {
        await openSubscribed(tester, restored: true);
        expect(find.text(w.restored), findsOneWidget);
        expect(find.text(w.active), findsNothing);
        await openSubscribed(tester);
        expect(find.text(w.restored), findsNothing);
      });

      testWidgets('the button is at least 48 high and uses theme colours',
          (tester) async {
        await openSubscribed(tester, mode: ThemeMode.dark);
        expect(
          tester.getSize(find.byType(TcButton)).height,
          greaterThanOrEqualTo(TcSizes.touchMin),
        );
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          TcColors.dark.bgCanvas,
        );
      });

      for (final scale in [1.5, 2.0]) {
        testWidgets('text at ${scale}x does not overflow', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          for (final size in const [Size(320, 640), Size(390, 844)]) {
            await openSubscribed(tester, size: size);
            expect(tester.takeException(), isNull);
          }
        });
      }

      testWidgets('on a tablet the content keeps its maximum width',
          (tester) async {
        await openSubscribed(tester, size: const Size(1024, 1366));
        expect(
          tester.getSize(find.byType(SubscribedDetails)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
        expect(
          tester.getSize(find.byType(TcButton)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
      });

      testWidgets('the layout mirrors in Arabic', (tester) async {
        await openSubscribed(tester);
        // Margin 22, border 1, padding 18: label at the start edge, value at
        // the end edge.
        final label = tester.getRect(find.text(w.next));
        final value = tester.getRect(find.text(w.date));
        final english = locale.languageCode == 'en';
        expect(english ? label.left : value.left, closeTo(40, 1.5));
        expect(english ? value.right : label.right, closeTo(350, 1.5));
      });
    });
  }
}
