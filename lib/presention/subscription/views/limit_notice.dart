import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../api/subscription/usage.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../checkout/views/checkout_parts.dart';

/// Says that the user has reached [limit], over the bottom of whatever screen
/// they are on. It stays until they open the plans or close it.
///
/// For the feature that gets the backend's "limit reached" answer. None calls
/// the backend yet.
void showLimitNotice(BuildContext context, LimitReached limit) {
  final colors = context.tcColors;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: colors.bgCanvas,
        elevation: 0,
        // Not on a timer: some people need long to read it.
        duration: const Duration(days: 1),
        showCloseIcon: true,
        closeIconColor: colors.textPrimary,
        content: TcContentWidth(
          child: LimitNotice(
            limit: limit,
            onSeePlans: () {
              messenger.hideCurrentSnackBar();
              navigator.pushNamed(RouteNames.subscription);
            },
          ),
        ),
      ),
    );
}

/// "You've used all your {limit}. Renews {when}" with "See plans".
class LimitNotice extends StatelessWidget {
  const LimitNotice({super.key, required this.limit, required this.onSeePlans});

  final LimitReached limit;
  final VoidCallback onSeePlans;

  static String _message(BuildContext context, LimitReached limit) {
    final name = switch (limit.kind) {
      LimitKind.imagesToday => LocaleKeys.limitImagesToday,
      LimitKind.imagesMonth => LocaleKeys.limitImagesMonth,
      LimitKind.speechMonth => LocaleKeys.limitSpeechMonth,
      LimitKind.commandsToday => LocaleKeys.limitCommandsToday,
    }
        .tr();
    final monthly = limit.kind == LimitKind.imagesMonth ||
        limit.kind == LimitKind.speechMonth;
    final date = limit.renewsOn;
    // Without a date a monthly limit says nothing about when it renews.
    final when = !monthly
        ? LocaleKeys.limitRenewsTomorrow.tr()
        : date == null
            ? null
            : LocaleKeys.limitRenewsOn.tr(
                args: [
                  context.localDigits(
                    DateFormat.yMMMMd(context.locale.toString()).format(date),
                  ),
                ],
              );
    return [
      '${LocaleKeys.limitTitle.tr(args: [name])}.',
      if (when != null) '${LocaleKeys.limitRenews.tr(args: [when])}.',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) => CheckoutNotice(
        kind: CheckoutNoticeKind.info,
        message: _message(context, limit),
        actionLabel: LocaleKeys.subscribedSeePlans.tr(),
        onAction: onSeePlans,
      );
}
