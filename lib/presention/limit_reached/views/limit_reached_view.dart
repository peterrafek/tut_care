import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../api/subscription/subscription_plan.dart';
import '../../../api/subscription/subscription_repository.dart';
import '../../../api/subscription/usage.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/limit_reached_args.dart';

/// "You've used all your {limit}": shown when the backend says a limit is
/// used up. It says when the limit renews and offers extra balance (for
/// plans that can be topped up) and the plans. A screen reader announces it
/// as soon as it opens.
class LimitReachedView extends StatefulWidget {
  const LimitReachedView({super.key, required this.args});

  final LimitReachedArgs args;

  @override
  State<LimitReachedView> createState() => _LimitReachedViewState();
}

class _LimitReachedViewState extends State<LimitReachedView> {
  static const double _icon = 40;

  String _limitName() => switch (widget.args.kind) {
        LimitKind.imagesToday => LocaleKeys.limitImagesToday,
        LimitKind.imagesMonth => LocaleKeys.limitImagesMonth,
        LimitKind.speechMonth => LocaleKeys.limitSpeechMonth,
        LimitKind.commandsToday => LocaleKeys.limitCommandsToday,
      }
          .tr();

  String _renews() {
    final date = widget.args.renewsOn;
    final isMonthly = widget.args.kind == LimitKind.imagesMonth ||
        widget.args.kind == LimitKind.speechMonth;
    final when = isMonthly && date != null
        ? LocaleKeys.limitRenewsOn.tr(
            args: [
              context.localDigits(
                DateFormat.yMMMMd(context.locale.toString()).format(date),
              ),
            ],
          )
        : LocaleKeys.limitRenewsTomorrow.tr();
    return LocaleKeys.limitRenews.tr(args: [when]);
  }

  String _title() => LocaleKeys.limitTitle.tr(args: [_limitName()]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Say it as soon as the screen opens, without the user having to look.
    final text = '${_title()}. ${_renews()}';
    final direction = Directionality.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ignore: deprecated_member_use
      SemanticsService.announce(text, direction);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final canTopUp = SubscriptionCatalogue.plans
        .firstWhere((p) => p.id == getIt<SubscriptionRepository>().currentPlan)
        .canTopUp;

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
                    const TcAppBar(title: ''),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: TcStatusMessage(
                          icon: AppIcons.alert,
                          iconSize: _icon,
                          iconColor: colors.textWarning,
                          circleColor: colors.bgWarningSubtle,
                          title: _title(),
                          message: _renews(),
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
                    if (canTopUp)
                      TcButton(
                        label: LocaleKeys.limitAddBalance.tr(),
                        onPressed: () =>
                            Navigator.of(context).pushNamed(RouteNames.topUp),
                      ),
                    TcButton(
                      label: LocaleKeys.limitSeePlans.tr(),
                      variant: canTopUp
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
        ),
      ),
    );
  }
}
