import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../subscription/views_model/subscription_plan.dart';
import '../views_model/subscribed_args.dart';
import 'checkout_parts.dart';

/// "You're subscribed to {plan}": the full screen after the backend verified
/// the purchase. A check icon, the title, the plan, the price and the next
/// renewal (the date comes from the backend), then "Start using the app".
///
/// There is no payment method row: Google Play doesn't tell the app which card
/// was used.
class SubscribedView extends StatelessWidget {
  const SubscribedView({super.key, required this.args});

  final SubscribedArgs args;

  static String _priceLine(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionPriceWeekly,
        BillingPeriod.monthly => LocaleKeys.subscriptionPriceMonthly,
        BillingPeriod.yearly => LocaleKeys.subscriptionPriceYearly,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final sub = args.subscription;
    final plan =
        SubscriptionCatalogue.plans.firstWhere((p) => p.id == sub.plan);
    final planName = plan.nameKey.tr();
    final price = _priceLine(sub.period).tr(
      args: [context.localDigits('${sub.priceEgp}')],
    );
    final date = context.localDigits(
      DateFormat.yMMMMd(context.locale.toString()).format(sub.renewsOn),
    );
    final title = LocaleKeys.subscribedTitle.tr(args: [planName]);

    return TcSystemUiRegion(
      child: PopScope(
        // The purchase is done: back doesn't return to the summary.
        canPop: false,
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: TcSpacing.s24 * scale,
                        vertical: TcSpacing.s24 * scale,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: box.maxHeight - 2 * TcSpacing.s24 * scale,
                        ),
                        child: Center(
                          child: TcContentWidth(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: TcSpacing.s24 * scale,
                              children: [
                                Center(
                                  child: ExcludeSemantics(
                                    child: Container(
                                      width: TcStatusMessage.circleSize * scale,
                                      height:
                                          TcStatusMessage.circleSize * scale,
                                      decoration: BoxDecoration(
                                        color: colors.bgSuccessSubtle,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: TcIcon(
                                        AppIcons.check,
                                        size: TcSizes.iconTile,
                                        color: colors.textSuccess,
                                      ),
                                    ),
                                  ),
                                ),
                                // A live region: read out as soon as the
                                // screen opens.
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: text.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (args.restored)
                                  CheckoutNotice(
                                    kind: CheckoutNoticeKind.success,
                                    message: LocaleKeys.checkoutRestored.tr(),
                                  ),
                                CheckoutSummaryCard(
                                  rows: [
                                    CheckoutSummaryRow(
                                      label: LocaleKeys.checkoutPlanLabel.tr(),
                                      value: planName,
                                    ),
                                    CheckoutSummaryRow(
                                      label: LocaleKeys.checkoutPriceLabel.tr(),
                                      value: price,
                                    ),
                                    CheckoutSummaryRow(
                                      label:
                                          LocaleKeys.subscribedNextRenewal.tr(),
                                      value: date,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              TcStickyActions(
                child: TcContentWidth(
                  child: TcButton(
                    label: LocaleKeys.subscribedStart.tr(),
                    onPressed: () => Navigator.of(context)
                        .pushNamedAndRemoveUntil(RouteNames.home, (_) => false),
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
