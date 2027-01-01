import 'package:easy_localization/easy_localization.dart';

import '../../../../core/l10n/locale_keys.dart';

/// What C30 · Service complete · pay & rate shows about a finished service.
///
/// The values are display text, already in the app language. Until bookings
/// come from the API the screen shows the design's sample, [designSample].
class ServiceComplete {
  const ServiceComplete({
    required this.statusLabel,
    required this.title,
    required this.priceLabel,
    required this.priceValue,
    required this.timeLabel,
    required this.timeValue,
    required this.ratingQuestion,
    required this.rating,
    required this.ratingValues,
    required this.reportLabel,
  });

  /// Peter finished helping: 80 EGP cash, 4:20 to 5:30 PM, rated 4 of 5.
  factory ServiceComplete.designSample() => ServiceComplete(
        statusLabel: LocaleKeys.serviceCompleteChip.tr(),
        title: LocaleKeys.serviceCompleteTitle.tr(),
        priceLabel: LocaleKeys.serviceCompletePriceLabel.tr(),
        priceValue: LocaleKeys.serviceCompletePriceValue.tr(),
        timeLabel: LocaleKeys.serviceCompleteTimeLabel.tr(),
        timeValue: LocaleKeys.serviceCompleteTimeValue.tr(),
        ratingQuestion: LocaleKeys.serviceCompleteRatingQuestion.tr(),
        rating: 4,
        ratingValues: [
          LocaleKeys.serviceCompleteRatingValue1.tr(),
          LocaleKeys.serviceCompleteRatingValue2.tr(),
          LocaleKeys.serviceCompleteRatingValue3.tr(),
          LocaleKeys.serviceCompleteRatingValue.tr(),
          LocaleKeys.serviceCompleteRatingValue5.tr(),
        ],
        reportLabel: LocaleKeys.serviceCompleteReport.tr(),
      );

  /// "Completed".
  final String statusLabel;
  final String title;
  final String priceLabel;

  /// Price and how it was paid, e.g. "80 EGP · cash".
  final String priceValue;
  final String timeLabel;
  final String timeValue;
  final String ratingQuestion;

  /// Stars filled, out of 5.
  final int rating;

  /// Each choice in words, one star first, e.g. "4 of 5 · Good".
  final List<String> ratingValues;

  final String reportLabel;
}
