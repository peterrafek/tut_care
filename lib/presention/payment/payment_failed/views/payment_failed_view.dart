import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../payment_data/payment_amount_format.dart';
import '../../payment_data/payment_route_args.dart';
import '../../../request/service_complete/views/service_parts.dart'
    show ServiceDetailsCard;

/// "Payment failed": shown when paying for a finished service didn't go
/// through.
///
/// A "Payment failed" pill, an error banner and the amount and method that
/// failed, with three actions pinned below. Back returns to where it came
/// from.
///
/// It shows the amount and the method that failed, as the Payment screen
/// passes them in [args]; without [args] it shows the design's sample (80 EGP
/// on a card ending 4421).
///
/// When the Payment screen is underneath ([PaymentFailedArgs.fromPayment]),
/// the three buttons close this screen and tell Payment what to do, so there
/// is only ever one Payment screen. Opened any other way, "Choose another
/// method" opens Payment and the other two do nothing yet.
class PaymentFailedView extends StatelessWidget {
  const PaymentFailedView({super.key, this.args});

  final PaymentFailedArgs? args;

  /// Figma: space between the stacked parts.
  static const double _gap = TcSpacing.s16;

  /// Figma: space between the pinned buttons.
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
                    TcAppBar(title: LocaleKeys.paymentFailedAppBarTitle.tr()),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          TcSpacing.s24 * scale,
                          TcSpacing.s16 * scale,
                          TcSpacing.s24 * scale,
                          TcSpacing.s24 * scale,
                        ),
                        child: TcContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _gap * scale,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TcStatusChip(
                                  icon: AppIcons.alert,
                                  label: LocaleKeys.paymentFailedChip.tr(),
                                  background: colors.bgDangerSubtle,
                                  foreground: colors.textDanger,
                                ),
                              ),
                              TcBanner(
                                type: TcBannerType.error,
                                title: LocaleKeys.paymentFailedBannerTitle.tr(),
                                message:
                                    LocaleKeys.paymentFailedBannerMessage.tr(),
                              ),
                              ServiceDetailsCard(
                                priceIcon: AppIcons.wallet,
                                timeIcon: AppIcons.wallet,
                                priceLabel:
                                    LocaleKeys.paymentFailedAmountLabel.tr(),
                                priceValue: args?.amount.text(context) ??
                                    LocaleKeys.paymentFailedAmountValue.tr(),
                                timeLabel:
                                    LocaleKeys.paymentFailedMethodLabel.tr(),
                                timeValue: args?.methodLabel ??
                                    LocaleKeys.paymentFailedMethodValue.tr(),
                              ),
                            ],
                          ),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _buttonGap * scale,
                  children: [
                    TcButton(
                      label: LocaleKeys.paymentFailedTryAgain.tr(),
                      onPressed: () => _choose(
                        context,
                        PaymentFailedChoice.tryAgain,
                      ),
                    ),
                    TcButton(
                      label: LocaleKeys.paymentFailedChooseMethod.tr(),
                      variant: TcButtonVariant.secondary,
                      onPressed: () => _choose(
                        context,
                        PaymentFailedChoice.chooseAnother,
                      ),
                    ),
                    TcButton(
                      label: LocaleKeys.paymentFailedPayCash.tr(),
                      variant: TcButtonVariant.tertiary,
                      onPressed: () => _choose(
                        context,
                        PaymentFailedChoice.payCash,
                      ),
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

  /// Closes this screen and tells Payment what to do; opened without a
  /// Payment underneath, "Choose another method" opens one and the other two
  /// have no destination yet.
  void _choose(BuildContext context, PaymentFailedChoice choice) {
    final navigator = Navigator.of(context);
    if (args?.fromPayment ?? false) {
      navigator.pop(choice);
    } else if (choice == PaymentFailedChoice.chooseAnother) {
      navigator.pushNamed(
        RouteNames.payment,
        arguments: const PaymentArgs(afterFailure: true),
      );
    }
  }
}
