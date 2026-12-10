import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// C07 · Your name (Figma node 377:52090).
class YourNameView extends StatelessWidget {
  const YourNameView({super.key});

  /// Figma: the field box on this screen is 82px tall ("Filled" state).
  static const double _fieldMinHeight = 82;

  /// Back returns to C06 · Verification code, also when this screen was
  /// opened directly and has nothing to pop to.
  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(RouteNames.verificationCode);
    }
  }

  /// Opens C10 · Client home and clears sign-up from the back stack. C10 has
  /// no route yet, so this does nothing until [AppRoutes] gets one.
  void _goHome(BuildContext context) {
    const home = RouteSettings(name: RouteNames.tutCareBottomNavigation);
    if (AppRoutes.onGenerateRoute(home) == null) return;
    Navigator.of(context).pushNamedAndRemoveUntil(home.name!, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    // The design pins the actions below the content. With the keyboard open
    // they scroll with it instead, so short screens keep the field in view.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: TcSpacing.s12 * scale,
      children: [
        TcButton(
          label: LocaleKeys.yourNameGoToHome.tr(),
          onPressed: () => _goHome(context),
        ),
        TcButton(
          label: LocaleKeys.yourNameSkip.tr(),
          variant: TcButtonVariant.tertiary,
          onPressed: () => _goHome(context),
        ),
      ],
    );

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
                      title: LocaleKeys.yourNameAppBarTitle.tr(),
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
                                  LocaleKeys.yourNameTitle.tr(),
                                  style: text.titleLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                LocaleKeys.yourNameDescription.tr(),
                                style: text.bodyLarge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              TcTextField(
                                label: LocaleKeys.yourNameFieldLabel.tr(),
                                hint: LocaleKeys.yourNameFieldHint.tr(),
                                fieldMinHeight: _fieldMinHeight,
                                keyboardType: TextInputType.name,
                                textInputAction: TextInputAction.done,
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                // Voice input isn't available in the app yet.
                                onMicTap: () {},
                              ),
                              if (keyboardOpen) actions,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!keyboardOpen)
              TcStickyActions(child: TcContentWidth(child: actions)),
          ],
        ),
      ),
    );
  }
}
