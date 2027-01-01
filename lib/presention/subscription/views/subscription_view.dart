import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../../api/subscription/usage.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/l10n/count_text.dart';
import '../../checkout/views/checkout_parts.dart';
import '../../checkout/views_model/subscribed_args.dart';
import '../../profile/views/back_to_profile.dart';
import '../views_model/purchase_status.dart';
import '../views_model/subscription_cubit.dart';
import '../views_model/subscription_intent.dart';
import '../views_model/subscription_plan.dart';
import '../views_model/subscription_state.dart';
import 'billing_toggle.dart';
import 'plan_card.dart';

/// S12 · Subscription / Plans.
///
/// Four plans in one scrolling list (Free, Basic, Plus, Pro) under a billing
/// period toggle, then the payment footer. Plus is the most popular one.
/// Prices and buttons follow the toggle; Pro isn't sold weekly.
///
/// A paid plan's button opens Google Play's own sheet. The subscribed screen
/// opens once the backend verified the purchase. If the payment failed the user
/// is back here, with a message pinned at the bottom; closing the sheet says
/// nothing. A subscriber's new plan or period replaces the current one; the one
/// they already have opens the subscribed screen.
class SubscriptionView extends StatelessWidget {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubscriptionCubit(getIt<SubscriptionRepository>())
        ..doIntent(intent: const LoadPricesIntent()),
      child: const _SubscriptionBody(),
    );
  }
}

class _SubscriptionBody extends StatelessWidget {
  const _SubscriptionBody();

  /// Figma: 14px between the cards.
  static const double _cardGap = 14;

  static String _priceLabel(
    BuildContext context,
    SubscriptionPlan plan,
    BillingPeriod period,
  ) {
    if (plan.isFree) return LocaleKeys.subscriptionPriceFree.tr();
    final price = plan.priceFor(period);
    if (price == null) return LocaleKeys.subscriptionPriceUnavailable.tr();
    final amount = context.localDigits('$price');
    final key = switch (period) {
      BillingPeriod.weekly => LocaleKeys.subscriptionPriceWeekly,
      BillingPeriod.monthly => LocaleKeys.subscriptionPriceMonthly,
      BillingPeriod.yearly => LocaleKeys.subscriptionPriceYearly,
    };
    return key.tr(args: [amount]);
  }

  static String _buttonLabel(
    BuildContext context,
    SubscriptionPlan plan,
    BillingPeriod period,
  ) {
    if (plan.isFree) return LocaleKeys.subscriptionCtaFree.tr();
    final name = plan.nameKey.tr();
    final price = plan.priceFor(period);
    // No price to announce when the plan isn't sold on this period.
    if (price == null) {
      return LocaleKeys.subscriptionCtaPaidNoPrice.tr(args: [name]);
    }
    final unit = switch (period) {
      BillingPeriod.weekly => LocaleKeys.subscriptionCtaWeek,
      BillingPeriod.monthly => LocaleKeys.subscriptionCtaMonth,
      BillingPeriod.yearly => LocaleKeys.subscriptionCtaYear,
    };
    return LocaleKeys.subscriptionCtaPaid.tr(
      args: [name, context.localDigits('$price'), unit.tr()],
    );
  }

  static void _choose(
    BuildContext context,
    SubscriptionPlan plan,
    BillingPeriod period,
  ) {
    if (getIt<SubscriptionRepository>().alreadyHas(plan.id, period)) {
      Navigator.of(context).pushNamed(RouteNames.subscribed);
      return;
    }
    context
        .read<SubscriptionCubit>()
        .doIntent(intent: BuyPlanIntent(plan: plan.id));
  }

  /// Nothing to buy: closes the plans. Someone with a paid plan would have to
  /// cancel it first, so they go to their subscription, which has that.
  static void _continueFree(BuildContext context) {
    if (getIt<SubscriptionRepository>().activeSubscription != null) {
      Navigator.of(context).pushNamed(RouteNames.subscribed);
      return;
    }
    backToProfile(context);
  }

