import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/cancel_subscription_sheet.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/checkout/views_model/subscribed_args.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';

import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

class _Words {
  const _Words({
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

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final w = locale.languageCode == 'ar' ? _ar : _en;
    group('Subscribed screen (${locale.languageCode})', () {
      Future<void> openSubscribed(
        WidgetTester tester, {
        bool restored = false,
        ThemeMode mode = ThemeMode.light,
        Size size = const Size(390, 844),
      }) async {
        setScreenSize(tester, size);
        await registerRepository(tester);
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

  group('A subscriber who opens it from the app', () {
    late FakeBillingService billing;

    Future<void> openManaged(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      ThemeMode mode = ThemeMode.light,
      Size size = const Size(390, 844),
      bool? renews,
    }) async {
      billing = FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
        ],
      )..renews = renews;
      await registerRepository(tester, plan: PlanId.pro, billing: billing);
      setScreenSize(tester, size);
      await pumpApp(
        tester,
        locale: locale,
        themeMode: mode,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(RouteNames.subscribed),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    for (final (locale, cancel, plans, start) in const [
      (
        Locale('en'),
        'Cancel subscription',
        'See plans',
        'Start using the app',
      ),
      (
        Locale('ar'),
        'إلغاء الاشتراك',
        'شوف الباقات',
        'ابدأ استخدام التطبيق',
      ),
    ]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
            'gets a back arrow, Cancel and See plans, not Start '
            '(${locale.languageCode}, ${mode.name})', (tester) async {
          await openManaged(tester, locale: locale, mode: mode);
          expect(find.byType(SubscribedView), findsOneWidget);
          expect(find.text(plans), findsOneWidget);
          expect(find.text(start), findsNothing);
          expect(
            tester.widget<TcButton>(find.widgetWithText(TcButton, cancel)),
            isA<TcButton>().having(
              (b) => b.variant,
              'outlined',
              TcButtonVariant.secondary,
            ),
          );
          for (final button in find.byType(TcButton).evaluate()) {
            expect(button.size!.height, greaterThanOrEqualTo(48));
          }
          await tester.tap(find.byType(IconButton));
          await settle(tester);
          expect(find.text('open'), findsOneWidget);
          expect(find.byType(SubscribedView), findsNothing);
        });
      }
    }

    testWidgets('See plans opens the plans', (tester) async {
      await openManaged(tester);
      await tester.tap(find.text('See plans'));
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
    });

    testWidgets('"No, keep my plan" closes the sheet and changes nothing',
        (tester) async {
      await openManaged(tester);
      await tester.tap(find.text('Cancel subscription'));
      await settle(tester);
      expect(find.text('Cancel your Pro subscription?'), findsOneWidget);
      expect(
        find.text(
          'Google Play will open so you can finish cancelling. Pro stays on '
          "until March 14, 2027, and you won't be charged again.",
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('No, keep my plan'));
      await settle(tester);
      expect(find.byType(CancelSubscriptionSheet), findsNothing);
      expect(billing.pagesOpened, isEmpty);
      expect(find.text('Next renewal'), findsOneWidget);
    });

    testWidgets(
        '"Yes" opens Google Play; back in the app the date becomes "Ends on" '
        'and there is nothing left to cancel', (tester) async {
      await openManaged(tester, renews: true);
      await tester.tap(find.text('Cancel subscription'));
      await settle(tester);
      await tester.tap(find.text('Yes, cancel subscription'));
      await settle(tester);
      expect(billing.pagesOpened, ['local.pro.monthly']);
      // Nothing changes until the store says it is cancelled.
      expect(find.text('Next renewal'), findsOneWidget);

      billing.renews = false;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(find.text('Ends on'), findsOneWidget);
      expect(find.text('Next renewal'), findsNothing);
      expect(find.text('March 14, 2027'), findsOneWidget);
      expect(find.text('Cancel subscription'), findsNothing);
      expect(find.text('See plans'), findsOneWidget);
      // Still active.
      expect(getIt<SubscriptionRepository>().currentPlan, PlanId.pro);
    });

    testWidgets('an already cancelled one opens as cancelled (Arabic)',
        (tester) async {
      await openManaged(tester, locale: const Locale('ar'), renews: false);
      expect(find.text('ينتهي يوم'), findsOneWidget);
      expect(find.text('إلغاء الاشتراك'), findsNothing);
    });

    testWidgets('fits at 200% text on a small screen, sheet included',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await openManaged(tester, locale: locale, size: const Size(320, 640));
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.text(
            locale.languageCode == 'ar'
                ? 'إلغاء الاشتراك'
                : 'Cancel subscription',
          ),
        );
        await settle(tester);
        expect(find.byType(CancelSubscriptionSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('a lower plan that starts later is said, not "all features on"',
      (tester) async {
    setScreenSize(tester, const Size(390, 844));
    await registerRepository(tester);
    await pumpApp(
      tester,
      home: SubscribedView(
        args: SubscribedArgs(
          ActiveSubscription(
            plan: PlanId.pro,
            period: BillingPeriod.monthly,
            priceEgp: 399,
            renewsOn: DateTime(2027, 3, 14),
            next: (PlanId.basic, BillingPeriod.monthly),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(find.text("You're subscribed to Pro"), findsOneWidget);
    expect(
      find.text(
        'You keep your current plan until March 14, 2027, then Basic, monthly '
        'starts. No refund.',
      ),
      findsOneWidget,
    );
    expect(find.text(_en.active), findsNothing);
  });

  testWidgets('without a subscription the route shows the plans',
      (tester) async {
    await registerRepository(tester);
    setScreenSize(tester, const Size(390, 844));
    await pumpApp(tester, initialRoute: RouteNames.subscribed);
    expect(find.byType(SubscriptionView), findsOneWidget);
  });
}
