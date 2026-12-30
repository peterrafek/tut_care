import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/app_preferences.dart';
import '../../../../core/accessibility/app_preferences_cubit.dart';
import '../../../../core/accessibility/app_preferences_intent.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/back_to_profile.dart';

/// S05 · Appearance (Profile → Appearance).
///
/// Same as phone, Light or Dark. The choice is the app-wide theme: every
/// screen switches as soon as it is tapped, and it is kept on the device.
class AppearanceView extends StatelessWidget {
  const AppearanceView({super.key});

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the first card (19 below the app
  /// bar's usual place), and between the cards.
  static const double _top = 16;
  static const double _gap = 16;

  /// The options in the design's order.
  static const _options = [
    (
      AppThemePreference.system,
      AppIcons.themeSystem,
      LocaleKeys.appearanceSystem,
      LocaleKeys.appearanceSystemSubtitle,
    ),
    (AppThemePreference.light, AppIcons.sun, LocaleKeys.appearanceLight, null),
    (
      AppThemePreference.dark,
      AppIcons.moon,
      LocaleKeys.appearanceDark,
      LocaleKeys.appearanceDarkSubtitle,
    ),
  ];

  /// The name of [preference] as this screen shows it (Profile uses it for
  /// the Appearance row's value).
  static String label(AppThemePreference preference) => switch (preference) {
        AppThemePreference.system => LocaleKeys.profileAppearanceValue.tr(),
        AppThemePreference.light => LocaleKeys.appearanceLight.tr(),
        AppThemePreference.dark => LocaleKeys.appearanceDark.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return BlocBuilder<AppPreferencesCubit, AppPreferences>(
      buildWhen: (a, b) => a.themePreference != b.themePreference,
      builder: (context, prefs) => TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: _titleDrop * scale),
                  child: TcAppBar(
                    title: LocaleKeys.appearanceTitle.tr(),
                    onBack: () => backToProfile(context),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      TcSpacing.s24 * scale,
                      _top * scale,
                      TcSpacing.s24 * scale,
                      TcSpacing.s24 * scale,
                    ),
                    child: TcContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _gap * scale,
                        children: [
                          for (final (preference, icon, title, subtitle)
                              in _options)
                            TcSelectableCard(
                              icon: icon,
                              title: title.tr(),
                              description: subtitle?.tr(),
                              selected: prefs.themePreference == preference,
                              onTap: () =>
                                  context.read<AppPreferencesCubit>().doIntent(
                                        intent: ChangeThemePreferenceIntent(
                                          preference: preference,
                                        ),
                                      ),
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
      ),
    );
  }
}
