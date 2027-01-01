import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';

// The Flutter template's counter test lived here; the app has no counter, so
// it always failed. This checks the route table the screens navigate with.
void main() {
  test('every screen in the sign-up and request flow has a route', () {
    const routes = [
      RouteNames.splash,
      RouteNames.welcome,
      RouteNames.role,
      RouteNames.login,
      RouteNames.phone,
      RouteNames.verificationCode,
      RouteNames.yourName,
      RouteNames.requestPerson,
      RouteNames.locationPermission,
      RouteNames.yourRequest,
    ];
    for (final name in routes) {
      expect(
        AppRoutes.onGenerateRoute(RouteSettings(name: name)),
        isNotNull,
        reason: name,
      );
    }
  });

  test('an unknown route is not handled', () {
    expect(
      AppRoutes.onGenerateRoute(const RouteSettings(name: '/nowhere')),
      isNull,
    );
  });
}
