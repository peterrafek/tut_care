import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_models.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/launch_destination.dart';
import 'package:tut_care/presention/auth/account_unavailable/views/account_unavailable_view.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/presention/checkout/views/cancel_subscription_sheet.dart';
import 'package:tut_care/presention/checkout/views/subscribed_view.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_card_form.dart';
import 'package:tut_care/presention/subscription/demo_store/demo_payment_sheet.dart';
import 'package:tut_care/presention/checkout/views_model/subscribed_args.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';
import 'package:tut_care/presention/update_required/views/update_required_view.dart';
import 'package:tut_care/core/router/route_names.dart';

import '../helpers/pump_app.dart';

/// Every screen that opens without arguments.
const _routes = [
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
];

/// Longer German, French, Italian and Spanish texts must not overflow or
/// clip any screen, on a small phone or a standard one, nor at 150% text.
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final language in AppLanguage.values) {
    for (final size in const [Size(320, 640), Size(390, 844)]) {
      testWidgets(
          '${language.code}: every screen fits at '
          '${size.width.toInt()}×${size.height.toInt()}', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, size);
        for (final route in _routes) {
          await pumpApp(tester, locale: language.locale, initialRoute: route);
          expect(tester.takeException(), isNull, reason: route);
        }
      });
    }

    testWidgets('${language.code}: every screen fits at 150% text', (
      tester,
    ) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      for (final route in _routes) {
        await pumpApp(
          tester,
          locale: language.locale,
          initialRoute: route,
          wrap: (child) => Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child,
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: route);
      }
    });

    // The code screen needs the number it was sent to, so it is opened with
    // its arguments, in the normal state and with the longest messages.
    testWidgets(
        '${language.code}: the code screen and the update, '
        'account and terms screens fit at 150% text', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(320, 640));
      final screens = <Widget>[
        VerificationCodeView(
          args: VerificationArgs(
            phone: '+201012345678',
            challenge: const OtpChallenge(expiresIn: 300, resendAfter: 60),
            sentAt: DateTime.now(),
            language: 'en',
          ),
        ),
        const UpdateRequiredView(),
        for (final period in BillingPeriod.values)
          DemoPaymentSheet(
            plan: SubscriptionCatalogue.plans[1],
            period: period,
            priceEgp: 109,
          ),
        DemoCardForm(onDone: () {}),
        const CancelSubscriptionSheet(
          planName: 'Basic',
          endDate: 'December 30, 2027',
        ),
        SubscribedView(
          args: SubscribedArgs(
            ActiveSubscription(
              plan: PlanId.plus,
              period: BillingPeriod.yearly,
              priceEgp: 2290,
              renewsOn: DateTime(2027, 12, 30),
            ),
          ),
        ),
        AccountUnavailableView(
          session: getIt<SessionStore>(),
          args: const AccountUnavailableArgs(
            issue: AccountIssue.suspended,
            reason: 'A long reason that the server could send to explain it.',
          ),
        ),
      ];
      for (final screen in screens) {
        await pumpApp(
          tester,
          locale: language.locale,
          home: screen,
          wrap: (child) => Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child,
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
      }
    });
  }
}
