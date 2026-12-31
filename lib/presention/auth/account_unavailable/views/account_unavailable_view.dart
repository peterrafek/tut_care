import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../api/client/session_store.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/launch_destination.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Shown when the signed-in account has no screens in this app: a suspended
/// account, an assistant or admin account, or a cause the server did not
/// give. The copy differs by cause; the server's `statusReason` is shown
/// when it sends one.
///
/// The button signs out on this device and returns to Welcome (the session
/// listener navigates).
class AccountUnavailableView extends StatelessWidget {
  const AccountUnavailableView({
    super.key,
    required this.session,
    this.args = const AccountUnavailableArgs(),
  });

  final SessionStore session;
  final AccountUnavailableArgs args;

  /// Same icon size as the other alert outcomes.
  static const double _icon = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final reason = args.reason?.trim();
    final (title, message) = switch (args.issue) {
      AccountIssue.suspended => (
          LocaleKeys.accountUnavailableTitleSuspended.tr(),
          LocaleKeys.accountUnavailableMessageSuspended.tr(),
        ),
      AccountIssue.unsupportedRole => (
          LocaleKeys.accountUnavailableTitleRole.tr(),
          LocaleKeys.accountUnavailableMessageRole.tr(),
        ),
      AccountIssue.unknown => (
          LocaleKeys.accountUnavailableTitle.tr(),
          LocaleKeys.accountUnavailableMessage.tr(),
        ),
    };
    final shown = reason == null || reason.isEmpty
        ? message
        : '$message\n\n${LocaleKeys.accountUnavailableReason.tr(args: [
                reason
              ])}';

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: TcStatusMessage(
                  icon: AppIcons.alertLarge,
                  iconSize: _icon,
                  iconColor: colors.textWarning,
                  circleColor: colors.bgWarningSubtle,
                  title: title,
                  message: shown,
                  focusTitle: true,
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: TcButton(
                  label: LocaleKeys.accountUnavailableAction.tr(),
                  onPressed: session.endSession,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
