import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../../api/subscription/usage.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/count_text.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../checkout/views/checkout_parts.dart';
import '../../subscription/views_model/subscription_plan.dart';
import '../views_model/my_subscription_cubit.dart';
import '../views_model/my_subscription_intent.dart';
import '../views_model/my_subscription_state.dart';
import 'usage_parts.dart';

/// "My subscription": the plan, when it renews and what is left.
///
/// Every limit says its period (today or this month). The numbers are the
/// backend's; the app only displays them.
class MySubscriptionView extends StatelessWidget {
  const MySubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MySubscriptionCubit(getIt<SubscriptionRepository>())
        ..doIntent(intent: const LoadUsageIntent()),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  static String _date(BuildContext context, DateTime date) =>
      context.localDigits(
        DateFormat.yMMMMd(context.locale.toString()).format(date),
      );

  static String _extraText(BuildContext context, ExtraBalance extra) {
    final parts = [
      if (extra.images > 0) countText(context, CountUnit.image, extra.images),
      if (extra.speechMinutes > 0)
        countText(context, CountUnit.minute, extra.speechMinutes),
    ];
    return LocaleKeys.mySubscriptionExtraBalance.tr(
      args: [parts.join(' + '), _date(context, extra.validUntil)],
    );
  }

  /// Whole days left in the trial, at least one while it runs.
  static int _trialDays(DateTime end) {
    final left = end.difference(DateTime.now()).inHours;
    return left <= 24 ? 1 : (left / 24).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: BlocBuilder<MySubscriptionCubit, MySubscriptionState>(
          builder: (context, state) {
            final usage = state.usage;
            final plan = usage == null
                ? null
                : SubscriptionCatalogue.plans
                    .firstWhere((p) => p.id == usage.plan);
            return Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        TcAppBar(title: LocaleKeys.mySubscriptionTitle.tr()),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              TcSpacing.s24 * scale,
                              TcSpacing.s8 * scale,
                              TcSpacing.s24 * scale,
                              TcSpacing.s24 * scale,
                            ),
                            child: TcContentWidth(
                              child: usage == null || plan == null
                                  ? const SizedBox.shrink()
                                  : Column(
                                      spacing: TcSpacing.s16 * scale,
                                      children: [
                                        if (usage.trialEndsOn case final end?)
                                          CheckoutNotice(
                                            kind: CheckoutNoticeKind.info,
                                            message: LocaleKeys.trialLeft.tr(
                                              args: [
                                                countText(
                                                  context,
                                                  CountUnit.day,
                                                  _trialDays(end),
                                                ),
                                              ],
                                            ),
                                          ),
                                        UsageCard(
                                          children: [
                                            UsageLine(
                                              plan.nameKey.tr(),
                                              strong: true,
                                            ),
                                            UsageLine(
                                              LocaleKeys.mySubscriptionRenewsOn
                                                  .tr(
                                                args: [
                                                  _date(
                                                    context,
                                                    usage.renewsOn,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        UsageCard(
                                          children: [
                                            UsageLine(
                                              LocaleKeys.mySubscriptionLeftToday
                                                  .tr(
                                                args: [
                                                  countText(
                                                    context,
                                                    CountUnit.image,
                                                    usage.imagesLeftToday,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            UsageLine(
                                              LocaleKeys.mySubscriptionLeftMonth
                                                  .tr(
                                                args: [
                                                  countText(
                                                    context,
                                                    CountUnit.image,
                                                    usage.imagesLeftMonth,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (usage.speechMinutesLeft
                                                case final minutes?)
                                              UsageLine(
                                                LocaleKeys
                                                    .mySubscriptionLeftMonth
                                                    .tr(
                                                  args: [
                                                    countText(
                                                      context,
                                                      CountUnit.minute,
                                                      minutes,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            UsageLine(
                                              LocaleKeys.mySubscriptionLeftToday
                                                  .tr(
                                                args: [
                                                  countText(
                                                    context,
                                                    CountUnit.voiceCommand,
                                                    usage
                                                        .voiceCommandsLeftToday,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (usage.extra case final extra?
                                            when !extra.isEmpty)
                                          UsageCard(
                                            children: [
                                              UsageLine(
                                                _extraText(context, extra),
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
                      spacing: TcSpacing.s12 * scale,
                      children: [
                        if (plan?.canTopUp ?? false)
                          TcButton(
                            label: LocaleKeys.mySubscriptionAddBalance.tr(),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.topUp),
                          ),
                        TcButton(
                          label: LocaleKeys.mySubscriptionSeePlans.tr(),
                          variant: (plan?.canTopUp ?? false)
                              ? TcButtonVariant.secondary
                              : TcButtonVariant.primary,
                          onPressed: () => Navigator.of(context)
                              .pushNamed(RouteNames.subscription),
                        ),
                      ],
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
