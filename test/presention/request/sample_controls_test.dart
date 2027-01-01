import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/in_trip/views/in_trip_view.dart';
import 'package:tut_care/presention/request/follow_up/views/follow_up_view.dart';

import '../../helpers/pump_app.dart';

const _notYet = 'Not available in this app yet';

/// Controls that wait for the backend or a design: every one answers a tap.
void main() {
  setUpAll(loadAppFonts);

  Future<void> open(WidgetTester tester, String route) async {
    setScreenSize(tester, const Size(390, 844));
    await setUpServices(tester);
    await pumpApp(tester, initialRoute: route);
  }

  Future<void> expectMessage(
    WidgetTester tester,
    Finder control, [
    String message = _notYet,
  ]) async {
    await tester.ensureVisible(control);
    await tester.tap(control);
    await settle(tester);
    expect(find.text(message), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text(message), findsNothing);
  }

  testWidgets('booking status: call, share and cancel', (tester) async {
    await open(tester, RouteNames.bookingStatus);
    await expectMessage(tester, find.bySemanticsLabel('Call Peter').first);
    await expectMessage(tester, find.text('Call Peter'));
    await expectMessage(tester, find.text('Share booking details'));
    await expectMessage(tester, find.text('Cancel booking'));
  });

  testWidgets('the conversation: asking keeps what was typed', (tester) async {
    await open(tester, RouteNames.followUp);
    await tester.enterText(find.byType(TextField), 'Is it expired?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await settle(tester);
    expect(find.text("Asking isn't available yet."), findsOneWidget);
    expect(find.text('Is it expired?'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await expectMessage(
      tester,
      find.bySemanticsLabel('Start voice input'),
      "Asking isn't available yet.",
    );
    await expectMessage(
      tester,
      find.bySemanticsLabel(RegExp('Play voice message')).first,
    );
    expect(find.byType(FollowUpView), findsOneWidget);
  });

  testWidgets('to the pickup: call, message, cancel; then the trip', (
    tester,
  ) async {
    await open(tester, RouteNames.toPickup);
    await expectMessage(tester, find.bySemanticsLabel('Call'));
    await expectMessage(tester, find.bySemanticsLabel('Message'));
    await expectMessage(tester, find.text('Cancel'));
    await tester.tap(find.text("I've arrived"));
    await settle(tester);
    expect(find.byType(InTripView), findsOneWidget);
    await expectMessage(tester, find.bySemanticsLabel('Call'));
  });
}
