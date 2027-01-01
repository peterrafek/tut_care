import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/config/config_repository.dart';
import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/constans/app_images.dart';
import '../../../../core/di/di.dart';
import '../../../../core/global_cubit/global_cubit.dart';
import '../../../../core/global_cubit/global_intent.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// C02 · Welcome & language (Figma node 377:51852).
///
/// Dev & a11y notes: choosing Arabic switches the whole app to RTL
/// immediately (preview before Continue); cards are radio buttons
/// ("English, selected, 1 of 2").
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  static const int _englishIndex = 0;
  static const int _arabicIndex = 1;
  static const int _languageCount = 2;

  Future<void> _selectLanguage(BuildContext context, int index) async {
    final locale = Locale(index == _arabicIndex ? 'ar' : 'en');
    if (context.locale == locale) return;
    final globalCubit = context.read<GlobalCubit>();
    await context.setLocale(locale);
    await globalCubit.doIntent(intent: ChangeLanguageIntent(index: index));
  }

  /// S06 · Language, which returns here. Until one of the other languages is
  /// translated it would only offer the two above, so the row says so.
  void _moreLanguages(BuildContext context) {
    final offered = getIt<ConfigRepository>().offeredLanguages;
    if (offered.length <= _languageCount) {
      showNotAvailable(context);
      return;
    }
    Navigator.of(context)
        .pushNamed(RouteNames.language, arguments: RouteNames.welcome);
  }

  String _positionHint(int index) => LocaleKeys.commonPositionOf.tr(
        args: ['${index + 1}', '$_languageCount'],
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final isArabic = context.isArabic;
    final isEnglish = context.locale.languageCode == 'en';

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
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
                        const _WelcomeLogo(),
                        TcFocusOnOpen(
                          child: TcWholeWords(
                            child: Text(
                              LocaleKeys.welcomeTitle.tr(),
                              style: text.display.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          LocaleKeys.welcomeDescription.tr(),
                          style: text.bodyLarge.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            LocaleKeys.welcomeChooseLanguage.tr(),
                            style: text.titleMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        TcSelectableCard(
                          title: LocaleKeys.welcomeEnglish.tr(),
                          icon: AppIcons.globe,
                          // Neither card for one of the other languages.
                          selected: isEnglish,
                          semanticHint: _positionHint(_englishIndex),
                          onTap: () => _selectLanguage(context, _englishIndex),
                        ),
                        TcSelectableCard(
                          title: LocaleKeys.welcomeArabic.tr(),
                          description: LocaleKeys.welcomeArabicDescription.tr(),
                          icon: AppIcons.globe,
                          selected: isArabic,
                          semanticHint: _positionHint(_arabicIndex),
                          onTap: () => _selectLanguage(context, _arabicIndex),
                        ),
                        TcListRow(
                          title: LocaleKeys.welcomeMoreLanguages.tr(),
                          subtitle: LocaleKeys.welcomeMoreLanguagesList.tr(),
                          leadingIcon: AppIcons.globe,
                          onTap: () => _moreLanguages(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: TcButton(
                  label: LocaleKeys.commonContinue.tr(),
                  // C04 · Role.
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.role),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma "Logo": 72×72 tile holding the 64×56 logo image, aligned to the
/// start edge. The tile stays white in dark mode too, as in the dark frames.
class _WelcomeLogo extends StatelessWidget {
  const _WelcomeLogo();

  static const double _tileSize = 72;
  static const double _tileRadius = 18;
  static const double _imageWidth = 64;
  static const double _imageHeight = 56;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: _tileSize,
        height: _tileSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_tileRadius),
        ),
        child: Image.asset(
          AppImages.tutCareLogoWelcome,
          width: _imageWidth,
          height: _imageHeight,
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
