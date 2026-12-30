import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

/// The Profile settings screens whose Back goes to Profile (S01).
const _screens = {
  RouteNames.editProfile: 'Edit profile',
  RouteNames.accessibility: 'Accessibility',
  RouteNames.appearance: 'Appearance',
  RouteNames.language: 'Language',
  RouteNames.notificationSettings: 'Notifications',
  RouteNames.privacy: 'Privacy & permissions',
  RouteNames.helpSupport: 'Help & support',
  RouteNames.aiSettings: 'AI Settings',
  RouteNames.subscription: 'Subscription',
};

Future<void> _tapBack(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(TcAppBar),
      matching: find.byType(IconButton),
    ),
  );
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  for (final MapEntry(key: route, value: name) in _screens.entries) {
    group(name, () {
      testWidgets('Back from Profile returns to Profile', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        await pumpApp(tester, initialRoute: RouteNames.profile);
        final context = tester.element(find.byType(ProfileView));
        Navigator.of(context).pushNamed(route);
        await settle(tester);
        expect(find.byType(ProfileView), findsNothing);
        await _tapBack(tester);
        expect(find.byType(ProfileView), findsOneWidget);
        expect(find.byType(TcAppBar), findsNothing);
      });

      testWidgets('Back opened without Profile underneath opens Profile', (
        tester,
      ) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        await pumpApp(tester, initialRoute: route);
        expect(find.byType(ProfileView), findsNothing);
        await _tapBack(tester);
        expect(find.byType(ProfileView), findsOneWidget);
        expect(find.byType(TcAppBar), findsNothing);
      });

      testWidgets('Back skips past screens between it and Profile', (
        tester,
      ) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        await pumpApp(tester, initialRoute: RouteNames.home);
        final nav = Navigator.of(tester.element(find.byType(HomeView)));
        nav.pushNamed(RouteNames.profile);
        nav.pushNamed(RouteNames.appearance);
        nav.pushNamed(route);
        await settle(tester);
        await _tapBack(tester);
        expect(find.byType(ProfileView), findsOneWidget);
        expect(find.byType(TcAppBar), findsNothing);
        // Home is still underneath.
        Navigator.of(tester.element(find.byType(ProfileView))).pop();
        await settle(tester);
        expect(find.byType(HomeView), findsOneWidget);
      });
    });
  }
}
