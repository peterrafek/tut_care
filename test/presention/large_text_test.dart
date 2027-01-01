import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_models.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/usage.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/presention/checkout/views/cancel_subscription_sheet.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/checkout/views_model/subscribed_args.dart';
import 'package:tut_care/presention/payment/add_card/views/add_card_sheet.dart';
import 'package:tut_care/presention/payment/payment_data/payment_models.dart';
import 'package:tut_care/presention/payment/remove_card/views/remove_card_sheet.dart';
import 'package:tut_care/presention/request/request_person/views/request_map.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_cards.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_card_form.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_payment_sheet.dart';
import 'package:tut_care/presention/subscription/views/limit_notice.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';
import 'package:tut_care/presention/update_required/views/update_required_view.dart';

import '../helpers/pump_app.dart';
import '../helpers/whole_words.dart';

/// The screen [route], or [home], with the "Text & button size" setting turned up.
Future<TestHarness> _open(
  WidgetTester tester,
  String route, {
  Widget? home,
  required Locale locale,
  required double width,
  required double uiScale,
  bool boldText = false,
}) async {
  final harness = await setUpServices(
    tester,
    storedValues: {'uiScale': uiScale, 'boldText': boldText},
  );
  setScreenSize(tester, Size(width, 640));
  final cubit = AppPreferencesCubit(
    SharedPreferencesHelper(harness.preferences),
  );
  addTearDown(cubit.close);
  await pumpApp(
    tester,
    locale: locale,
    initialRoute: route,
    home: home,
    wrap: (child) => BlocProvider<AppPreferencesCubit>.value(
      value: cubit,
      child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
        builder: (context, preferences) =>
            TcAccessibilityScope(preferences: preferences, child: child),
      ),
    ),
  );
  return harness;
}

/// Screens that once broke a word at 100% on a phone 320 wide.
const _wholeAt100 = [
  RouteNames.requestPerson,
  RouteNames.profile,
  RouteNames.notificationSettings,
  RouteNames.privacy,
  RouteNames.tripMap,
];

/// Screens, sheets and messages that aren't opened by a route alone.
List<Widget> _withoutRoute() => [
      VerificationCodeView(
        args: VerificationArgs(
          phone: '+201012345678',
          challenge: const OtpChallenge(expiresIn: 300, resendAfter: 60),
          sentAt: DateTime.now(),
          language: 'en',
        ),
      ),
      DemoPaymentSheet(
        plan: SubscriptionCatalogue.plans[1],
        period: BillingPeriod.monthly,
        priceEgp: 109,
      ),
      DemoCardForm(onDone: () {}),
      const CancelSubscriptionSheet(
        planName: 'Basic',
        endDate: 'December 30, 2027',
      ),
      for (final manage in [false, true])
        SubscribedView(
          args: SubscribedArgs(
            ActiveSubscription(
              plan: PlanId.plus,
              period: BillingPeriod.yearly,
              priceEgp: 2290,
              renewsOn: DateTime(2027, 12, 30),
            ),
            manage: manage,
          ),
        ),
      const UpdateRequiredView(),
      const AddCardSheet(),
      const RemoveCardSheet(card: SavedCard(id: '1', last4: '4421')),
      for (final kind in LimitKind.values)
        Scaffold(
          body: LimitNotice(
            limit: LimitReached(kind: kind, renewsOn: DateTime(2027, 12, 30)),
            onSeePlans: () {},
          ),
        ),
      for (final problem in [false, true])
        Builder(
          builder: (context) => TcDialog(
            title: (problem
                    ? LocaleKeys.endTripProblemTitle
                    : LocaleKeys.endTripConfirmTitle)
                .tr(),
            message: (problem
                    ? LocaleKeys.endTripProblemBody
                    : LocaleKeys.endTripConfirmBody)
                .tr(),
            primaryLabel: (problem
                    ? LocaleKeys.endTripProblemPrimary
                    : LocaleKeys.endTripConfirmPrimary)
                .tr(),
            onPrimary: () {},
            secondaryLabel: (problem
                    ? LocaleKeys.endTripProblemSecondary
                    : LocaleKeys.endTripConfirmSecondary)
                .tr(),
            onSecondary: () {},
          ),
        ),
    ];

