import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../subscription/views_model/subscription_plan.dart';
import '../views_model/checkout_args.dart';
import '../views_model/checkout_cubit.dart';
import '../views_model/checkout_state.dart';
import 'checkout_parts.dart';

/// "Subscription summary": the last look before buying a plan.
///
/// The plan, the billing period, the price and the renewal date, and the
/// Subscribe button pinned below. There is no payment method to pick: Google
/// Play shows its own sheet when the user subscribes.
///
/// UI only for now: Subscribe does not start the purchase yet.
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

  static String _periodName(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionPeriodWeekly,
        BillingPeriod.monthly => LocaleKeys.subscriptionPeriodMonthly,
        BillingPeriod.yearly => LocaleKeys.subscriptionPeriodYearly,
      }
          .tr();

  static String _priceLine(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionPriceWeekly,
        BillingPeriod.monthly => LocaleKeys.subscriptionPriceMonthly,
        BillingPeriod.yearly => LocaleKeys.subscriptionPriceYearly,
      };

  static String _periodUnit(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionCtaWeek,
        BillingPeriod.monthly => LocaleKeys.subscriptionCtaMonth,
        BillingPeriod.yearly => LocaleKeys.subscriptionCtaYear,
      }
          .tr();

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: BlocBuilder<CheckoutCubit, CheckoutState>(
          builder: (context, state) {
            final name = state.plan.nameKey.tr();
            final price = context.localDigits('${state.priceEgp}');
            final date = context.localDigits(
              DateFormat.yMMMMd(context.locale.toString())
                  .format(state.renewalDate),
            );
            // What a screen reader says for the button: the whole offer.
            final offer = LocaleKeys.subscriptionCtaPaid.tr(
              args: [name, price, _periodUnit(state.period)],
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
                              child: CheckoutSummaryCard(
                                rows: [
                                  CheckoutSummaryRow(
                                    label: LocaleKeys.checkoutPlanLabel.tr(),
                                    value: name,
                                  ),
                                  CheckoutSummaryRow(
                                    label: LocaleKeys.subscriptionBillingPeriod
                                        .tr(),
                                    value: _periodName(state.period),
                                  ),
                                  CheckoutSummaryRow(
                                    label: LocaleKeys.checkoutPriceLabel.tr(),
                                    value: _priceLine(state.period).tr(
                                      args: [price],
                                    ),
                                  ),
                                  CheckoutSummaryRow(
                                    label: LocaleKeys.checkoutRenewalLabel.tr(),
                                    value: date,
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
                    child: Semantics(
                      button: true,
                      label: offer,
                      excludeSemantics: true,
                      // Buying is not wired yet: nothing happens.
                      onTap: () {},
                      child: TcButton(
                        label: LocaleKeys.checkoutSubscribe.tr(),
                        onPressed: () {},
                      ),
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
