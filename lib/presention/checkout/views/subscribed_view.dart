import 'dart:math' as math;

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

/// "You're subscribed to {plan}": the full screen after the backend verified
/// the purchase. A check in a ring, the title and a line under it, the plan,
/// the amount and the next renewal (all from the backend's answer), how to
/// manage it, then "Start using the app".
///
/// The sizes below are the design's own where no token has that value.
class SubscribedView extends StatelessWidget {
  const SubscribedView({super.key, required this.args});

  final SubscribedArgs args;

  static const double _barHeight = 64;
  static const double _margin = 22;
  static const double _checkGap = 26;
  static const double _checkIcon = 44;
  static const double _titleGap = 11;
  static const double _detailsGap = 25;
  static const double _bottomGap = 28;

  static String _priceLine(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscriptionPriceWeekly,
        BillingPeriod.monthly => LocaleKeys.subscriptionPriceMonthly,
        BillingPeriod.yearly => LocaleKeys.subscriptionPriceYearly,
      };

  static String _periodName(BillingPeriod period) => switch (period) {
        BillingPeriod.weekly => LocaleKeys.subscribedWeekly,
        BillingPeriod.monthly => LocaleKeys.subscribedMonthly,
        BillingPeriod.yearly => LocaleKeys.subscribedYearly,
      }
          .tr();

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

    return TcSystemUiRegion(
      child: PopScope(
        // The purchase is done: back doesn't return to the plans.
        canPop: false,
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      // An app bar without a back button: there is nothing to
                      // go back to.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: _barHeight * scale,
                        ),
                        child: Center(
                          heightFactor: 1,
                          child: Semantics(
                            header: true,
                            child: Text(
                              LocaleKeys.subscriptionAppBarTitle.tr(),
                              textAlign: TextAlign.center,
                              style: text.titleMedium.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            _margin * scale,
                            _checkGap * scale,
                            _margin * scale,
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
                                      decoration: BoxDecoration(
                                        color: colors.bgSurfaceRaised,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.textSuccess,
                                          width: TcBorders.medium,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: TcIcon(
                                        AppIcons.check,
                                        size: _checkIcon,
                                        color: colors.textSuccess,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: _titleGap * scale),
                                // A live region: read out as soon as the
                                // screen opens.
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    LocaleKeys.subscribedTitle
                                        .tr(args: [planName]),
                                    textAlign: TextAlign.center,
                                    style: text.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                SizedBox(height: TcSpacing.s8 * scale),
                                Text(
                                  args.restored
                                      ? LocaleKeys.checkoutRestored.tr()
                                      : LocaleKeys.subscribedActive.tr(),
                                  textAlign: TextAlign.center,
                                  style: text.bodyMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: _detailsGap * scale),
                                SubscribedDetails(
                                  rows: [
                                    (
                                      LocaleKeys.subscribedPlanLabel.tr(),
                                      LocaleKeys.subscribedPlanValue.tr(
                                        args: [
                                          planName,
                                          _periodName(sub.period),
                                        ],
                                      ),
                                    ),
                                    (LocaleKeys.subscribedAmount.tr(), price),
                                    (
                                      LocaleKeys.subscribedNextRenewal.tr(),
                                      date,
                                    ),
                                  ],
                                ),
                                SizedBox(height: TcSpacing.s16 * scale),
                                const _ManageNote(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Not TcStickyActions: the design has no line above the button.
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  _margin * scale,
                  TcSpacing.s16 * scale,
                  _margin * scale,
                  // From the screen's edge, and always clear of the system bar.
                  math.max(
                    _bottomGap * scale,
                    MediaQuery.paddingOf(context).bottom + TcSpacing.s4,
                  ),
                ),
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

/// The outlined card both blocks sit on.
class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.child, this.minHeight = 0});

  final EdgeInsetsGeometry padding;
  final double minHeight;
  final Widget child;

  static const double _radius = 17;
  static const double _border = 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: colors.borderSubtle, width: _border),
      ),
      child: child,
    );
  }
}

/// Plan, amount and next renewal: a quiet label at the start, a bold value at
/// the end. Each row is read as one line, "Plan, Pro, monthly".
class SubscribedDetails extends StatelessWidget {
  const SubscribedDetails({super.key, required this.rows});

  /// Label, then value.
  final List<(String, String)> rows;

  static const double _rowHeight = 39;
  static const double _horizontal = 18;
  static const double _vertical = 7;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return _Card(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: _horizontal * scale,
        vertical: _vertical * scale,
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            Semantics(
              label: '$label, $value',
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _rowHeight * scale),
                // The value moves under its label when large text leaves no
                // room beside it.
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runAlignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: TcSpacing.s16 * scale,
                    children: [
                      Text(
                        label,
                        style: text.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        value,
                        style: text.labelMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "You can manage or cancel anytime in Subscriptions on Google Play."
class _ManageNote extends StatelessWidget {
  const _ManageNote();

  static const double _minHeight = 72;
  static const double _icon = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return _Card(
      minHeight: _minHeight * scale,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s16 * scale,
        vertical: TcSpacing.s12 * scale,
      ),
      child: Row(
        spacing: TcSpacing.s12 * scale,
        children: [
          TcIcon(AppIcons.clock, size: _icon, color: colors.bgBrand),
          Expanded(
            child: Text(
              LocaleKeys.subscribedManage.tr(),
              style: context.tcText.caption.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
