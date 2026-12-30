import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/checkout_parts.dart';
import 'package:tut_care/presention/checkout/views/checkout_view.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_parts.dart';
import 'package:tut_care/presention/subscription/views/plan_card.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

import '../../helpers/pump_app.dart';

/// The design's copy, per language (Pro, monthly).
class _Copy {
  const _Copy({
    required this.title,
    required this.plan,
    required this.planValue,
    required this.total,
    required this.totalValue,
    required this.renewal,
    required this.renewalValue,
    required this.choose,
    required this.visa,
    required this.visaSub,
    required this.fawry,
    required this.fawrySub,
    required this.note,
    required this.pay,
  });

  final String title;
  final String plan;
  final String planValue;
  final String total;
  final String totalValue;
  final String renewal;
  final String renewalValue;
  final String choose;
  final String visa;
  final String visaSub;
  final String fawry;
  final String fawrySub;
  final String note;
  final String pay;
}

const _en = _Copy(
  title: 'Checkout',
  plan: 'Plan',
  planValue: 'Pro, monthly',
  total: 'Total',
  totalValue: '349 EGP',
  renewal: 'Renewal',
  renewalValue: 'Auto-renews monthly on Visa',
  choose: 'Choose a payment method',
  visa: 'Visa',
  visaSub: 'Debit or credit card',
  fawry: 'Fawry',
  fawrySub: 'Pay with a code, renew manually each month',
  note: 'You can cancel within 24 hours of payment and get a full refund.',
  pay: 'Pay 349 EGP',
);

const _ar = _Copy(
  title: 'إتمام الاشتراك',
  plan: 'الباقة',
  planValue: 'برو، شهري',
  total: 'الإجمالي',
  totalValue: '٣٤٩ ج.م',
  renewal: 'التجديد',
  renewalValue: 'تلقائي كل شهر بالفيزا',
  choose: 'اختار طريقة الدفع',
  visa: 'فيزا',
  visaSub: 'كارت خصم أو ائتمان',
  fawry: 'فوري',
  fawrySub: 'تدفع بكود، والتجديد يدوي كل شهر',
  note: 'تقدر تلغي خلال ٢٤ ساعة من الدفع وترجعلك فلوسك.',
  pay: 'ادفع ٣٤٩ ج.م',
);

const _args = CheckoutArgs(plan: PlanId.pro, period: BillingPeriod.monthly);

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

