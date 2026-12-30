import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/constans/app_images.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../payment/payment_method/views/payment_parts.dart';
import '../../subscription/views_model/subscription_plan.dart';
import '../views_model/checkout_args.dart';
import '../views_model/checkout_cubit.dart';
import '../views_model/checkout_intent.dart';
import '../views_model/checkout_state.dart';
import 'checkout_parts.dart';

/// "Checkout": the last step of buying a plan.
///
/// A summary (plan, total, renewal), the two ways to pay (Visa, Fawry) as
/// radio rows, the refund note, and the Pay button pinned below. Visa is
/// selected to begin with. Fawry is paid with a code and renewed by hand, so
/// the "Renewal" line, which is about automatic renewal, is left out for it.
///
/// UI only: the Pay button makes no payment yet (the payment provider isn't
/// connected).
class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key, required this.args});

  final CheckoutArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CheckoutCubit(args),
      child: const _CheckoutBody(),
    );
  }
}

class _CheckoutBody extends StatelessWidget {
  const _CheckoutBody();

  /// Figma: the stacked groups are 16 apart, a heading is 8 above its rows.
  static const double _groupGap = TcSpacing.s16;
  static const double _tightGap = TcSpacing.s8;

  static String _period(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.checkoutPeriodWeekly,
        BillingPeriod.monthly => LocaleKeys.checkoutPeriodMonthly,
        BillingPeriod.yearly => LocaleKeys.checkoutPeriodYearly,
      }
          .tr();

  static String _renewEvery(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.checkoutRenewWeekly,
        BillingPeriod.monthly => LocaleKeys.checkoutRenewMonthly,
        BillingPeriod.yearly => LocaleKeys.checkoutRenewYearly,
      }
          .tr();

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final cubit = context.read<CheckoutCubit>();

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: BlocBuilder<CheckoutCubit, CheckoutState>(
          builder: (context, state) {
            final price = state.price;
            final amount = price == null ? null : context.localDigits('$price');
            final currency = LocaleKeys.paymentCurrency.tr();

            void select(CheckoutMethod method) => cubit.doIntent(
                  intent: SelectCheckoutMethodIntent(method: method),
                );

            return Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        TcAppBar(title: LocaleKeys.checkoutAppBarTitle.tr()),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              TcSpacing.s24 * scale,
                              TcSpacing.s8 * scale,
                              TcSpacing.s24 * scale,
                              TcSpacing.s24 * scale,
                            ),
                            child: TcContentWidth(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CheckoutSummaryCard(
                                    rows: [
                                      CheckoutSummaryRow(
                                        label:
                                            LocaleKeys.checkoutPlanLabel.tr(),
                                        value: LocaleKeys.checkoutPlanValue.tr(
                                          args: [
                                            state.plan.nameKey.tr(),
                                            _period(state.period),
                                          ],
                                        ),
                                      ),
                                      if (amount != null)
                                        CheckoutSummaryRow(
                                          label: LocaleKeys.checkoutTotalLabel
                                              .tr(),
                                          value: '$amount $currency',
                                        ),
                                      if (state.autoRenews)
                                        CheckoutSummaryRow(
                                          label: LocaleKeys.checkoutRenewalLabel
                                              .tr(),
                                          value:
                                              LocaleKeys.checkoutRenewalVisa.tr(
                                            args: [_renewEvery(state.period)],
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: _groupGap * scale),
                                  PaymentSectionLabel(
                                    LocaleKeys.checkoutChooseMethod.tr(),
                                  ),
                                  SizedBox(height: _tightGap * scale),
                                  PaymentMethodTile(
                                    icon: AppIcons.creditCard,
                                    title: LocaleKeys.checkoutVisaTitle.tr(),
                                    subtitle:
                                        LocaleKeys.paymentVisaSubtitle.tr(),
                                    selected:
                                        state.method == CheckoutMethod.visa,
                                    onTap: () => select(CheckoutMethod.visa),
                                  ),
                                  SizedBox(height: _tightGap * scale),
                                  PaymentMethodTile(
                                    logo: Image.asset(
                                      AppImages.fawryLogo,
                                      fit: BoxFit.cover,
                                      excludeFromSemantics: true,
                                    ),
                                    title: LocaleKeys.paymentFawryTitle.tr(),
                                    subtitle:
                                        LocaleKeys.checkoutFawrySubtitle.tr(),
                                    selected:
                                        state.method == CheckoutMethod.fawry,
                                    onTap: () => select(CheckoutMethod.fawry),
                                  ),
                                  SizedBox(height: _groupGap * scale),
                                  CheckoutNote(
                                    text: LocaleKeys.checkoutCancelNote.tr(),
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
                    child: TcButton(
                      label: amount == null
                          ? LocaleKeys.checkoutAppBarTitle.tr()
                          : LocaleKeys.paymentPay.tr(args: [amount, currency]),
                      // No payment provider yet: nothing is charged.
                      onPressed: amount == null ? null : () {},
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
