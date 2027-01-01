import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/messages/app_message.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';

import '../../helpers/pump_app.dart';

Future<void> _show(WidgetTester tester, {VoidCallback? onSettings}) async {
  showAppMessage(
    tester.element(find.byType(SafeArea).first),
    'Refused',
    onSettings: onSettings,
  );
  await tester.pumpAndSettle();
}

Rect get _screen =>
    Offset.zero & (WidgetsBinding.instance.renderViews.first.size);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> open(
    WidgetTester tester,
    String route, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double text = 1,
  }) async {
    setScreenSize(tester, size);
    // The line at the bottom of a phone without buttons.
    tester.view.viewPadding = FakeViewPadding(
      bottom: 34 * tester.view.devicePixelRatio,
    );
    tester.view.padding = tester.view.viewPadding;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      locale: locale,
      initialRoute: route,
      wrap: (child) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final route in const [
    RouteNames.home,
    RouteNames.profile,
    RouteNames.bookings,
    RouteNames.smartScan,
    RouteNames.helpSupport,
    RouteNames.editProfile,
    RouteNames.phone,
    RouteNames.servicesCard,
    RouteNames.requestPerson,
    RouteNames.serviceComplete,
  ]) {
    testWidgets('$route: a message is just above the buttons or tabs', (
      tester,
    ) async {
      await setUpServices(tester);
      await open(tester, route);
      await _show(tester);
      final message = tester.getRect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(Material),
        ),
      );
      final bar = tester.getRect(
        find
            .byWidgetPredicate((w) => w is TcStickyActions || w is TcBottomNav)
            .last,
      );
      expect(message.bottom, lessThanOrEqualTo(bar.top));
      expect(message.bottom, greaterThan(bar.top - 48));
    });
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('$locale: fits a small phone at 200% text', (tester) async {
      await setUpServices(tester);
      for (final route in const [
        RouteNames.home,
        RouteNames.helpSupport,
        RouteNames.editProfile,
        RouteNames.phone,
        RouteNames.requestPerson,
      ]) {
        await open(
          tester,
          route,
          size: const Size(320, 568),
          locale: locale,
          text: 2,
        );
        await _show(tester, onSettings: () {});
        expect(tester.takeException(), isNull, reason: route);
        final message = tester.getRect(find.text('Refused'));
        expect(_screen.contains(message.topLeft), isTrue, reason: route);
        expect(_screen.contains(message.bottomRight), isTrue, reason: route);
      }
    });
  }

  testWidgets('with Settings it stays long enough, then leaves', (
    tester,
  ) async {
    await setUpServices(tester);
    await open(tester, RouteNames.helpSupport);
    await _show(tester, onSettings: () {});
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Refused'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Refused'), findsNothing);
  });

  testWidgets('Settings is called once', (tester) async {
    await setUpServices(tester);
    await open(tester, RouteNames.helpSupport);
    var calls = 0;
    await _show(tester, onSettings: () => calls++);
    await tester.tap(find.byType(SnackBarAction));
    expect(calls, 1);
  });

  testWidgets('without Settings there is no button', (tester) async {
    await setUpServices(tester);
    await open(tester, RouteNames.helpSupport);
    await _show(tester);
    expect(find.byType(SnackBarAction), findsNothing);
  });
}
