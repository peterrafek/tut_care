import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/to_pickup/views_model/pickup_info.dart';

void main() {
  const mona = PickupInfo(
    eta: '6 min',
    distance: '2.4 km to pickup',
    clientName: 'Mona Ahmed',
    rating: '4.8',
  );

  test('the trip is read as how long, then how far', () {
    expect(mona.tripSemantics, '6 min, 2.4 km to pickup');
  });

  test('the client is read as the name, then the rating', () {
    expect(mona.clientSemantics, 'Mona Ahmed, 4.8');
  });

  group('the avatar letter', () {
    PickupInfo named(String name) => PickupInfo(
          eta: '',
          distance: '',
          clientName: name,
          rating: '',
        );

    test('is the first letter of an English name', () {
      expect(mona.initial, 'M');
    });

    test('is the first letter of an Arabic name', () {
      expect(named('منى أحمد').initial, 'م');
    });

    test('ignores spaces before the name', () {
      expect(named('  Mona').initial, 'M');
    });

    test('keeps a letter made of two code units whole', () {
      expect(named('😀 Mona').initial, '😀');
    });

    test('is empty for an empty name', () {
      expect(named('').initial, '');
      expect(named('   ').initial, '');
    });
  });

  test('copy keys point into the toPickup group', () {
    expect(LocaleKeys.toPickupEta, 'toPickup.eta');
    expect(LocaleKeys.toPickupDistance, 'toPickup.distance');
    expect(LocaleKeys.toPickupClientName, 'toPickup.clientName');
    expect(LocaleKeys.toPickupRating, 'toPickup.rating');
    expect(LocaleKeys.toPickupCancel, 'toPickup.cancel');
    expect(LocaleKeys.toPickupArrived, 'toPickup.arrived');
    expect(LocaleKeys.toPickupCallSemantics, 'toPickup.callSemantics');
    expect(LocaleKeys.toPickupMessageSemantics, 'toPickup.messageSemantics');
  });

  test('To pickup has its own route, which keeps its name', () {
    expect(RouteNames.toPickup, '/toPickupView');
    final built = AppRoutes.onGenerateRoute(
      const RouteSettings(name: RouteNames.toPickup),
    );
    expect(built, isNotNull);
    expect(built!.settings.name, RouteNames.toPickup);
  });
}
