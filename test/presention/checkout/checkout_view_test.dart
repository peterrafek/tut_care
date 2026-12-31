import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/l10n/tc_digits.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/checkout_parts.dart';
import 'package:tut_care/presention/checkout/views/checkout_view.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/presention/subscription/views/plan_card.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

/// The upgrade screen's copy, per language.
class _Copy {
  const _Copy({
    required this.title,
    required this.plan,
    required this.period,
    required this.price,
    required this.renewal,
    required this.subscribe,
    required this.offer,
    required this.planName,
    required this.periodName,
    required this.priceValue,
  });

  final String title;
  final String plan;
  final String period;
  final String price;
  final String renewal;
  final String subscribe;

  /// What a screen reader says for the button (Pro, monthly).
  final String offer;
  final String planName;
  final String periodName;
  final String priceValue;
}

const _en = _Copy(
  title: 'Upgrade to Pro',
  plan: 'Plan',
  period: 'Billing period',
  price: 'Price',
  renewal: 'Renewal date',
  subscribe: 'Subscribe',
  offer: 'Get Pro · 399 EGP / month',
  planName: 'Pro',
  periodName: 'Monthly',
  priceValue: '399 EGP / month',
);

const _ar = _Copy(
  title: 'الترقية إلى برو',
  plan: 'الباقة',
  period: 'فترة الاشتراك',
  price: 'السعر',
  renewal: 'تاريخ التجديد',
  subscribe: 'اشترك',
  offer: 'اشترك في برو، ٣٩٩ جنيه في الشهر',
  planName: 'برو',
  periodName: 'شهري',
  priceValue: '٣٩٩ ج.م / شهريًا',
);

const _args = CheckoutArgs(
  plan: PlanId.pro,
  period: BillingPeriod.monthly,
  priceEgp: 399,
  change: SubscriptionChange.upgrade,
);

