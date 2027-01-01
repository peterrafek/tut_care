import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/availability/bookings_feature.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/trips/trip_ending_service.dart';
import 'package:tut_care/presention/bookings/views/bookings_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/notifications/views/notifications_view.dart';
import 'package:tut_care/presention/payment/payment_data/mock_payment_service.dart';
import 'package:tut_care/presention/payment/payment_data/payment_models.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_method.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';

import '../../helpers/pump_app.dart';

const _message = {
  'en': 'Not available in this app yet',
  'ar': 'غير متاح في هذا التطبيق بعد',
};

/// What a release build does with the features that aren't connected yet: a
/// clear message, no sample data, no false success.
void main() {
  setUpAll(loadAppFonts);

  void off(bool value) {
    BookingsFeature.simulateRelease = value;
    LiveAssistFeature.simulateRelease = value;
    SmartScanView.simulateRelease = value;
  }

  setUp(() => off(true));
  tearDown(() => off(false));

  Future<void> open(WidgetTester tester, String route, String language) async {
    setScreenSize(tester, const Size(390, 844));
    await setUpServices(tester);
    await pumpApp(tester, initialRoute: route, locale: Locale(language));
  }

  /// Taps, expects the message, and waits for it to go.
  Future<void> expectMessage(
    WidgetTester tester,
    Finder control,
    String language,
  ) async {
    expect(find.text(_message[language]!), findsNothing);
    await tester.tap(control);
    await settle(tester);
    expect(find.text(_message[language]!), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  }

  for (final (language, labels) in [
    (
      'en',
      ['Request a Person', 'Ask AI Live', 'Share Screen', 'Live'],
    ),
    ('ar', ['اطلب شخصًا', 'اسأل الذكاء الاصطناعي', 'مشاركة الشاشة', 'مباشر']),
  ]) {
    testWidgets('Home says so for each, and stays ($language)', (
      tester,
    ) async {
      await open(tester, RouteNames.home, language);
      for (final label in labels) {
        await expectMessage(tester, find.text(label), language);
        expect(find.byType(HomeView), findsOneWidget, reason: label);
      }
    });
  }

  testWidgets('the bell says so', (tester) async {
    await open(tester, RouteNames.home, 'en');
    await expectMessage(
      tester,
      find.bySemanticsLabel('Notifications'),
      'en',
    );
    expect(find.byType(NotificationsView), findsNothing);
  });

  testWidgets('tapping many times shows one message', (tester) async {
    await open(tester, RouteNames.home, 'en');
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text('Ask AI Live'));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settle(tester);
    expect(find.text(_message['en']!), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text(_message['en']!), findsNothing);
  });

  testWidgets('Bookings has no sample booking', (tester) async {
    await open(tester, RouteNames.bookings, 'en');
    expect(find.textContaining('Peter'), findsNothing);
    expect(find.text('Confirmed'), findsNothing);
    await expectMessage(tester, find.text('Request a person'), 'en');
    expect(find.byType(BookingsView), findsOneWidget);
  });

  testWidgets('Smart Scan says so before asking for a file', (tester) async {
    await open(tester, RouteNames.smartScan, 'en');
    for (final row in ['Add photos', 'Add Word']) {
      await expectMessage(tester, find.text(row), 'en');
    }
  });

  test('no screen with sample data has a route', () {
    for (final route in [
      RouteNames.requestPerson,
      RouteNames.locationPermission,
      RouteNames.yourRequest,
      RouteNames.assistantProfile,
      RouteNames.counteroffer,
      RouteNames.noOneAvailable,
      RouteNames.requestCancelled,
      RouteNames.bookingStatus,
      RouteNames.bookingCancelled,
      RouteNames.followUp,
      RouteNames.reportSheet,
      RouteNames.serviceComplete,
      RouteNames.payment,
      RouteNames.paymentDone,
      RouteNames.paymentFailed,
      RouteNames.notifications,
      RouteNames.tripMap,
      RouteNames.toPickup,
      RouteNames.inTrip,
      RouteNames.servicesCard,
      RouteNames.liveAssist,
      RouteNames.shareScreen,
    ]) {
      final settings = RouteSettings(name: route);
      expect(AppRoutes.onGenerateRoute(settings), isNull, reason: route);
    }
    for (final route in [RouteNames.home, RouteNames.bookings]) {
      final settings = RouteSettings(name: route);
      expect(AppRoutes.onGenerateRoute(settings), isNotNull, reason: route);
    }
  });

  test('a payment or the end of a trip never succeeds', () async {
    expect(
      await MockPaymentService(latency: Duration.zero).pay(
        const PaymentRequest(
          amount: PaymentAmount(80),
          method: PaymentMethod.cash,
        ),
      ),
      PaymentResult.failure,
    );
    expect(
      FakeTripEndingService.withLatency(Duration.zero).endTrip('1'),
      throwsA(isA<TripEndException>()),
    );
  });
}
