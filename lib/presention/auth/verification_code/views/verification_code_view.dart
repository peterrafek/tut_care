import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'verification_code_field.dart';

/// C06 · Verification code (Figma node 377:52030).
///
/// Dev & a11y notes: one field with 6 visual boxes (single TextField,
/// autofillHints: oneTimeCode).
class VerificationCodeView extends StatelessWidget {
  const VerificationCodeView({super.key});

  /// Figma's sample number, until Phone number (C05) passes the real one.
  static const String _maskedNumber = '+20 10•• ••• 678';

  /// Unicode left-to-right isolate, so the number keeps its order in Arabic.
  static String _isolateLtr(String value) =>
      '${Unicode.LRI}$value${Unicode.PDI}';

  /// Back and "Change number" return to C05 · Phone number, also when this
  /// screen was opened directly.
  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(RouteNames.phone);
    }
  }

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
                      title: LocaleKeys.verificationAppBarTitle.tr(),
                      onBack: () => _goBack(context),
                    ),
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
                            spacing: TcSpacing.s16 * scale,
                            children: [
                              Text(
                                LocaleKeys.verificationCodeSentTo.tr(
                                  args: [_isolateLtr(_maskedNumber)],
                                ),
                                style: context.tcText.bodyLarge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              VerificationCodeField(
                                semanticLabel:
                                    LocaleKeys.verificationCodeFieldLabel.tr(),
                              ),
                              TcBanner(
                                title: LocaleKeys.verificationBannerTitle.tr(),
                                message:
                                    LocaleKeys.verificationBannerMessage.tr(),
                              ),
                              TcButton(
                                label: LocaleKeys.verificationResendCode.tr(),
                                variant: TcButtonVariant.tertiary,
                                // SMS sending isn't available in the app yet.
                                onPressed: () {},
                              ),
                              TcButton(
                                label: LocaleKeys.verificationChangeNumber.tr(),
                                variant: TcButtonVariant.tertiary,
                                onPressed: () => _goBack(context),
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
                child: TcButton(
                  label: LocaleKeys.verificationVerify.tr(),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.yourName),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
