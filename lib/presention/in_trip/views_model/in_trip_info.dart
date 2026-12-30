import 'package:easy_localization/easy_localization.dart';

import '../../../core/l10n/locale_keys.dart';

/// What the in-trip screen shows about the trip that is running.
///
/// The values are display text, already in the app language. Until trips come
/// from the API the screen shows the design's sample, [designSample].
class InTripInfo {
  const InTripInfo({
    required this.tripId,
    required this.remaining,
    required this.distanceLeft,
    required this.destination,
    required this.clientName,
    required this.status,
    required this.progress,
  });

  // ───────────────────────────────────────────────────────────────────────
  // FAKE: sample data from the design. A backend response replaces it.
  // ───────────────────────────────────────────────────────────────────────

  /// FAKE trip id. The real one comes from the trip the screen is opened for.
  static const String sampleTripId = 'SAMPLE-TRIP-0001';

  /// FAKE progress: the design's bar is 18% full.
  static const double sampleProgress = 0.18;

  /// The design's trip: 26 minutes and 11.0 km to Dar Al Fouad Hospital with
  /// Mona Ahmed, 18% of the way.
  factory InTripInfo.designSample() => InTripInfo(
        tripId: sampleTripId,
        remaining: LocaleKeys.inTripEta.tr(),
        distanceLeft: LocaleKeys.inTripDistanceLeft.tr(),
        destination: LocaleKeys.inTripDestination.tr(),
        clientName: LocaleKeys.inTripClientName.tr(),
        status: LocaleKeys.inTripStatus.tr(),
        progress: sampleProgress,
      );

  /// Which trip this is; what "End trip" and "Report a problem" are about.
  final String tripId;

  /// Time left, e.g. "26 min", and distance left, e.g. "11.0 km left".
  final String remaining;
  final String distanceLeft;

  final String destination;

  /// The person on the trip, and what the trip is doing, e.g. "Ride in
  /// progress".
  final String clientName;
  final String status;

  /// How much of the trip is done, from 0 to 1.
  final double progress;

  /// The letter in the avatar: the first letter of the name.
  String get initial {
    final name = clientName.trim();
    if (name.isEmpty) return '';
    return String.fromCharCodes(name.runes.take(1));
  }

  /// The first name, for "Report a problem with …".
  String get firstName {
    final name = clientName.trim();
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }

  /// What a screen reader says for the trip: time and distance left.
  String get tripSemantics => '$remaining, $distanceLeft';

  /// What a screen reader says for the person: the name, then the status.
  String get clientSemantics => '$clientName, $status';

  /// What a screen reader says for the progress bar: how much is done.
  String get progressSemantics =>
      NumberFormat.percentPattern().format(progress);
}
