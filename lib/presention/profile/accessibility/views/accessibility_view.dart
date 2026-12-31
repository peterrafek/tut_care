import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/app_preferences.dart';
import '../../../../core/accessibility/app_preferences_cubit.dart';
import '../../../../core/accessibility/app_preferences_intent.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/profile_section.dart';
import '../../views/back_to_profile.dart';

/// S03 · Accessibility (opened from Profile).
///
/// The text-size slider with a preview, then Use phone's text size, High
/// contrast, Bold text and Reduce motion, and the Feedback switches. All are
/// the app-wide preferences: they apply to every screen at once (this one
/// included) and are kept on the device.
class AccessibilityView extends StatelessWidget {
  const AccessibilityView({super.key});

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and "Text size" (19 below the app
  /// bar's usual place).
  static const double _top = 16;

  /// Figma: "Text size" → the A … 130% A row → slider → preview.
  static const double _headingGap = 16;
  static const double _sliderGap = 10;
  static const double _previewGap = 14;

  /// Figma: preview → first card, and the Feedback heading gaps (as on
  /// Profile).
  static const double _cardGap = 14;
  static const double _sectionGap = 15;
  static const double _labelGap = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return BlocBuilder<AppPreferencesCubit, AppPreferences>(
      builder: (context, prefs) {
        final cubit = context.read<AppPreferencesCubit>();
        void set(AppPreferencesIntent intent) => cubit.doIntent(intent: intent);

        return TcSystemUiRegion(
          child: Scaffold(
            backgroundColor: colors.bgCanvas,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: _titleDrop * scale),
                    child: TcAppBar(
                      title: LocaleKeys.accessibilityTitle.tr(),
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
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                LocaleKeys.accessibilityTextSize.tr(),
                                style: context.tcText.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(height: _headingGap * scale),
                            _ScaleLabels(percent: prefs.uiScalePercent),
                            SizedBox(height: _sliderGap * scale),
                            _TextSizeSlider(
                              value: prefs.uiScale,
                              onChanged: (v) =>
                                  set(ChangeUiScaleIntent(scale: v)),
                            ),
                            SizedBox(height: _previewGap * scale),
                            const _Preview(),
                            ProfileSection(
                              gap: _cardGap,
                              labelGap: _labelGap,
                              rows: [
                                TcListRow(
                                  title: LocaleKeys.accessibilityPhoneTextSize
                                      .tr(),
                                  subtitle: LocaleKeys
                                      .accessibilityPhoneTextSizeSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.textSize,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.followSystemTextSize,
                                  onToggle: (v) => set(
                                    ChangeFollowSystemTextSizeIntent(value: v),
                                  ),
                                ),
                                TcListRow(
                                  title:
                                      LocaleKeys.accessibilityHighContrast.tr(),
                                  subtitle: LocaleKeys
                                      .accessibilityHighContrastSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.contrast,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.highContrast,
                                  onToggle: (v) =>
                                      set(ChangeHighContrastIntent(value: v)),
                                ),
                                TcListRow(
                                  title: LocaleKeys.accessibilityBoldText.tr(),
                                  leadingIcon: AppIcons.textSize,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.boldText,
                                  onToggle: (v) =>
                                      set(ChangeBoldTextIntent(value: v)),
                                ),
                                TcListRow(
                                  title:
                                      LocaleKeys.accessibilityReduceMotion.tr(),
                                  subtitle: LocaleKeys
                                      .accessibilityReduceMotionSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.sliders,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.reduceMotion,
                                  onToggle: (v) =>
                                      set(ChangeReduceMotionIntent(value: v)),
                                ),
                              ],
                            ),
                            ProfileSection(
                              label: LocaleKeys.accessibilityFeedback.tr(),
                              gap: _sectionGap,
                              labelGap: _labelGap,
                              rows: [
                                TcListRow(
                                  title: LocaleKeys.accessibilityReadAloud.tr(),
                                  subtitle: LocaleKeys
                                      .accessibilityReadAloudSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.volume,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.readScreensAloud,
                                  onToggle: (v) => set(
                                    ChangeReadScreensAloudIntent(value: v),
                                  ),
                                ),
                                TcListRow(
                                  title: LocaleKeys.accessibilityProcessingSound
                                      .tr(),
                                  subtitle: LocaleKeys
                                      .accessibilityProcessingSoundSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.volume,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.processingSound,
                                  onToggle: (v) => set(
                                    ChangeProcessingSoundIntent(value: v),
                                  ),
                                ),
                                TcListRow(
                                  title: LocaleKeys.accessibilityVibration.tr(),
                                  leadingIcon: AppIcons.bell,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: prefs.vibrationFeedback,
                                  onToggle: (v) {
                                    // A short buzz shows what it feels like.
                                    if (v) HapticFeedback.mediumImpact();
                                    set(
                                      ChangeVibrationFeedbackIntent(value: v),
                                    );
                                  },
                                ),
                              ],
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
        );
      },
    );
  }
}

/// "A … 130% A" above the slider.
class _ScaleLabels extends StatelessWidget {
  const _ScaleLabels({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final letter = t.caption.copyWith(color: c.textSecondary);

    // The slider announces the value; these are only visual.
    return ExcludeSemantics(
      child: Row(
        children: [
          Text(LocaleKeys.accessibilitySmallA.tr(), style: letter),
          const Spacer(),
          Text(
            LocaleKeys.accessibilityPercent.tr(args: ['$percent']),
            textDirection: TextDirection.ltr,
            style: t.caption.copyWith(
              color: c.textBrand,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(width: TcSpacing.s12 * scale),
          Text(LocaleKeys.accessibilityLargeA.tr(), style: letter),
        ],
      ),
    );
  }
}

/// Text & button size, 80–200% in steps of 10 (the same setting as the
/// Size Control on Home).
class _TextSizeSlider extends StatelessWidget {
  const _TextSizeSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  static const double _trackHeight = 6;
  static const double _thumbRadius = 11;
  static const double _thumbGap = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    const min = AppPreferences.minUiScale;
    const max = AppPreferences.maxUiScale;
    final divisions = ((max - min) / AppPreferences.uiScaleStep).round();

    // One control for screen readers: "Text size, 100%".
    return MergeSemantics(
      child: Semantics(
        label: LocaleKeys.accessibilityTextSize.tr(),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: _trackHeight * scale,
            activeTrackColor: c.bgBrand,
            inactiveTrackColor: c.bgSurfaceSunken,
            thumbColor: c.bgBrand,
            overlayColor: c.bgBrand.withValues(alpha: 0.12),
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            showValueIndicator: ShowValueIndicator.never,
            trackShape: const TcFullWidthTrackShape(),
            thumbShape: TcGapThumbShape(
              radius: _thumbRadius * scale,
              gap: _thumbGap * scale,
              gapColor: c.bgCanvas,
            ),
            overlayShape: RoundSliderOverlayShape(
              overlayRadius: TcSizes.touchMin / 2 * scale,
            ),
          ),
          child: SizedBox(
            height: TcSizes.touchMin * scale,
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              semanticFormatterCallback: (v) => '${(v * 100).round()}%',
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Peter accepted your price: 80 EGP" at the chosen size.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    return Container(
      padding: EdgeInsets.all(TcSpacing.s16 * scale),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: c.borderSubtle),
        boxShadow: TcShadows.elevation1(c.shadow),
      ),
      child: TcWholeWords(
        child: Text(
          LocaleKeys.accessibilityPreview.tr(),
          style: context.tcText.bodyLarge.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}