/// Every screen keeps its words whole at any text size.
const _wholeAtAnySize = [
  RouteNames.welcome,
  RouteNames.role,
  RouteNames.phone,
  RouteNames.yourName,
  RouteNames.locationPermission,
  RouteNames.requestPerson,
  RouteNames.counteroffer,
  RouteNames.yourRequest,
  RouteNames.noOneAvailable,
  RouteNames.requestCancelled,
  RouteNames.bookingCancelled,
  RouteNames.offline,
  RouteNames.accountUnavailable,
  RouteNames.reportSheet,
  RouteNames.paymentFailed,
  RouteNames.assistantProfile,
  RouteNames.bookingStatus,
  RouteNames.notifications,
  RouteNames.serviceComplete,
  RouteNames.followUp,
  RouteNames.home,
  RouteNames.smartScan,
  RouteNames.cameraPermission,
  RouteNames.cameraOff,
  RouteNames.liveAssist,
  RouteNames.shareScreen,
  RouteNames.profile,
  RouteNames.editProfile,
  RouteNames.accessibility,
  RouteNames.notificationSettings,
  RouteNames.appearance,
  RouteNames.privacy,
  RouteNames.deleteAccount,
  RouteNames.accountDeleted,
  RouteNames.language,
  RouteNames.helpSupport,
  RouteNames.logOut,
  RouteNames.servicesCard,
  RouteNames.aiSettings,
  RouteNames.bookings,
  RouteNames.tripMap,
  RouteNames.toPickup,
  RouteNames.inTrip,
  RouteNames.subscription,
  RouteNames.payment,
  RouteNames.paymentDone,
  RouteNames.login,
  RouteNames.terms,
];

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final route in _wholeAtAnySize) {
      testWidgets('$locale $route: whole words and no overflow at any size', (
        tester,
      ) async {
        for (final width in [320.0, 360.0, 390.0]) {
          for (final percent in [110, 130, 150, 170, 200]) {
            await _open(
              tester,
              route,
              locale: locale,
              width: width,
              uiScale: percent / 100,
            );
            final reason = '$percent% on $width';
            expect(tester.takeException(), isNull, reason: reason);
            expect(brokenTexts(tester), isEmpty, reason: reason);
          }
        }
      });

      testWidgets('$locale $route: also in bold', (tester) async {
        await _open(
          tester,
          route,
          locale: locale,
          width: 320,
          uiScale: 2,
          boldText: true,
        );
        expect(tester.takeException(), isNull);
        expect(brokenTexts(tester), isEmpty);
      });
    }

    testWidgets('$locale: sheets, dialogs and messages at any size', (
      tester,
    ) async {
      for (final width in [320.0, 390.0]) {
        for (final uiScale in [1.3, 1.6, 2.0]) {
          for (final (i, screen) in _withoutRoute().indexed) {
            await _open(
              tester,
              RouteNames.home,
              home: screen,
              locale: locale,
              width: width,
              uiScale: uiScale,
            );
            final reason = '$i ${screen.runtimeType}, $uiScale on $width';
            expect(tester.takeException(), isNull, reason: reason);
            expect(brokenTexts(tester), isEmpty, reason: reason);
          }
        }
      }
    });

    testWidgets('$locale: whole words at 100% on the smallest phone', (
      tester,
    ) async {
      for (final route in _wholeAt100) {
        await _open(tester, route, locale: locale, width: 320, uiScale: 1);
        expect(tester.takeException(), isNull, reason: route);
        expect(brokenTexts(tester), isEmpty, reason: route);
      }
    });

    testWidgets('$locale: Request a Person while it listens and searches', (
      tester,
    ) async {
      await _open(
        tester,
        RouteNames.requestPerson,
        locale: locale,
        width: 320,
        uiScale: 2,
      );
      final speak = find.descendant(
        of: find.byType(RequestDescriptionCard),
        matching: find.byType(TcButton),
      );
      await tester.ensureVisible(speak);
      await tester.tap(speak);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(brokenTexts(tester), isEmpty);

      final locate = find.descendant(
        of: find.byType(RequestWhereCard),
        matching: find.byType(TcButton),
      );
      await tester.ensureVisible(locate);
      await tester.tap(locate);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(brokenTexts(tester), isEmpty);
    });
  }

  testWidgets('the price stays on one line, inside its card', (tester) async {
    await _open(
      tester,
      RouteNames.requestPerson,
      locale: const Locale('en'),
      width: 320,
      uiScale: 2,
    );
    final card = tester.getRect(find.byType(RequestPriceCard));
    final price = tester.getRect(
      find.descendant(
        of: find.byType(RequestPriceCard),
        matching: find.text('80 EGP'),
      ),
    );
    expect(price.height, lessThanOrEqualTo(80));
    expect(card.contains(price.topLeft), isTrue);
    expect(card.contains(price.bottomRight), isTrue);

    // The buttons are under it, whole, and still big enough to tap.
    for (final label in ['Decrease offer', 'Increase offer']) {
      final button = tester.getRect(find.bySemanticsLabel(label));
      expect(button.top, greaterThanOrEqualTo(price.bottom), reason: label);
      expect(button.shortestSide, greaterThanOrEqualTo(48), reason: label);
      expect(card.contains(button.topLeft), isTrue, reason: label);
      expect(card.contains(button.bottomRight), isTrue, reason: label);
    }
  });

  testWidgets('the map shows the whole PICKUP card', (tester) async {
    await _open(
      tester,
      RouteNames.requestPerson,
      locale: const Locale('en'),
      width: 320,
      uiScale: 2,
    );
    final map = tester.getRect(find.byType(RequestMap));
    expect(tester.getRect(find.text('PICKUP')).left, greaterThan(map.left));
    expect(
      tester.getRect(find.text('Options').last).right,
      lessThan(map.right),
    );
  });

  testWidgets('a very long typed word makes the text no smaller than 100%', (
    tester,
  ) async {
    await _open(
      tester,
      RouteNames.requestPerson,
      locale: const Locale('en'),
      width: 320,
      uiScale: 2,
    );
    final field = find.descendant(
      of: find.byType(RequestDescriptionCard),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, 'a' * 60);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(MediaQuery.textScalerOf(tester.element(field)).scale(10), 10);
  });

  testWidgets('Reset is under the size once it no longer fits beside it', (
    tester,
  ) async {
    for (final (percent, width, below) in [
      (130, 390.0, false),
      (200, 390.0, false),
      (200, 320.0, true),
    ]) {
      await _open(
        tester,
        RouteNames.home,
        locale: const Locale('en'),
        width: width,
        uiScale: percent / 100,
      );
      final size = tester.getRect(find.text('$percent%'));
      final reset = tester.getRect(find.text('Reset'));
      expect(reset.top >= size.bottom, below, reason: '$percent% on $width');
    }
    await tester.ensureVisible(find.text('Reset'));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Reset'), findsNothing);
  });
}
