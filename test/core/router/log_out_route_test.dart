import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/profile/log_out/views/log_out_view.dart';

void main() {
  group('S11 · Log out route', () {
    test('has its own route name', () {
      expect(RouteNames.logOut, '/logOutView');
    });

    test('builds the Log out screen and keeps its name', () {
      const settings = RouteSettings(name: RouteNames.logOut);
      final route = AppRoutes.onGenerateRoute(settings);
      expect(route, isA<PageRouteBuilder<dynamic>>());
      expect(route!.settings.name, RouteNames.logOut);
      final page = (route as PageRouteBuilder<dynamic>).pageBuilder(
        _FakeContext(),
        const AlwaysStoppedAnimation(1),
        const AlwaysStoppedAnimation(0),
      );
      expect(page, isA<LogOutView>());
    });

    test('fades in, as a dialog does', () {
      final route = AppRoutes.onGenerateRoute(
              const RouteSettings(name: RouteNames.logOut))
          as PageRouteBuilder<dynamic>;
      const child = SizedBox();
      final transition = route.transitionsBuilder(
        _FakeContext(),
        const AlwaysStoppedAnimation(0.5),
        const AlwaysStoppedAnimation(0),
        child,
      );
      expect(transition, isA<FadeTransition>());
      expect((transition as FadeTransition).opacity.value, 0.5);
    });

    test('Phone number, where Log out leads, is a known route', () {
      expect(
        AppRoutes.onGenerateRoute(const RouteSettings(name: RouteNames.phone)),
        isNotNull,
      );
    });
  });

  group('S11 · Log out keys', () {
    test('point into the logOut group', () {
      expect(LocaleKeys.logOutTitle, 'logOut.title');
      expect(LocaleKeys.logOutMessage, 'logOut.message');
      expect(LocaleKeys.logOutConfirm, 'logOut.logOut');
      expect(LocaleKeys.logOutCancel, 'logOut.cancel');
    });
  });
}

class _FakeContext extends Fake implements BuildContext {}
