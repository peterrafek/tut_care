import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// "No one is available yet": shown while a request has no offers.
///
/// A warning circle, a title and a line of explanation sit centred above the
/// four actions pinned below. Back returns to where it came from.
class NoOneAvailableView extends StatelessWidget {
  const NoOneAvailableView({super.key});

  /// Figma: the icon in the 96 circle.
  static const double _icon = 42;

  /// Figma: space between the stacked buttons.
  static const double _buttonGap = TcSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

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
                    TcAppBar(title: LocaleKeys.noOneAvailableAppBarTitle.tr()),
                    Expanded(
                      child: TcStatusMessage(
                        icon: AppIcons.users,
                        iconSize: _icon,
                        iconColor: colors.textWarning,
                        circleColor: colors.bgWarningSubtle,
                        title: LocaleKeys.noOneAvailableTitle.tr(),
                        message: LocaleKeys.noOneAvailableMessage.tr(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _buttonGap * scale,
                  children: [
                    // None of the four has an API or screen behind it yet.
                    TcButton(
                      label: LocaleKeys.noOneAvailableKeepWaiting.tr(),
                      onPressed: () {},
                    ),
                    TcButton(
                      label: LocaleKeys.noOneAvailableRaisePrice.tr(),
                      variant: TcButtonVariant.secondary,
                      onPressed: () {},
                    ),
                    TcButton(
                      label: LocaleKeys.noOneAvailableSchedule.tr(),
                      variant: TcButtonVariant.secondary,
                      onPressed: () {},
                    ),
                    TcButton(
                      label: LocaleKeys.noOneAvailableCancel.tr(),
                      variant: TcButtonVariant.tertiary,
                      onPressed: () {},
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
