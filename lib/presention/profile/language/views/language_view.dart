import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/global_cubit/global_cubit.dart';
import '../../../../core/global_cubit/global_intent.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/back_to_profile.dart';

/// Language (Profile → Language).
///
/// The six app languages, each named in its own language. Tapping one
/// switches every screen to it at once and keeps it for next time; Save
/// returns to the screen it was opened from: Profile or Welcome.
class LanguageView extends StatelessWidget {
  const LanguageView({
    super.key,
    this.languages = AppLanguage.values,
    this.fromWelcome = false,
  });

  /// Opened by "More languages" on Welcome, so closing it returns there.
  final bool fromWelcome;

  /// The languages to list: the server's `supportedLanguages` that the app
  /// also ships (see `AppLanguage.offered`).
  final List<AppLanguage> languages;

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the first card (19 below the app
  /// bar's usual place), and between the cards.
  static const double _top = 16;
  static const double _gap = 16;

  /// Switches the app to [language] and remembers it (EasyLocalization
  /// saves the locale; GlobalCubit keeps its Arabic flag in step).
  static Future<void> select(BuildContext context, AppLanguage language) async {
    if (context.locale == language.locale) return;
    GlobalCubit? global;
    try {
      global = context.read<GlobalCubit>();
    } on Exception {
      global = null; // Screens opened on their own (tests) have none.
    }
    await context.setLocale(language.locale);
    await global?.doIntent(
      intent: ChangeLanguageIntent(index: language.isRtl ? 1 : 0),
    );
  }

  void _close(BuildContext context) =>
      fromWelcome ? Navigator.of(context).pop() : backToProfile(context);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final current = AppLanguage.fromLocale(context.locale);
    final total = languages.length;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: _titleDrop * scale),
                child: TcAppBar(
                  title: LocaleKeys.languageTitle.tr(),
                  onBack: () => _close(context),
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
                        for (final (i, language) in languages.indexed)
                          TcSelectableCard(
                            icon: AppIcons.globe,
                            title: language.nameKey.tr(),
                            titleLocale: language.locale,
                            description: language == AppLanguage.arabic
                                ? LocaleKeys.languageArabicSubtitle.tr()
                                : null,
                            selected: language == current,
                            semanticHint: LocaleKeys.commonPositionOf.tr(
                              args: ['${i + 1}', '$total'],
                            ),
                            onTap: () => select(context, language),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              TcStickyActions(
                child: TcContentWidth(
                  child: TcButton(
                    label: LocaleKeys.languageSave.tr(),
                    onPressed: () => _close(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
