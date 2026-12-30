import 'package:easy_localization/easy_localization.dart';

import '../../../core/l10n/locale_keys.dart';

/// What the To pickup screen shows about the trip to the client and about the
/// client.
///
/// The values are display text, already in the app language. Until trips come
/// from the API the screen shows the design's sample, [designSample].
class PickupInfo {
  const PickupInfo({
    required this.eta,
    required this.distance,
    required this.clientName,
    required this.rating,
  });

  /// The design's client: Mona Ahmed, 4.8, 6 minutes and 2.4 km away.
  factory PickupInfo.designSample() => PickupInfo(
        eta: LocaleKeys.toPickupEta.tr(),
        distance: LocaleKeys.toPickupDistance.tr(),
        clientName: LocaleKeys.toPickupClientName.tr(),
        rating: LocaleKeys.toPickupRating.tr(),
      );

  /// How long the way to the pickup takes, e.g. "6 min".
  final String eta;

  /// How far the pickup is, e.g. "2.4 km to pickup".
  final String distance;

  final String clientName;

  /// The client's rating as shown, e.g. "4.8".
  final String rating;

  /// The letter in the client's avatar: the first letter of the name.
  String get initial {
    final name = clientName.trim();
    if (name.isEmpty) return '';
    return String.fromCharCodes(name.runes.take(1));
  }

  /// What a screen reader says for the trip: how long, then how far.
  String get tripSemantics => '$eta, $distance';

  /// What a screen reader says for the client: the name, then the rating.
  String get clientSemantics => '$clientName, $rating';
}
