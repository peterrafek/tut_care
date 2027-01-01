import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/locale_keys.dart';
import 'package:tut_care/presention/trip_map/views_model/trip_info.dart';

void main() {
  const trip = TripInfo(
    plate: 'XYZ-7842',
    vehicle: 'Škoda . White',
    driverName: 'Ahmed Ali',
    rating: '5.0',
    trafficTime: '9 min',
    trafficLabel: 'Heavy traffic',
    totalTime: '40 min',
  );

  test('the map is read as the delay and its cause, then the whole trip', () {
    expect(trip.routeSemantics, '9 min · Heavy traffic, 40 min');
  });

  test('the driver is read as the name, then the rating', () {
    expect(trip.driverSemantics, 'Ahmed Ali, 5.0');
  });

  test('the car is read as the plate, then make and colour', () {
    expect(trip.carSemantics, 'XYZ-7842, Škoda . White');
  });

  test('copy keys point into the tripMap group', () {
    expect(LocaleKeys.tripMapPlate, 'tripMap.plate');
    expect(LocaleKeys.tripMapVehicle, 'tripMap.vehicle');
    expect(LocaleKeys.tripMapDriverName, 'tripMap.driverName');
    expect(LocaleKeys.tripMapRating, 'tripMap.rating');
    expect(LocaleKeys.tripMapYourBooking, 'tripMap.yourBooking');
    expect(LocaleKeys.tripMapTrafficTime, 'tripMap.trafficTime');
    expect(LocaleKeys.tripMapTrafficLabel, 'tripMap.trafficLabel');
    expect(LocaleKeys.tripMapRouteTotal, 'tripMap.routeTotal');
  });
}
