import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/di.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../terms_data/terms_document.dart';
import '../views_model/terms_cubit.dart';
import '../views_model/terms_intent.dart';
import '../views_model/terms_state.dart';
import 'terms_consent.dart';
import 'terms_section.dart';

/// Terms & conditions: the key points, the 22 sections to open one by one,
/// and accepting them.
///
/// Opened from Profile and from the phone screen of sign-up. "Agree &
/// continue" saves the consent and returns to the screen before. Everything
/// below the title scrolls, the checkbox and button included.
class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLanguage.fromLocale(context.locale).code;
    return BlocProvider(
      create: (_) =>
          getIt<TermsCubit>()..doIntent(intent: LoadTermsIntent(language)),
      child: const _TermsBody(),
    );
  }
}

class _TermsBody extends StatelessWidget {
  const _TermsBody();

  /// Design: the first card starts 36 below the title bar, under the version.
  static const double _versionBlock = 36;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final cubit = context.read<TermsCubit>();
    // Arabic headings are Medium in this design.
    final arabicWeight = context.isArabic ? FontWeight.w500 : null;

    return BlocConsumer<TermsCubit, TermsState>(
      listenWhen: (previous, current) => !previous.accepted && current.accepted,
      listener: (context, _) => Navigator.of(context).maybePop(),
      builder: (context, state) => TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: SafeArea(
            // The actions at the end of the page keep clear of the bottom.
            bottom: false,
            child: Column(
              children: [
                TcAppBar(
                  title: LocaleKeys.termsTitle.tr(),
                  titleStyle: text.titleMedium.copyWith(
                    fontWeight: arabicWeight,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            TcSpacing.s24 * scale,
                            0,
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                          ),
                          child: TcContentWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: _versionBlock * scale,
                                  ),
                                  child: Text(
                                    LocaleKeys.termsVersion.tr(),
                                    textAlign: TextAlign.center,
                                    style: text.caption.copyWith(
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                const _KeyPoints(),
                                SizedBox(height: TcSpacing.s12 * scale),
                                _sections(context, state, cubit),
                              ],
                            ),
                          ),
                        ),
                        TcStickyActions(
                          child: TcContentWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: TcSpacing.s12 * scale,
                              children: [
                                TermsConsentRow(
                                  checked: state.agreed,
                                  onTap: () => cubit.doIntent(
                                    intent: const ToggleAgreedIntent(),
                                  ),
                                ),
                                TcButton(
                                  label: LocaleKeys.termsAgree.tr(),
                                  labelStyle: text.labelLarge.copyWith(
                                    fontWeight: arabicWeight,
                                  ),
                                  loading: state.saving,
                                  onPressed: state.agreed
                                      ? () => cubit.doIntent(
                                            intent: const AcceptTermsIntent(),
                                          )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  Widget _sections(BuildContext context, TermsState state, TermsCubit cubit) {
    final colors = context.tcColors;
    return Container(
      // The outline is drawn over the rows so their square corners never
      // cover it; the 1px padding keeps the rows inside it.
      padding: const EdgeInsets.all(1),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var n = 1; n <= TermsDocument.sectionCount; n++) ...[
              // In the design the first row has the space of a line too.
              Divider(
                height: 1,
                thickness: 1,
                color: n == 1 ? Colors.transparent : colors.borderSubtle,
              ),
              TermsSection(
                key: ValueKey(n),
                title: LocaleKeys.termsSection(n).tr(),
                blocks: state.document?.section(n) ?? const [],
                open: state.openSections.contains(n),
                onTap: () => cubit.doIntent(intent: ToggleSectionIntent(n)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The tinted card with the most important points.
class _KeyPoints extends StatelessWidget {
  const _KeyPoints();

  /// Design: between two points. Around the heading the design is 163–185
  /// with 8 below; the text styles have taller lines, so the space around
  /// them is that much smaller.
  static const double _pointGap = 6;
  static const double _top = 15;
  static const double _topArabic = 14;
  static const double _headingGap = 7;
  static const double _headingGapArabic = 6;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final arabic = context.isArabic;
    final side = TcSpacing.s16 * math.min(1.0, scale);

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        side,
        (arabic ? _topArabic : _top) * scale,
        side,
        TcSpacing.s16 * scale,
      ),
      decoration: BoxDecoration(
        color: colors.bgBrandSubtle,
        borderRadius: TcRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              LocaleKeys.termsKeyPointsTitle.tr(),
              style: text.labelLarge.copyWith(
                color: colors.textBrand,
                fontWeight: arabic ? FontWeight.w500 : null,
              ),
            ),
          ),
          for (var n = 1; n <= TermsDocument.keyPointCount; n++)
            Padding(
              padding: EdgeInsets.only(
                top: (n == 1
                        ? (arabic ? _headingGapArabic : _headingGap)
                        : _pointGap) *
                    scale,
              ),
              child: Semantics(
                container: true,
                child: TcWholeWords(
                  child: Text(
                    '• ${LocaleKeys.termsKeyPoint(n).tr()}',
                    semanticsLabel: LocaleKeys.termsKeyPoint(n).tr(),
                    style: text.bodyMedium.copyWith(color: colors.textPrimary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
