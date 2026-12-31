import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// "Request cancelled": confirms nothing was charged after a cancel.
///
/// There is no app bar: a cross in a circle, a title and a line of
/// explanation sit centred above the two actions pinned below.
class RequestCancelledView extends StatelessWidget {
  const RequestCancelledView({super.key});

  /// Figma: the 48 cross in the 96 circle.
  static const double _icon = 48;

  /// Figma: space between the two buttons.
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
                child: TcStatusMessage(
                  icon: AppIcons.close,
                  iconSize: _icon,
                  iconColor: colors.textBrand,
                  circleColor: colors.bgBrandSubtle,
                  title: LocaleKeys.requestCancelledTitle.tr(),
                  message: LocaleKeys.requestCancelledMessage.tr(),
                  focusTitle: true,
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _buttonGap * scale,
                  children: [
                    // Neither has a destination yet: the request form and
                    // the home screen aren't reachable from here by design.
                    TcButton(
                      label: LocaleKeys.requestCancelledNewRequest.tr(),
                      onPressed: () {},
                    ),
                    TcButton(
                      label: LocaleKeys.requestCancelledBackHome.tr(),
                      variant: TcButtonVariant.secondary,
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
