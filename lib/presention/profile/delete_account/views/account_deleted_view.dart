import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'account_circle.dart';

/// "Your account is deleted", after the backend confirmed it. The user is
/// already signed out; Done and the phone's Back both open Welcome.
class AccountDeletedView extends StatelessWidget {
  const AccountDeletedView({super.key});

  /// Design: the size of the check, and the longest line of the text.
  static const double _icon = 36;
  static const double _textWidth = 336;

  static void _done(BuildContext context) => Navigator.of(context)
      .pushNamedAndRemoveUntil(RouteNames.welcome, (_) => false);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    final message = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountCircle(
          icon: AppIcons.check,
          iconSize: _icon,
          color: colors.textSuccess,
          background: colors.bgSurfaceRaised,
          ring: true,
        ),
        SizedBox(height: TcSpacing.s16 * scale),
        TcFocusOnOpen(
          child: TcWholeWords(
            child: Text(
              LocaleKeys.deleteAccountDoneTitle.tr(),
              textAlign: TextAlign.center,
              style: text.titleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        SizedBox(height: TcSpacing.s8 * scale),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _textWidth * scale),
            child: TcWholeWords(
              child: Text(
                LocaleKeys.deleteAccountDoneMessage.tr(),
                textAlign: TextAlign.center,
                style: text.bodyLarge.copyWith(color: colors.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done(context);
      },
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: SafeArea(
            bottom: false,
            child: TcPinnedActions(
              content: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: TcSpacing.screenMargin * scale,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          box.hasBoundedHeight ? math.max(0, box.maxHeight) : 0,
                    ),
                    child: Center(child: TcContentWidth(child: message)),
                  ),
                ),
              ),
              actions: TcStickyActions(
                child: Padding(
                  // Design: 28 under the button.
                  padding: EdgeInsets.only(bottom: TcSpacing.s8 * scale),
                  child: TcContentWidth(
                    child: TcButton(
                      label: LocaleKeys.deleteAccountDone.tr(),
                      onPressed: () => _done(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