/// The renewal date the screen shows for [period] bought today.
String _date(BillingPeriod period, Locale locale) {
  final text = DateFormat.yMMMMd(locale.toString()).format(
    SubscriptionRepository.renewalDate(period, DateTime.now()),
  );
  return TcDigits.localize(text, isArabic: locale.languageCode == 'ar');
}

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  CheckoutArgs args = _args,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    home: CheckoutView(args: args),
  );
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final copy = locale.languageCode == 'ar' ? _ar : _en;
    final rtl = locale.languageCode == 'ar';

    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Plan change (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows plan, period, price and renewal date in order',
            (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final date = _date(BillingPeriod.monthly, locale);
          for (final text in [
            copy.title,
            copy.plan,
            copy.planName,
            copy.period,
            copy.periodName,
            copy.price,
            copy.priceValue,
            copy.renewal,
            date,
            copy.subscribe,
          ]) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          double top(String text) => tester.getTopLeft(find.text(text)).dy;
          final order = [copy.plan, copy.period, copy.price, copy.renewal]
              .map(top)
              .toList();
          expect(order, orderedEquals([...order]..sort()));
        });

        testWidgets('uses the theme colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          expect(
            tester.widget<Text>(find.text(copy.planName)).style!.color,
            colors.textPrimary,
          );
        });
      });
    }

    group('Plan change (${locale.languageCode})', () {
      testWidgets('has no payment method, no card and no refund text',
          (tester) async {
        await _open(tester, locale: locale);
        for (final gone in [
          'Visa', 'Fawry', 'Choose a payment method', 'refund', 'Auto-renews',
          'فيزا', 'فوري', 'اختار طريقة الدفع', 'ترجعلك', 'تلقائي', //
        ]) {
          expect(find.textContaining(gone), findsNothing, reason: gone);
        }
      });

      testWidgets('the label is at the start edge and the value at the end',
          (tester) async {
        await _open(tester, locale: locale);
        final screen = tester.getRect(find.byType(Scaffold));
        final label = tester.getRect(find.text(copy.plan));
        final value = tester.getRect(find.text(copy.planName));
        if (rtl) {
          expect(label.right, greaterThan(screen.center.dx));
          expect(value.left, lessThan(screen.center.dx));
        } else {
          expect(label.left, lessThan(screen.center.dx));
          expect(value.right, greaterThan(screen.center.dx));
        }
      });

      testWidgets('semantics: a header, one line per row, a full button label',
          (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, locale: locale);
        expect(
          tester.getSemantics(find.text(copy.title)),
          matchesSemantics(
            label: copy.title,
            isHeader: true,
            textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          ),
        );
        for (final row in [
          '${copy.plan}, ${copy.planName}',
          '${copy.period}, ${copy.periodName}',
          '${copy.price}, ${copy.priceValue}',
          '${copy.renewal}, ${_date(BillingPeriod.monthly, locale)}',
        ]) {
          expect(find.bySemanticsLabel(row), findsOneWidget, reason: row);
        }
        final button = tester.getSemantics(find.bySemanticsLabel(copy.offer));
        expect(button.getSemanticsData().flagsCollection.isButton, isTrue);
        handle.dispose();
      });

      testWidgets('the button is at least 48 high', (tester) async {
        await _open(tester, locale: locale);
        expect(
          tester.getSize(find.byType(TcButton)).height,
          greaterThanOrEqualTo(TcSizes.touchMin),
        );
      });

      for (final scale in [1.5, 2.0]) {
        testWidgets('text at ${scale}x does not overflow', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          for (final size in const [Size(320, 640), Size(390, 844)]) {
            await _open(tester, locale: locale, size: size);
            expect(tester.takeException(), isNull);
          }
        });
      }

      testWidgets('on a tablet the content keeps its maximum width',
          (tester) async {
        await _open(tester, locale: locale, size: const Size(1024, 1366));
        expect(
          tester.getSize(find.byType(CheckoutSummaryCard)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
        expect(
          tester.getSize(find.byType(TcButton)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
      });
    });
  }

  group('Other plans and periods', () {
    testWidgets('yearly Pro', (tester) async {
      await _open(
        tester,
        args: const CheckoutArgs(
          plan: PlanId.pro,
          period: BillingPeriod.yearly,
          priceEgp: 3990,
          change: SubscriptionChange.upgrade,
        ),
      );
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('3990 EGP / year'), findsOneWidget);
      expect(find.text(_date(BillingPeriod.yearly, const Locale('en'))),
          findsOneWidget);
    });

    testWidgets('weekly Basic in Arabic', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        args: const CheckoutArgs(
          plan: PlanId.basic,
          period: BillingPeriod.weekly,
          priceEgp: 29,
          change: SubscriptionChange.downgrade,
        ),
      );
      expect(find.text('أساسي'), findsOneWidget);
      expect(find.text('أسبوعي'), findsOneWidget);
      expect(find.text('٢٩ ج.م / أسبوعيًا'), findsOneWidget);
    });

    testWidgets('shows the price it was given, not the catalogue price',
        (tester) async {
      await _open(
        tester,
        args: const CheckoutArgs(
          plan: PlanId.plus,
          period: BillingPeriod.monthly,
          priceEgp: 250,
          change: SubscriptionChange.upgrade,
        ),
      );
      expect(find.text('250 EGP / month'), findsOneWidget);
    });
  });

  group('Opening it', () {
    testWidgets(
        'a subscriber picking another plan opens it with its period '
        'and price', (tester) async {
      await registerRepository(tester, plan: PlanId.basic);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      await tester.tap(find.text('Yearly'));
      await tester.pump();
      final button = find.descendant(
        of: find.ancestor(
          of: find.text('Pro'),
          matching: find.byType(PlanCard),
        ),
        matching: find.byType(TcButton),
      );
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await settle(tester);
      expect(find.byType(CheckoutView), findsOneWidget);
      expect(find.text('3990 EGP / year'), findsOneWidget);
      expect(find.text('Yearly'), findsOneWidget);
    });

    testWidgets('Back returns to the plans', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.checkout, arguments: _args);
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
    });

    testWidgets('the Free plan does not open it', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      await tester.tap(find.text('Continue with Free'));
      await settle(tester);
      expect(find.byType(CheckoutView), findsNothing);
    });

    testWidgets('the route without a plan shows the plans', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.checkout);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
    });
  });
}
