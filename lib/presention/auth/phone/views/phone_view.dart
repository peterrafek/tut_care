import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// C05 · Phone number (Figma node 377:51984).
///
/// Dev & a11y notes: number keypad, autofill from SIM where available. The
/// same screen signs in returning users, so there is no separate "login".
class PhoneView extends StatelessWidget {
  const PhoneView({super.key});

  /// Figma: the field box on this screen is 82px tall ("Filled" state).
  static const double _fieldMinHeight = 82;

  /// Back returns to C04 · Role, also when this screen has nothing to pop to
  /// (opened directly, or after logging out).
  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(RouteNames.role);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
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
                      title: LocaleKeys.phoneAppBarTitle.tr(),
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
                              Semantics(
                                header: true,
                                child: Text(
                                  LocaleKeys.phoneTitle.tr(),
                                  style: text.titleLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                LocaleKeys.phoneDescription.tr(),
                                style: text.bodyLarge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              TcTextField(
                                label: LocaleKeys.phoneFieldLabel.tr(),
                                fieldMinHeight: _fieldMinHeight,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.telephoneNumber,
                                ],
                                // Voice input isn't available in the app yet.
                                onMicTap: () {},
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
                  mainAxisSize: MainAxisSize.min,
                  spacing: TcSpacing.s12 * scale,
                  children: [
                    TcButton(
                      label: LocaleKeys.phoneSendCode.tr(),
                      // Opens C06 · Verification code. Sending the SMS isn't
                      // available in the app yet.
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(RouteNames.verificationCode),
                    ),
                    TcButton(
                      label: LocaleKeys.phoneUseEmail.tr(),
                      variant: TcButtonVariant.tertiary,
                      // The Figma file has no email screen yet.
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
