import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../request_navigation.dart';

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
            SafeArea(
                bottom: false,
                child:
                    TcAppBar(title: LocaleKeys.noOneAvailableAppBarTitle.tr())),
            Expanded(
              child: TcPinnedActions(
                content: TcStatusMessage(
                  icon: AppIcons.users,
                  iconSize: _icon,
                  iconColor: colors.textWarning,
                  circleColor: colors.bgWarningSubtle,
                  title: LocaleKeys.noOneAvailableTitle.tr(),
                  message: LocaleKeys.noOneAvailableMessage.tr(),
                ),
                actions: TcStickyActions(
                  child: TcContentWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _buttonGap * scale,
                      children: [
                        TcButton(
                          label: LocaleKeys.noOneAvailableKeepWaiting.tr(),
                          // C23 · Your request, where offers arrive.
                          onPressed: () => Navigator.of(
                            context,
                          ).pushReplacementNamed(RouteNames.yourRequest),
                        ),
                        TcButton(
                          label: LocaleKeys.noOneAvailableRaisePrice.tr(),
                          variant: TcButtonVariant.secondary,
                          // The price is on C20, with the rest of the request.
                          onPressed: () => backToRequestPerson(context),
                        ),
                        TcButton(
                          label: LocaleKeys.noOneAvailableSchedule.tr(),
                          variant: TcButtonVariant.secondary,
                          // Choosing a time isn't designed yet.
                          onPressed: () => showNotAvailable(context),
                        ),
                        TcButton(
                          label: LocaleKeys.noOneAvailableCancel.tr(),
                          variant: TcButtonVariant.tertiary,
                          onPressed: () => Navigator.of(
                            context,
                          ).pushReplacementNamed(RouteNames.requestCancelled),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
