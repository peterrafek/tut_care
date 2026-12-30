import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/home/views/client_nav_items.dart';

void main() {
  test('Bookings has its own route, which keeps its name', () {
    expect(RouteNames.bookings, '/bookingsView');
    final route = AppRoutes.onGenerateRoute(
      const RouteSettings(name: RouteNames.bookings),
    );
    expect(route, isNotNull);
    expect(route!.settings.name, RouteNames.bookings);
  });

  test('C28, where a confirmed booking leads, is a known route', () {
    expect(
      AppRoutes.onGenerateRoute(
        const RouteSettings(name: RouteNames.bookingStatus),
      ),
      isNotNull,
    );
  });

  test('Bookings is the second tab', () {
    expect(ClientNavTab.bookings, 1);
  });

  test('copy keys point into the bookings group', () {
    expect(LocaleKeys.bookingsTitle, 'bookings.title');
    expect(LocaleKeys.bookingsRequestPerson, 'bookings.requestPerson');
    expect(LocaleKeys.bookingsConfirmed, 'bookings.confirmed');
    expect(LocaleKeys.bookingsSampleTitle, 'bookings.sampleTitle');
    expect(LocaleKeys.bookingsSampleDetails, 'bookings.sampleDetails');
  });
}
