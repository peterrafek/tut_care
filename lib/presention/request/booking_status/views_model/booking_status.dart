import 'package:easy_localization/easy_localization.dart';

import '../../../../core/l10n/locale_keys.dart';

/// What C28 · Booking confirmed & status shows about a booking.
///
/// The values are display text, already in the app language. Until bookings
/// come from the API the screen shows the design's sample, [designSample].
class BookingStatus {
  const BookingStatus({
    required this.assistantName,
    required this.assistantMeta,
    required this.callLabel,
    required this.messageLabel,
    required this.statusTitle,
    required this.statusMessage,
    required this.meetingLabel,
    required this.meetingValue,
    required this.shareTitle,
    required this.shareSubtitle,
    required this.reportTitle,
    required this.reportSubtitle,
    required this.cancelLabel,
  });

  /// Peter Sherif is on the way: the offer he made at 80 EGP was accepted.
  factory BookingStatus.designSample() => BookingStatus(
        assistantName: LocaleKeys.yourRequestOffer1Name.tr(),
        assistantMeta: LocaleKeys.bookingStatusAssistantMeta.tr(),
        callLabel: LocaleKeys.bookingStatusCall.tr(),
        messageLabel: LocaleKeys.bookingStatusMessage.tr(),
        statusTitle: LocaleKeys.bookingStatusStatusTitle.tr(),
        statusMessage: LocaleKeys.bookingStatusStatusMessage.tr(),
        meetingLabel: LocaleKeys.bookingStatusMeetingLabel.tr(),
        meetingValue: LocaleKeys.bookingStatusMeetingValue.tr(),
        shareTitle: LocaleKeys.bookingStatusShareTitle.tr(),
        shareSubtitle: LocaleKeys.bookingStatusShareSubtitle.tr(),
        reportTitle: LocaleKeys.bookingStatusReportTitle.tr(),
        reportSubtitle: LocaleKeys.bookingStatusReportSubtitle.tr(),
        cancelLabel: LocaleKeys.bookingStatusCancel.tr(),
      );

  final String assistantName;

  /// Rating and what the assistant does, e.g. "4.8 stars · Visual guidance".
  final String assistantMeta;

  /// Label of the call button, e.g. "Call Peter".
  final String callLabel;

  /// Screen-reader label of the chat button, e.g. "Message Peter".
  final String messageLabel;

  /// "Peter is on the way".
  final String statusTitle;

  /// Arrival time and price, e.g. "About 15 minutes · 80 EGP".
  final String statusMessage;
  final String meetingLabel;
  final String meetingValue;
  final String shareTitle;
  final String shareSubtitle;
  final String reportTitle;
  final String reportSubtitle;

  /// "Cancel booking".
  final String cancelLabel;
}
