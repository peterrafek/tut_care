import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../../core/di/di.dart';
import '../../../core/billing/billing_service.dart' show SubscriptionChange;
import '../../../core/router/route_names.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../subscription/views_model/subscription_plan.dart';
import '../views_model/checkout_args.dart';
import '../views_model/checkout_cubit.dart';
import '../views_model/checkout_intent.dart';
import '../views_model/checkout_state.dart';
import '../views_model/subscribed_args.dart';
import 'checkout_parts.dart';

/// "Subscription summary": the last look before buying a plan.
///
/// The plan, the billing period, the price and the renewal date, and the
/// Subscribe button pinned below. There is no payment method to pick: Google
/// Play shows its own sheet when the user subscribes.
///
/// Subscribe opens Google Play's own sheet. While the backend checks the
/// purchase the button waits; the plan is active only after that, and then the
/// subscribed screen replaces this one. If the user closes the sheet nothing
/// is said.
class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key, required this.args});

  final CheckoutArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CheckoutCubit(
        args,
        repository: getIt<SubscriptionRepository>(),
      ),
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

  static void _subscribe(BuildContext context) =>
      context.read<CheckoutCubit>().doIntent(intent: const SubscribeIntent());

  static String _title(CheckoutState state, String planName) =>
      switch (state.change) {
        SubscriptionChange.upgrade =>
          LocaleKeys.upgradeTitle.tr(args: [planName]),
        SubscriptionChange.downgrade =>
          LocaleKeys.downgradeTitle.tr(args: [planName]),
        null => LocaleKeys.checkoutAppBarTitle.tr(),
      };

  /// What changes when this replaces the current plan: an upgrade starts at
  /// once; a downgrade starts when the current period ends, without a refund.
  static Widget? _changeNote(
    BuildContext context,
    CheckoutState state,
    String planName,
  ) =>
      switch (state.change) {
        SubscriptionChange.upgrade => CheckoutNotice(
            kind: CheckoutNoticeKind.info,
            message: LocaleKeys.upgradeNote.tr(),
          ),
        SubscriptionChange.downgrade => CheckoutNotice(
            kind: CheckoutNoticeKind.info,
            message: LocaleKeys.downgradeNote.tr(
              args: [
                context.localDigits(
                  DateFormat.yMMMMd(context.locale.toString())
                      .format(state.currentRenewsOn ?? state.renewalDate),
                ),
                planName,
              ],
            ),
          ),
        null => null,
      };

  /// The purchase message, if there is one. Closing the Google Play sheet
  /// (status idle) says nothing.
  static Widget? _notice(CheckoutState state) => switch (state.status) {
        PurchaseStatus.idle || PurchaseStatus.subscribed => null,
        PurchaseStatus.confirming => CheckoutNotice(
            kind: CheckoutNoticeKind.info,
            message: LocaleKeys.checkoutConfirming.tr(),
          ),
        PurchaseStatus.pending => CheckoutNotice(
            kind: CheckoutNoticeKind.info,
            message: LocaleKeys.checkoutPending.tr(),
          ),
        PurchaseStatus.failed => CheckoutNotice(
            kind: CheckoutNoticeKind.error,
            message: LocaleKeys.checkoutFailed.tr(),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: BlocConsumer<CheckoutCubit, CheckoutState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: (context, state) {
            if (state.status == PurchaseStatus.subscribed) {
              Navigator.of(context).pushReplacementNamed(
                RouteNames.subscribed,
                arguments: SubscribedArgs(
                  state.subscription!,
                  restored: state.restored,
                ),
              );
            }
          },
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
                        TcAppBar(title: _title(state, name)),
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
                                spacing: TcSpacing.s16 * scale,
                                children: [
                                  CheckoutSummaryCard(
                                    rows: [
                                      CheckoutSummaryRow(
                                        label:
                                            LocaleKeys.checkoutPlanLabel.tr(),
                                        value: name,
                                      ),
                                      CheckoutSummaryRow(
                                        label: LocaleKeys
                                            .subscriptionBillingPeriod
                                            .tr(),
                                        value: _periodName(state.period),
                                      ),
                                      CheckoutSummaryRow(
                                        label:
                                            LocaleKeys.checkoutPriceLabel.tr(),
                                        value: _priceLine(state.period).tr(
                                          args: [price],
                                        ),
                                      ),
                                      CheckoutSummaryRow(
                                        label: LocaleKeys.checkoutRenewalLabel
                                            .tr(),
                                        value: date,
                                      ),
                                    ],
                                  ),
                                  // ignore: use_null_aware_elements
                                  if (_changeNote(context, state, name)
                                      case final note?)
                                    note,
                                  // ignore: use_null_aware_elements
                                  if (_notice(state) case final notice?) notice,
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
                      onTap: state.busy ? null : () => _subscribe(context),
                      child: TcButton(
                        label: LocaleKeys.checkoutSubscribe.tr(),
                        loading: state.busy,
                        onPressed: () => _subscribe(context),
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
