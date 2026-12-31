import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/app_info/app_info.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';

import '../../helpers/global_fixture.dart';
import '../../helpers/pump_app.dart';

/// Every full screen, with the title that is read when it opens. The camera
/// and map screens have no title on them.
const _titles = {
  RouteNames.welcome: 'Welcome to Tut Care',
  RouteNames.role: 'How will you use Tut Care?',
  RouteNames.phone: 'Sign in or create account',
  RouteNames.terms: 'Terms & conditions',
  RouteNames.yourName: 'Last step',
  RouteNames.locationPermission: 'Share your location for this request?',
  RouteNames.requestPerson: 'Request a person',
  RouteNames.yourRequest: 'Your request',
  RouteNames.noOneAvailable: 'Your request',
  RouteNames.requestCancelled: 'Request cancelled',
  RouteNames.bookingCancelled: 'Your booking',
  RouteNames.offline: 'You’re offline',
  RouteNames.updateRequired: 'Update required',
  RouteNames.accountUnavailable: 'This account can’t be used here',
  RouteNames.payment: 'Payment',
  RouteNames.paymentFailed: 'Payment',
  RouteNames.paymentDone: 'All done',
  RouteNames.assistantProfile: 'Assistant profile',
  RouteNames.bookingStatus: 'Your booking',
  RouteNames.notifications: 'Notifications',
  RouteNames.serviceComplete: 'Service complete',
  RouteNames.followUp: 'Message',
  RouteNames.home: 'Hi Ahmed',
  RouteNames.smartScan: 'Smart Scan',
  RouteNames.cameraPermission: 'Allow camera access',
  RouteNames.cameraOff: 'Camera access is off',
  RouteNames.profile: 'Omar Adel',
  RouteNames.editProfile: 'Edit profile',
  RouteNames.accessibility: 'Accessibility',
  RouteNames.notificationSettings: 'Notifications',
  RouteNames.appearance: 'Appearance',
  RouteNames.privacy: 'Privacy & permissions',
  RouteNames.deleteAccount: 'Delete your account?',
  RouteNames.accountDeleted: 'Your account is deleted',
  RouteNames.language: 'Language',
  RouteNames.helpSupport: 'Help & support',
  RouteNames.logOut: 'Log out of Tut Care?',
  RouteNames.servicesCard: 'Upload your Services Card',
  RouteNames.aiSettings: 'AI Settings',
  RouteNames.bookings: 'Bookings',
  RouteNames.subscription: 'Subscription',
};

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  /// The nodes a screen reader was sent to.
  List<int> captureFocus(WidgetTester tester) {
    final nodes = <int>[];
    void handle(Future<Object?> Function(Object?)? handler) =>
        tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          handler,
        );
    handle((message) async {
      if (message case {'type': 'focus', 'nodeId': final int node}) {
        nodes.add(node);
      }
      return null;
    });
    addTearDown(() => handle(null));
    return nodes;
  }

  for (final MapEntry(key: route, value: title) in _titles.entries) {
    testWidgets('$route: focus goes to its title, once', (tester) async {
      final semantics = tester.ensureSemantics();
      await setUpServices(
        tester,
        storedValues: const {'profileName': 'Omar Adel'},
      );
      getIt.registerSingleton<AppInfo>(FakeAppInfo());

      void check(List<int> nodes, String reason) {
        final node = tester.getSemantics(find.text(title).first);
        expect(
          node,
          isSemantics(label: title, isHeader: true),
          reason: reason,
        );
        expect(nodes, [node.id], reason: reason);
      }

      final nodes = captureFocus(tester);
      // Opened on top of another screen, as nearly all are.
      final navigator = GlobalKey();
      await pumpApp(
        tester,
        home: Scaffold(key: navigator, body: const Text('before')),
      );
      Navigator.of(navigator.currentContext!).pushNamed(route);
      await settle(tester);
      check(nodes, 'pushed');

      // The first screen of the app.
      nodes.clear();
      await pumpApp(tester, initialRoute: route);
      check(nodes, 'first');
      semantics.dispose();
    });
  }
}
