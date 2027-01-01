import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../router/route_names.dart';
import 'not_available.dart';

/// The switch for everything around requesting a person: the request, its
/// offers, the booking, the trip, paying for it and its notifications.
///
/// These screens only have the design's sample data: the app isn't connected
/// to the requests, payments and notifications API yet. So they are on in
/// debug, and off in release, where nobody may think that help is coming or
/// that something was paid. While it is off, the entry points say that it
/// isn't available yet and the routes don't exist.
abstract final class BookingsFeature {
  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  static bool get isEnabled => !kReleaseMode && !simulateRelease;

  static const Set<String> _routes = {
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
  };

  /// True for a route that belongs to the feature while it is off.
  static bool hides(String? route) => !isEnabled && _routes.contains(route);
}

/// Opens [route], a screen of the [BookingsFeature], or says that it isn't
/// available yet.
void openBookings(BuildContext context, String route) {
  if (BookingsFeature.hides(route)) {
    showNotAvailable(context);
    return;
  }
  Navigator.of(context).pushNamed(route);
}
