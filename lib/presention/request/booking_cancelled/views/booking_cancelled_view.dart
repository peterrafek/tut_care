import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// "Peter had to cancel": shown when the assistant cancels a booking.
///
/// A "Cancelled" pill, a warning circle, a title and a line of explanation
/// sit centred above the two actions pinned below. Back returns to where it
/// came from.
class BookingCancelledView extends StatelessWidget {
  const BookingCancelledView({super.key});

  /// Figma: the 44 triangle in the 96 circle.
  static const double _icon = 44;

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
                child: Column(
                  children: [
                    TcAppBar(
                      title: LocaleKeys.bookingCancelledAppBarTitle.tr(),
                    ),
                    Expanded(
                      child: TcStatusMessage(
                        badge: CancelledChip(
                          label: LocaleKeys.bookingCancelledChip.tr(),
                        ),
                        icon: AppIcons.alertLarge,
                        iconSize: _icon,
                        iconColor: colors.textDanger,
                        circleColor: colors.bgDangerSubtle,
                        title: LocaleKeys.bookingCancelledTitle.tr(),
                        message: LocaleKeys.bookingCancelledMessage.tr(),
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
                    // Resending needs the requests API, and the home screen
                    // isn't reachable from here by design.
                    TcButton(
                      label: LocaleKeys.bookingCancelledSendAgain.tr(),
                      onPressed: () {},
                    ),
                    TcButton(
                      label: LocaleKeys.bookingCancelledBackHome.tr(),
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

/// The "Cancelled" pill: a cross, then the word, on `bg/surface-sunken`.
class CancelledChip extends StatelessWidget {
  const CancelledChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return Container(
      // Figma: 12 either side, 6 above and below the text (32 high in
      // English), 8 between the icon and the word.
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s12 * scale,
        vertical: 6 * scale,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceSunken,
        borderRadius: TcRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: TcSpacing.s8 * scale,
        children: [
          ExcludeSemantics(
            child: TcIcon(
              AppIcons.closeSmall,
              size: 16,
              color: colors.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: context.tcText.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
