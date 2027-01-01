import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../home/views/back_to_home.dart';
import '../../payment_data/payment_amount_format.dart';
import '../../payment_data/payment_route_args.dart';

/// "All done": shown after the Fawry code has been given out.
///
/// A check in a circle, the thanks, and a card with the amount, method, date
/// and reference; Done and View receipt are pinned below.
///
/// The amount, method and date come from [args] (without them, the design's
/// sample and placeholders). The reference shows the design's placeholder
/// until payments come from an API.
///
/// Done, the app bar's back arrow and the system Back all leave the payment
/// flow for Home, closing Payment and Service complete with it, so the trip
/// can't be paid for twice. View receipt has no screen yet, and says so.
class PaymentDoneView extends StatelessWidget {
  const PaymentDoneView({super.key, this.args});

  final PaymentDoneArgs? args;

  /// "January 1, 2027 4:30 PM", in the app language.
  String? _paidAt(BuildContext context) {
    final paidAt = args?.paidAt;
    if (paidAt == null) return null;
    final format = DateFormat.yMMMMd(context.locale.toString()).add_jm();
    return context.localDigits(format.format(paidAt));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) backToHome(context);
      },
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: c.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      TcAppBar(
                        title: LocaleKeys.paymentAppBarTitle.tr(),
                        onBack: () => backToHome(context),
                        focusTitle: false,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                          ),
                          child: TcContentWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: ExcludeSemantics(
                                    child: Container(
                                      width: TcStatusMessage.circleSize * scale,
                                      height:
                                          TcStatusMessage.circleSize * scale,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: c.bgSurfaceRaised,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: c.textSuccess,
                                          width: TcBorders.medium,
                                        ),
                                      ),
                                      child: TcIcon(
                                        AppIcons.check,
                                        size: TcSizes.iconTile * scale,
                                        color: c.textSuccess,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: TcSpacing.s16 * scale),
                                TcFocusOnOpen(
                                  child: Text(
                                    LocaleKeys.paymentDoneTitle.tr(),
                                    textAlign: TextAlign.center,
                                    style: t.titleLarge.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                SizedBox(height: TcSpacing.s8 * scale),
                                Text(
                                  LocaleKeys.paymentDoneMessage.tr(),
                                  textAlign: TextAlign.center,
                                  style: t.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                                SizedBox(height: TcSpacing.s24 * scale),
                                _PaymentDetailsCard(
                                  rows: [
                                    (
                                      LocaleKeys.paymentDoneAmountLabel.tr(),
                                      args?.amount.text(context) ??
                                          '${LocaleKeys.paymentTotalAmount.tr()} '
                                              '${LocaleKeys.paymentCurrency.tr()}',
                                    ),
                                    (
                                      LocaleKeys.paymentDoneMethodLabel.tr(),
                                      args?.methodLabel ??
                                          LocaleKeys.paymentDoneMethodValue
                                              .tr(),
                                    ),
                                    (
                                      LocaleKeys.paymentDoneDateLabel.tr(),
                                      _paidAt(context) ??
                                          LocaleKeys.paymentDoneDateValue.tr(),
                                    ),
                                    (
                                      LocaleKeys.paymentDoneReferenceLabel.tr(),
                                      LocaleKeys.paymentDoneReferenceValue.tr(),
                                    ),
                                  ],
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
                    spacing: TcSpacing.s12 * scale,
                    children: [
                      TcButton(
                        label: LocaleKeys.paymentDone.tr(),
                        onPressed: () => backToHome(context),
                      ),
                      // There is no receipt screen yet.
                      TcButton(
                        label: LocaleKeys.paymentDoneViewReceipt.tr(),
                        variant: TcButtonVariant.secondary,
                        onPressed: () => showNotAvailable(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The raised card of label and value pairs: each row reads as one line.
class _PaymentDetailsCard extends StatelessWidget {
  const _PaymentDetailsCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        // The sides don't grow with large text, which needs the width.
        horizontal: TcSpacing.s16 * math.min(1, scale),
        vertical: TcSpacing.s8 * scale,
      ),
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: TcRadius.mdAll,
        border: Border.all(color: c.borderSubtle, width: TcBorders.regular),
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            MergeSemantics(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: TcSpacing.s8 * scale,
                ),
                child: TcWordRow(
                  gap: TcSpacing.s12 * scale,
                  stackedGap: TcSpacing.s4 * scale,
                  maxTextShare: .5,
                  whenStacked: TcWordRowTrailing.belowEnd,
                  trailing: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: t.caption.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(
                    label,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