  /// The purchase message, if there is one.
  static Widget? _notice(PurchaseStatus status) => switch (status) {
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

  /// A card line in words, with its numbers in the language's digits.
  static PlanCardLine _line(BuildContext context, PlanFeature feature) =>
      PlanCardLine(
        feature.key.tr(
          args: [for (final n in feature.numbers) context.localDigits('$n')],
        ),
        included: feature.included,
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final cubit = context.read<SubscriptionCubit>();
    final period = context.select((SubscriptionCubit c) => c.state.period);
    final catalogue =
        context.select((SubscriptionCubit c) => c.state.catalogue);
    final notice = _notice(
      context.select((SubscriptionCubit c) => c.state.purchase),
    );
    // The pinned message already keeps clear of the system bar.
    final bottomInset =
        notice == null ? MediaQuery.paddingOf(context).bottom : 0.0;

    return BlocListener<SubscriptionCubit, SubscriptionState>(
      listenWhen: (a, b) =>
          a.purchase != b.purchase && b.purchase == PurchaseStatus.subscribed,
      listener: (context, state) => Navigator.of(context).pushReplacementNamed(
        RouteNames.subscribed,
        arguments: SubscribedArgs(
          state.subscription!,
          restored: state.restored,
        ),
      ),
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                TcAppBar(
                  title: LocaleKeys.subscriptionAppBarTitle.tr(),
                  // Back goes to Profile, however this screen was opened.
                  onBack: () => backToProfile(context),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      // The sides don't grow with large text, which needs
                      // the width.
                      TcSpacing.s24 * math.min(1, scale),
                      TcSpacing.s16 * scale,
                      TcSpacing.s24 * math.min(1, scale),
                      TcSpacing.s24 * scale + bottomInset,
                    ),
                    child: TcContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            LocaleKeys.subscriptionHeader.tr(),
                            style: text.bodyLarge.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          if (getIt<SubscriptionRepository>().trialEndsOn
                              case final end?) ...[
                            SizedBox(height: TcSpacing.s16 * scale),
                            CheckoutNotice(
                              kind: CheckoutNoticeKind.info,
                              message: LocaleKeys.trialLeft.tr(
                                args: [
                                  countText(
                                    context,
                                    CountUnit.day,
                                    trialDaysLeft(end),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          SizedBox(height: TcSpacing.s16 * scale),
                          BillingToggle(
                            selected: period,
                            onChanged: (value) => cubit.doIntent(
                              intent: SelectBillingPeriodIntent(period: value),
                            ),
                          ),
                          SizedBox(height: TcSpacing.s16 * scale),
                          for (final plan in catalogue.plans) ...[
                            if (plan != catalogue.plans.first)
                              SizedBox(height: _cardGap * scale),
                            PlanCard(
                              key: ValueKey(plan.id),
                              name: plan.nameKey.tr(),
                              tagline: plan.taglineKey.tr(),
                              price: _priceLabel(context, plan, period),
                              priceSemanticLabel: plan.isAvailable(period)
                                  ? null
                                  : LocaleKeys
                                      .subscriptionPriceUnavailableSemantics
                                      .tr(),
                              features: [
                                for (final f in plan.features)
                                  _line(context, f),
                              ],
                              badge: plan.mostPopular
                                  ? LocaleKeys.subscriptionMostPopular.tr()
                                  : null,
                              highlighted: plan.mostPopular,
                              enabled: plan.isAvailable(period),
                              buttonLabel: _buttonLabel(context, plan, period),
                              onPressed: plan.isFree
                                  ? () => _continueFree(context)
                                  : () => _choose(context, plan, period),
                            ),
                          ],
                          SizedBox(height: TcSpacing.s24 * scale),
                          Text(
                            LocaleKeys.subscriptionFooter.tr(),
                            textAlign: TextAlign.center,
                            style: text.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (notice != null)
                  TcStickyActions(child: TcContentWidth(child: notice)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
