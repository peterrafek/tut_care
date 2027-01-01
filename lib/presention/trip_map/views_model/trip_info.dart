import 'package:easy_localization/easy_localization.dart';

import '../../../core/l10n/locale_keys.dart';

/// What the trip map screen shows about the driver, the car and the trip.
///
/// The values are display text, already in the app language. Until trips come
/// from the API the screen shows the design's sample, [designSample].
class TripInfo {
  const TripInfo({
    required this.plate,
    required this.vehicle,
    required this.driverName,
    required this.rating,
    required this.trafficTime,
    required this.trafficLabel,
    required this.totalTime,
  });

  /// The design's driver: Ahmed Ali, 5.0, in a white Škoda; 40 minutes away,
  /// 9 of them in heavy traffic.
  factory TripInfo.designSample() => TripInfo(
    plate: LocaleKeys.tripMapPlate.tr(),
    vehicle: LocaleKeys.tripMapVehicle.tr(),
    driverName: LocaleKeys.tripMapDriverName.tr(),
    rating: LocaleKeys.tripMapRating.tr(),
    trafficTime: LocaleKeys.tripMapTrafficTime.tr(),
    trafficLabel: LocaleKeys.tripMapTrafficLabel.tr(),
    totalTime: LocaleKeys.tripMapRouteTotal.tr(),
  );

  /// The number plate, e.g. "XYZ-7842".
  final String plate;

  /// Make and colour, e.g. "Škoda . White".
  final String vehicle;

  final String driverName;

  /// The driver's rating as shown, e.g. "5.0".
  final String rating;

  /// The delay on the heavy stretch, e.g. "9 min", and what it is.
  final String trafficTime;
  final String trafficLabel;

  /// How long the whole trip takes, e.g. "40 min".
  final String totalTime;

  /// What a screen reader says for the map, whose times are drawn on it: the
  /// delay and its cause, then the whole trip.
  String get routeSemantics => '$trafficTime · $trafficLabel, $totalTime';

  /// What a screen reader says for the driver: the name, then the rating.
  String get driverSemantics => '$driverName, $rating';

  /// What a screen reader says for the car: the plate, then make and colour.
  String get carSemantics => '$plate, $vehicle';
}
