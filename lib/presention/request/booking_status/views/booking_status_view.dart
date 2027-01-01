import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../report_sheet/views/report_sheet.dart';
import '../views_model/booking_status.dart';
import 'booking_cards.dart';

/// C28 · Booking confirmed & status.
///
/// Opened by accepting an offer on C23. Shows who is coming and where to
/// meet, with the actions for the booking, and the call and cancel buttons
/// pinned below. Back returns to C23.
///
/// Until bookings come from the API, [booking] defaults to the design's
/// sample (Peter is on the way).
class BookingStatusView extends StatelessWidget {
  const BookingStatusView({super.key, this.booking});

  final BookingStatus? booking;

  /// Figma: space between the stacked cards and rows.
  static const double _gap = TcSpacing.s16;

  /// Figma: space between the Call and Cancel buttons.
  static const double _buttonGap = TcSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final booking = this.booking ?? BookingStatus.designSample();

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    TcAppBar(title: LocaleKeys.bookingStatusAppBarTitle.tr()),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          TcSpacing.s24 * scale,
                          TcSpacing.s16 * scale,
                          TcSpacing.s24 * scale,
                          TcSpacing.s24 * scale,
                        ),
                        child: TcContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _gap * scale,
                            children: [
                              BookingAssistantCard(
                                name: booking.assistantName,
                                meta: booking.assistantMeta,
                                callLabel: booking.callLabel,
                                messageLabel: booking.messageLabel,
                                // Needs a phone number, from the API.
                                onCall: () => showNotAvailable(context),
                                // I08 · Follow-up conversation.
                                onMessage: () => Navigator.of(
                                  context,
                                ).pushNamed(RouteNames.followUp),
                              ),
                              BookingStatusCard(
                                title: booking.statusTitle,
                                message: booking.statusMessage,
                                // C30 · Service complete · pay & rate.
                                onTap: () => Navigator.of(
                                  context,
                                ).pushNamed(RouteNames.serviceComplete),
                              ),
                              BookingMeetingCard(
                                label: booking.meetingLabel,
                                value: booking.meetingValue,
                              ),
                              TcListRow(
                                leadingIcon: AppIcons.upload,
                                title: booking.shareTitle,
                                subtitle: booking.shareSubtitle,
                                // What is shared isn't designed yet.
                                onTap: () => showNotAvailable(context),
                              ),
                              TcListRow(
                                leadingIcon: AppIcons.alert,
                                title: booking.reportTitle,
                                subtitle: booking.reportSubtitle,
                                // C36 · Report or block sheet.
                                onTap: () => showReportSheet(
                                  context,
                                  args: ReportSheetArgs.designSample(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _buttonGap * scale,
                  children: [
                    TcButton(
                      label: booking.callLabel,
                      icon: AppIcons.phone,
                      onPressed: () => showNotAvailable(context),
                    ),
                    TcButton(
                      label: booking.cancelLabel,
                      variant: TcButtonVariant.tertiary,
                      // Cancelling needs a confirmation step that isn't
                      // designed yet.
                      // There is no confirmation in the design, and nothing to
                      // cancel until bookings come from the API.
                      onPressed: () => showNotAvailable(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