PaymentMethodTile _tile(WidgetTester tester, String title) => tester
    .widget<PaymentMethodTile>(find.widgetWithText(PaymentMethodTile, title));

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final copy = locale.languageCode == 'ar' ? _ar : _en;
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Checkout (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the design copy in order', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in [
            copy.title,
            copy.plan,
            copy.planValue,
            copy.total,
            copy.totalValue,
            copy.renewal,
            copy.renewalValue,
            copy.choose,
            copy.visa,
            copy.visaSub,
            copy.fawry,
            copy.fawrySub,
            copy.note,
            copy.pay,
          ]) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          double top(String text) => tester.getTopLeft(find.text(text)).dy;
          final order = [
            copy.plan,
            copy.total,
            copy.renewal,
            copy.choose,
            copy.visa,
            copy.fawry,
            copy.note,
            copy.pay,
          ].map(top).toList();
          expect(order, orderedEquals([...order]..sort()));
        });

        testWidgets('Visa is selected to begin with', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_tile(tester, copy.visa).selected, isTrue);
          expect(_tile(tester, copy.fawry).selected, isFalse);
        });

        testWidgets('the screen uses the theme colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          final price = tester.widget<Text>(find.text(copy.totalValue));
          expect(price.style!.color, colors.textPrimary);
        });
      });
    }

    group('Checkout (${locale.languageCode})', () {
      testWidgets('tapping Fawry selects it and drops the Renewal line',
          (tester) async {
        await _open(tester, locale: locale);
        await tester.tap(find.text(copy.fawry));
        await tester.pump();
        expect(_tile(tester, copy.fawry).selected, isTrue);
        expect(_tile(tester, copy.visa).selected, isFalse);
        expect(find.text(copy.renewal), findsNothing);
        expect(find.text(copy.renewalValue), findsNothing);
        expect(find.text(copy.pay), findsOneWidget);
        await tester.tap(find.text(copy.visa));
        await tester.pump();
        expect(_tile(tester, copy.visa).selected, isTrue);
        expect(find.text(copy.renewalValue), findsOneWidget);
      });

      testWidgets('exactly one method is selected at a time', (tester) async {
        await _open(tester, locale: locale);
        for (final name in [copy.fawry, copy.visa, copy.visa, copy.fawry]) {
          await tester.tap(find.text(name));
          await tester.pump();
          final selected = tester
              .widgetList<PaymentMethodTile>(find.byType(PaymentMethodTile))
              .where((t) => t.selected);
          expect(selected.length, 1);
        }
      });

      testWidgets('the layout mirrors in Arabic', (tester) async {
        await _open(tester, locale: locale);
        final rtl = locale.languageCode == 'ar';
        final screen = tester.getRect(find.byType(Scaffold));
        final label = tester.getRect(find.text(copy.plan));
        final value = tester.getRect(find.text(copy.planValue));
        // The label is at the start edge, the value at the end edge.
        if (rtl) {
          expect(label.right, greaterThan(screen.center.dx));
          expect(value.left, lessThan(screen.center.dx));
        } else {
          expect(label.left, lessThan(screen.center.dx));
          expect(value.right, greaterThan(screen.center.dx));
        }
      });

      testWidgets(
          'semantics: title is a header, methods are radios, '
          'Pay is a button', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, locale: locale);
        expect(
          tester.getSemantics(find.text(copy.title)),
          matchesSemantics(
            label: copy.title,
            isHeader: true,
            textDirection: locale.languageCode == 'ar'
                ? ui.TextDirection.rtl
                : ui.TextDirection.ltr,
          ),
        );
        expect(
          find.bySemanticsLabel('${copy.plan}, ${copy.planValue}'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('${copy.total}, ${copy.totalValue}'),
          findsOneWidget,
        );
        for (final method in [
          '${copy.visa}, ${copy.visaSub}',
          '${copy.fawry}, ${copy.fawrySub}',
        ]) {
          final node = tester.getSemantics(find.bySemanticsLabel(method));
          final data = node.getSemanticsData();
          expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue,
              reason: method);
          expect(data.flagsCollection.isChecked, isNot(ui.CheckedState.none));
        }
        expect(
          tester
              .getSemantics(find.bySemanticsLabel(copy.pay))
              .getSemanticsData()
              .flagsCollection
              .isButton,
          isTrue,
        );
        handle.dispose();
      });

      testWidgets('every tap target is at least 48 high', (tester) async {
        await _open(tester, locale: locale);
        for (final finder in [
          find.byType(PaymentMethodTile).first,
          find.byType(PaymentMethodTile).last,
          find.byType(TcButton),
        ]) {
          expect(
            tester.getSize(finder).height,
            greaterThanOrEqualTo(TcSizes.touchMin),
          );
        }
      });

      testWidgets('the refund note has a clock icon', (tester) async {
        await _open(tester, locale: locale);
        expect(
          find.descendant(
            of: find.byType(CheckoutNote),
            matching: find.byType(TcIcon),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widget<TcIcon>(find.descendant(
                of: find.byType(CheckoutNote),
                matching: find.byType(TcIcon),
              ))
              .asset,
          AppIcons.clock,
        );
      });

      for (final scale in [1.5, 2.0]) {
        testWidgets('text at ${scale}x does not overflow', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          for (final size in const [Size(320, 640), Size(390, 844)]) {
            await _open(tester, locale: locale, size: size);
            expect(tester.takeException(), isNull);
            await tester.tap(find.text(copy.fawry));
            await tester.pump();
            expect(tester.takeException(), isNull);
          }
        });
      }

      testWidgets('on a tablet the content keeps its maximum width',
          (tester) async {
        await _open(tester, locale: locale, size: const Size(1024, 1366));
        final card = tester.getSize(find.byType(CheckoutSummaryCard));
        expect(card.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
        expect(
          tester.getSize(find.byType(TcButton)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
      });
    });
  }

  group('Checkout from other plans and periods', () {
    testWidgets('yearly Pro shows yearly words and the yearly price',
        (tester) async {
      await _open(
        tester,
        args:
            const CheckoutArgs(plan: PlanId.pro, period: BillingPeriod.yearly),
      );
      expect(find.text('Pro, yearly'), findsOneWidget);
      expect(find.text('3490 EGP'), findsOneWidget);
      expect(find.text('Auto-renews yearly on Visa'), findsOneWidget);
      expect(find.text('Pay 3490 EGP'), findsOneWidget);
    });

    testWidgets('weekly Basic in Arabic', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        args: const CheckoutArgs(
            plan: PlanId.basic, period: BillingPeriod.weekly),
      );
      expect(find.text('أساسي، أسبوعي'), findsOneWidget);
      expect(find.text('٢٩ ج.م'), findsOneWidget);
      expect(find.text('تلقائي كل أسبوع بالفيزا'), findsOneWidget);
    });

    testWidgets('a plan not sold on the period has no total and Pay is off',
        (tester) async {
      await _open(
        tester,
        args:
            const CheckoutArgs(plan: PlanId.pro, period: BillingPeriod.weekly),
      );
      expect(find.text('Total'), findsNothing);
      expect(tester.widget<TcButton>(find.byType(TcButton)).onPressed, isNull);
    });
  });

  group('Opening Checkout', () {
    testWidgets('a paid plan on Subscription opens Checkout with its period',
        (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      await tester.tap(find.text('Yearly'));
      await tester.pump();
      final button = find.descendant(
        of: find.ancestor(
            of: find.text('Pro'), matching: find.byType(PlanCard)),
        matching: find.byType(TcButton),
      );
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await settle(tester);
      expect(find.byType(CheckoutView), findsOneWidget);
      expect(find.text('Pro, yearly'), findsOneWidget);
      expect(find.text('3490 EGP'), findsOneWidget);
    });

    testWidgets('Back returns to Subscription', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.checkout, arguments: _args);
      await settle(tester);
      expect(find.byType(CheckoutView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
    });

    testWidgets('the Free plan does not open Checkout', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.subscription);
      await settle(tester);
      await tester.tap(find.text('Continue with Free'));
      await settle(tester);
      expect(find.byType(CheckoutView), findsNothing);
    });

    testWidgets('the route without a plan shows Subscription', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.checkout);
      await settle(tester);
      expect(find.byType(SubscriptionView), findsOneWidget);
    });
  });
}
