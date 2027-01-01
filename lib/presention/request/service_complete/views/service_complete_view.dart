import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../payment/payment_data/payment_amount_format.dart';
import '../../../payment/payment_data/payment_route_args.dart';
import '../../../payment/payment_data/payment_service.dart';
import '../../report_sheet/views/report_sheet.dart';
import '../views_model/service_complete.dart';
import 'service_parts.dart';

/// C30 · Service complete · pay & rate.
///
/// Opened from the status card of C28 and from the "Service complete —
/// confirm payment" notification. Shows what was agreed, the rating, and the
/// continue-to-payment and report buttons pinned below. Continue opens
/// Payment with the trip's fare. Back returns to where it came from.
///
/// Until bookings come from the API, [service] defaults to the design's
/// sample.
class ServiceCompleteView extends StatelessWidget {
  const ServiceCompleteView({super.key, this.service});

  final ServiceComplete? service;

  /// Figma: space between the stacked parts.
  static const double _gap = TcSpacing.s16;

  /// Figma: space between the pay and report buttons.
  static const double _buttonGap = TcSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final service = this.service ?? ServiceComplete.designSample();
    // What the trip costs: the same amount goes on to Payment.
    final fare = getIt<PaymentService>().tripFare;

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
                    TcAppBar(
                      title: LocaleKeys.serviceCompleteAppBarTitle.tr(),
                    ),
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
                              CompletedChip(label: service.statusLabel),
                              Semantics(
                                header: true,
                                child: TcWholeWords(
                                  child: Text(
                                    service.title,
                                    style: text.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              ServiceDetailsCard(
                                priceLabel: service.priceLabel,
                                priceValue: service.priceValue,
                                timeLabel: service.timeLabel,
                                timeValue: service.timeValue,
                              ),
                              TcWholeWords(
                                child: Text(
                                  service.ratingQuestion,
                                  style: text.titleMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              // Figma: 18 under the question.
                              Padding(
                                padding: EdgeInsets.only(top: 2 * scale),
                                child: RatingStars(
                                  rating: service.rating,
                                  valueLabels: service.ratingValues,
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
                    // Opens Payment with the trip's fare.
                    TcButton(
                      label: LocaleKeys.serviceCompleteContinueToPayment.tr(
                        args: [fare.text(context)],
                      ),
                      onPressed: () => Navigator.of(context).pushNamed(
                        RouteNames.payment,
                        arguments: PaymentArgs(amount: fare),
                      ),
                    ),
                    TcButton(
                      label: service.reportLabel,
                      variant: TcButtonVariant.tertiary,
                      // C36 · Report or block sheet.
                      onPressed: () => showReportSheet(
                        context,
                        args: ReportSheetArgs.designSample(),
                      ),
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
