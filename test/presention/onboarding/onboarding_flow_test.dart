import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';

import '../../helpers/pump_app.dart';

Future<void> _open(WidgetTester tester, String route) async {
  await setUpServices(tester);
  setScreenSize(tester, const Size(390, 844));
  await pumpApp(tester, initialRoute: route);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

Future<void> _back(WidgetTester tester) =>
    _tap(tester, find.bySemanticsLabel('Back').hitTestable().first);

/// A tab of the bottom bar, by its label.
Finder _tab(String label) => find.descendant(
      of: find.byType(TcBottomNav),
      matching: find.text(label),
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('forward from Role to Phone number, and Back', (
    tester,
  ) async {
    await _open(tester, RouteNames.role);
    await _tap(tester, find.text('Continue'));
    expect(find.byType(PhoneView), findsOneWidget);
    await _back(tester);
    expect(find.byType(RoleView), findsOneWidget);

    // Sending the code, verifying it and saving the name call the server;
    // they are tested with a fake server in the auth tests. Skip is local.
  });

  testWidgets('Skip also opens Home', (tester) async {
    await _open(tester, RouteNames.yourName);
    await _tap(tester, find.text('Skip'));
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('Phone number opened alone goes back to Role', (tester) async {
    await _open(tester, RouteNames.phone);
    await _back(tester);
    expect(find.byType(RoleView), findsOneWidget);
  });

  testWidgets('Verification opened without a number starts again at Phone', (
    tester,
  ) async {
    await _open(tester, RouteNames.verificationCode);
    expect(find.byType(PhoneView), findsOneWidget);
  });

  testWidgets('bottom bar: Smart Scan, Profile and Home', (tester) async {
    await _open(tester, RouteNames.home);
    await _tap(tester, _tab('Smart Scan'));
    expect(find.byType(SmartScanView), findsOneWidget);
    await _tap(tester, _tab('Profile'));
    expect(find.byType(ProfileView), findsOneWidget);
    await _tap(tester, _tab('Home'));
    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(ProfileView), findsNothing);
    await _tap(tester, _tab('Profile'));
    expect(find.byType(ProfileView), findsOneWidget);
  });
}
