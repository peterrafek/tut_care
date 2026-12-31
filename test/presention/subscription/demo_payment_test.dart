import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/local_subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/debug_billing_service.dart';
import 'package:tut_care/core/billing/demo_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/checkout/views/cancel_subscription_sheet.dart';
import 'package:tut_care/presention/checkout/views/checkout_parts.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_card_form.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_payment_sheet.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_store_parts.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';

import '../../helpers/pump_app.dart';

/// The whole flow as a debug build runs it: the pretend store, its sheet and
/// the local backend.
Future<void> _openPlans(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  await setUpServices(tester);
  getIt
    ..unregister<SubscriptionRepository>()
    ..registerSingleton<SubscriptionRepository>(
      SubscriptionRepository(
        DebugBillingService(
          askToPay: (id) => showDemoPaymentSheet(
            tester.element(find.byType(SubscriptionView)),
            id,
          ),
        ),
        LocalSubscriptionBackend(now: () => DateTime(2026, 12, 31)),
        useLocal: true,
      ),
    );
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    home: const SubscriptionView(),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Future<void> _get(WidgetTester tester, [PlanId plan = PlanId.pro]) => _tap(
      tester,
      find.descendant(
        of: find.byKey(ValueKey(plan)),
        matching: find.byType(TcButton),
      ),
    );

Future<void> _pay(WidgetTester tester, [String label = 'Subscribe']) async {
  await tester.tap(find.widgetWithText(TcButton, label));
  await tester.pump(DemoPaymentSheet.payTime);
  await settle(tester);
}

const _payment = {
  'en': [
    'Google Play',
    'Pro subscription',
    'Tut Care',
    'Starting today',
    '399 EGP / month',
    '+ tax',
    'Cancel anytime in Subscriptions on Google Play',
    'Visa •••• 4421',
    '+ Add new Visa',
    'Subscribe',
  ],
  'ar': [
    'Google Play',
    'اشتراك برو',
    'Tut Care',
    'يبدأ النهاردة',
    '٣٩٩ ج.م / شهريًا',
    '+ الضريبة',
    'تقدر تلغي في أي وقت من الاشتراكات في Google Play',
    'فيزا •••• ٤٤٢١',
    '+ إضافة فيزا جديدة',
    'اشترك',
  ],
};
const _charge = {
  'en': "You'll be charged 399 EGP + tax automatically every month until you "
      'cancel. Learn how to cancel',
  'ar': 'هيتم خصم ٣٩٩ ج.م + الضريبة تلقائيًا كل شهر لحد ما تلغي الاشتراك. '
      'اعرف إزاي تلغي',
};
const _card = {
  'en': [
    'Google Play',
    'Add new Visa',
    'Card number',
    '0000 0000 0000 0000',
    'Name on card',
    'As written on the card',
    'Expiry',
    'MM/YY',
    'CVV',
    '123',
    'Save card',
    'Cancel',
  ],
  'ar': [
    'Google Play',
    'إضافة فيزا جديدة',
    'رقم الكارت',
    '٠٠٠٠ ٠٠٠٠ ٠٠٠٠ ٠٠٠٠',
    'الاسم على الكارت',
    'زي ما هو مكتوب على الكارت',
    'تاريخ الانتهاء',
    'MM/YY',
    'CVV',
    '١٢٣',
    'حفظ الكارت',
    'إلغاء',
  ],
};

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });
  tearDown(() => DemoStore.simulateRelease = false);

  for (final lang in ['en', 'ar']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('payment and card steps show the design ($lang, $mode)', (
        tester,
      ) async {
        await _openPlans(tester, locale: Locale(lang), mode: mode);
        await _get(tester);
        final sheet = find.byType(DemoPaymentSheet);
        for (final text in _payment[lang]!) {
          expect(
            find.descendant(of: sheet, matching: find.text(text)),
            findsOneWidget,
            reason: text,
          );
        }
        expect(find.text(_charge[lang]!, findRichText: true), findsOneWidget);
        final colors = mode == ThemeMode.dark ? TcColors.dark : TcColors.light;
        Color surface() => tester
            .widget<Material>(
              find.descendant(of: sheet, matching: find.byType(Material)).first,
            )
            .color!;
        expect(surface(), colors.bgSurfaceRaised);

        await _tap(tester, find.byType(DemoAddCardButton));
        for (final text in _card[lang]!) {
          expect(
            find.descendant(of: sheet, matching: find.text(text)),
            findsOneWidget,
            reason: text,
          );
        }
        expect(surface(), colors.bgSurfaceRaised);
        // Mirrored: the back arrow is on the side the language starts.
        final arrow = tester.getCenter(find.byType(IconButton).last).dx;
        expect(arrow < 195, lang == 'en');
        // Every hint starts 16 inside its field, on that same side.
        for (final hint in [3, 5, 7, 9]) {
          final text = find.descendant(
            of: sheet,
            matching: find.text(_card[lang]![hint]),
          );
          final field = tester.getRect(
            find.ancestor(of: text, matching: find.byType(TextField)),
          );
          final glyphs = tester.renderObject<RenderParagraph>(
            find.descendant(of: text, matching: find.byType(RichText)),
          );
          final box = glyphs
              .getBoxesForSelection(
                TextSelection(
                  baseOffset: 0,
                  extentOffset: _card[lang]![hint].length,
                ),
              )
              .map((b) => b.toRect())
              .reduce((a, b) => a.expandToInclude(b))
              .shift(glyphs.localToGlobal(Offset.zero));
          expect(
            lang == 'en' ? box.left - field.left : field.right - box.right,
            closeTo(16, 4),
            reason: _card[lang]![hint],
          );
        }
      });
    }

    for (final scale in [1.5, 2.0]) {
      testWidgets('every step fits at ${scale}x text ($lang)', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _openPlans(
          tester,
          locale: Locale(lang),
          size: const Size(320, 640),
        );
        await _get(tester);
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byType(DemoAddCardButton));
        expect(find.byType(DemoCardForm), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('each plan and period has its own name and price', (
    tester,
  ) async {
    await _openPlans(tester);
    for (final (plan, period, title, price, every) in const [
      (PlanId.basic, 'Weekly', 'Basic subscription', '29 EGP / week', 'week'),
      (PlanId.plus, 'Yearly', 'Plus subscription', '2290 EGP / year', 'year'),
    ]) {
      await _tap(tester, find.text(period));
      await _get(tester, plan);
      final sheet = find.byType(DemoPaymentSheet);
      expect(
        find.descendant(of: sheet, matching: find.text(title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text(price)),
        findsOneWidget,
      );
      expect(
        find.textContaining('automatically every $every', findRichText: true),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(195, 60));
      await settle(tester);
      // The billing stream's cancel completes outside the test's fake clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  });

  group('flow', () {
    testWidgets(
      'plans, payment, add card, payment, Subscribed, home; and no way back '
      'to the payment',
      (tester) async {
        await _openPlans(tester);
        await _get(tester);
        expect(find.byType(DemoPaymentSheet), findsOneWidget);

        // Save, Cancel, the arrow and the system Back all return to the payment.
        for (final leave in <Future<void> Function()>[
          () => _tap(tester, find.text('Save card')),
          () => _tap(tester, find.text('Cancel')),
          () => _tap(tester, find.byType(IconButton).last),
          () async {
            await tester.binding.handlePopRoute();
            await settle(tester);
          },
        ]) {
          await _tap(tester, find.byType(DemoAddCardButton));
          expect(find.byType(DemoCardForm), findsOneWidget);
          await leave();
          expect(find.byType(DemoCardForm), findsNothing);
          expect(find.text('Pro subscription'), findsOneWidget);
          // The Visa stays the sample one.
          expect(find.text('Visa •••• 4421'), findsOneWidget);
        }

        await tester.tap(find.widgetWithText(TcButton, 'Subscribe'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(SubscribedView), findsNothing);
        // While paying, Back does not close the sheet.
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(DemoPaymentSheet), findsOneWidget);

        await tester.pump(DemoPaymentSheet.payTime);
        await settle(tester);
        expect(find.byType(DemoPaymentSheet), findsNothing);
        expect(find.byType(SubscribedView), findsOneWidget);
        expect(find.text('Pro, monthly'), findsOneWidget);
        expect(find.text('399 EGP / month'), findsOneWidget);
        expect(find.text('January 31, 2027'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(find.byType(SubscribedView), findsOneWidget);

        await _tap(tester, find.text('Start using the app'));
        expect(find.byType(HomeView), findsOneWidget);
        expect(
          tester.state<NavigatorState>(find.byType(Navigator).first).canPop(),
          isFalse,
        );
      },
    );

    testWidgets('closing the sheet returns to the plans, with no message', (
      tester,
    ) async {
      await _openPlans(tester);
      await _get(tester);
      await tester.tapAt(const Offset(195, 60));
      await settle(tester);
      expect(find.byType(DemoPaymentSheet), findsNothing);
      expect(find.byType(SubscriptionView), findsOneWidget);
      expect(find.byType(CheckoutNotice), findsNothing);
      expect(getIt<SubscriptionRepository>().currentPlan, PlanId.free);
    });

    testWidgets(
      'cancel: keep the plan, then really cancel in the pretend store',
      (tester) async {
        await _openPlans(tester);
        await _get(tester);
        await _pay(tester);
        final navigator = tester.state<NavigatorState>(
          find.byType(Navigator).first,
        );
        navigator.pushNamed('/subscribedView');
        await settle(tester);

        await _tap(tester, find.text('Cancel subscription'));
        await _tap(tester, find.text('No, keep my plan'));
        expect(find.byType(CancelSubscriptionSheet), findsNothing);
        expect(find.text('Next renewal').hitTestable(), findsOneWidget);

        await _tap(tester, find.text('Cancel subscription'));
        await _tap(tester, find.text('Yes, cancel subscription'));
        expect(find.text('Ends on'), findsOneWidget);
        expect(find.text('Cancel subscription'), findsNothing);
        expect(find.text('January 31, 2027').hitTestable(), findsOneWidget);
      },
    );
  });

  group('accessibility', () {
    testWidgets('a sheet moves the screen reader to its title', (tester) async {
      final focused = <int>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
        Object? message,
      ) async {
        if (message case {'type': 'focus', 'nodeId': final int id}) {
          focused.add(id);
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
      );
      final handle = tester.ensureSemantics();
      await _openPlans(tester);
      Future<void> expectFocusOn(String title) async {
        final node = tester.getSemantics(find.text(title));
        expect(focused.last, node.id, reason: title);
        expect(node, matchesSemantics(label: title, isHeader: true));
      }

      await _get(tester);
      await expectFocusOn('Pro subscription');
      await _tap(tester, find.byType(DemoAddCardButton));
      await expectFocusOn('Add new Visa');
      await _tap(tester, find.text('Cancel'));
      await expectFocusOn('Pro subscription');
      await _pay(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed('/subscribedView');
      await settle(tester);
      await _tap(tester, find.text('Cancel subscription'));
      await expectFocusOn('Cancel your Pro subscription?');
      handle.dispose();
    });

    testWidgets('labels and tap targets', (tester) async {
      final handle = tester.ensureSemantics();
      await _openPlans(tester);
      await _get(tester);
      expect(
        tester.getSemantics(find.byType(DemoAddCardButton)),
        matchesSemantics(
          label: 'Add new Visa',
          isButton: true,
          hasTapAction: true,
        ),
      );
      final link = find.bySemanticsLabel(RegExp('Learn how to cancel'));
      expect(
        tester.getSemantics(link).getSemanticsData().flagsCollection.isLink,
        isTrue,
      );
      expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await _tap(tester, find.byType(DemoAddCardButton));
      for (final label in ['Card number', 'Name on card', 'Expiry', 'CVV']) {
        expect(find.bySemanticsLabel(RegExp('^$label')), findsOneWidget);
      }
      expect(find.bySemanticsLabel('Back'), findsWidgets);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('on a tablet the sheet keeps its maximum width', (
      tester,
    ) async {
      await _openPlans(tester, size: const Size(1024, 1366));
      await _get(tester);
      expect(
        tester.getSize(find.byType(DemoPaymentSheet)).width,
        TcSizes.contentMaxWidth,
      );
    });
  });

  testWidgets('nothing typed on the card form can be read, kept or learned', (
    tester,
  ) async {
    await _openPlans(tester);
    await _get(tester);
    await _tap(tester, find.byType(DemoAddCardButton));
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields, hasLength(4));
    for (final field in fields) {
      expect(field.controller, isNull);
      expect(field.onChanged, isNull);
      expect(field.onSubmitted, isNull);
      expect(field.autofillHints, isNull);
      expect(field.enableSuggestions, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.restorationId, isNull);
    }
    await tester.enterText(find.byType(TextField).first, '4242424242424242');
    expect(find.text('4242 4242 4242 4242'), findsOneWidget);
    await _tap(tester, find.text('Save card'));
    await _tap(tester, find.byType(DemoAddCardButton));
    expect(find.textContaining('4242'), findsNothing);
  });

  group('a release build', () {
    setUp(() => DemoStore.simulateRelease = true);

    test('can not create the pretend store', () {
      expect(
        () => DebugBillingService(askToPay: (_) async => true),
        throwsUnsupportedError,
      );
    });

    testWidgets('can not open the demo payment or card form', (tester) async {
      await pumpApp(tester, home: const Scaffold(body: Text('screen')));
      await expectLater(
        showDemoPaymentSheet(
          tester.element(find.text('screen')),
          'local.pro.monthly',
        ),
        throwsUnsupportedError,
      );
      await settle(tester);
      expect(find.byType(DemoPaymentSheet), findsNothing);

      // Even placed on a screen directly, they draw nothing.
      await pumpApp(
        tester,
        home: Column(
          children: [
            DemoPaymentSheet(
              plan: SubscriptionCatalogue.plans.last,
              period: BillingPeriod.monthly,
              priceEgp: 399,
            ),
            DemoCardForm(onDone: () {}),
          ],
        ),
      );
      expect(find.byType(Text), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    test('is wired to Google Play, and only the debug store uses the demo', () {
      // The choice is a constant, so a release build doesn't contain the demo.
      final di = File('lib/core/di/di.config.dart').readAsStringSync();
      expect(
        di,
        contains(
          "const bool _kUseRealBilling =\n    kReleaseMode ||".replaceAll(
            '\n',
            di.contains('\r\n') ? '\r\n' : '\n',
          ),
        ),
      );
      final users = [
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              !file.path.contains('demo_store') &&
              file.readAsStringSync().contains('demo_store/'))
            file.path.replaceAll(r'\', '/'),
      ];
      expect(users, ['lib/core/di/di.config.dart']);
    });
  });
}
