import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/cache/ai_settings_store.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/live_assist/live_assist_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/back_to_profile.dart';
import '../../views/profile_section.dart';
import 'assistant_card.dart';
import 'speed_slider.dart';

/// AI Settings (Profile → Assistant or Speaking speed).
///
/// The assistant (voice and name), the speaking speed, short or detailed
/// answers, then Read answers aloud, Share my screen and Smart glasses.
/// Choices are kept on the device and Profile shows them. The play buttons,
/// Share my screen opens Share Screen. The assistants' voices and Smart
/// glasses aren't available yet, and say so.
class AiSettingsView extends StatelessWidget {
  const AiSettingsView({super.key});

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and "Your assistant".
  static const double _top = 16;

  /// Figma: the same space between the blocks of the page.
  static const double _gap = TcSpacing.s12;

  /// Figma: "Slower … Faster" → slider.
  static const double _sliderGap = TcSpacing.s8;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final store = getIt<AiSettingsStore>();

    Widget heading(String label) => Semantics(
          header: true,
          child: Text(
            label,
            style: text.titleMedium.copyWith(color: colors.textPrimary),
          ),
        );
    Widget gap([double height = _gap]) => SizedBox(height: height * scale);

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: _titleDrop * scale),
                child: TcAppBar(
                  title: LocaleKeys.aiSettingsTitle.tr(),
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
                    child: ListenableBuilder(
                      listenable: store,
                      builder: (context, _) {
                        final assistant = store.assistant;
                        final name = assistant.nameKey.tr();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heading(LocaleKeys.aiSettingsAssistantHeading.tr()),
                            gap(),
                            Text(
                              LocaleKeys.aiSettingsAssistantDescription.tr(),
                              style: text.bodyMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            for (final option in AiAssistant.values) ...[
                              gap(),
                              AssistantCard(
                                name: option.nameKey.tr(),
                                voice: option.voiceKey.tr(),
                                playLabel: LocaleKeys.aiSettingsPlayVoice.tr(
                                  args: [option.nameKey.tr()],
                                ),
                                selected: option == assistant,
                                semanticHint: LocaleKeys.commonPositionOf.tr(
                                  args: [
                                    '${option.index + 1}',
                                    '${AiAssistant.values.length}',
                                  ],
                                ),
                                onSelect: () => store.setAssistant(option),
                                // No voice recordings yet.
                                onPlay: () => showNotAvailable(context),
                              ),
                            ],
                            gap(),
                            heading(LocaleKeys.aiSettingsSpeed.tr()),
                            gap(),
                            SpeedLabels(value: store.speed),
                            gap(_sliderGap),
                            SpeedSlider(
                              value: store.speed,
                              onChanged: store.setSpeed,
                            ),
                            gap(),
                            heading(LocaleKeys.aiSettingsAnswers.tr()),
                            gap(),
                            _AnswerLength(
                              detailed: store.detailedAnswers,
                              onChanged: store.setDetailedAnswers,
                            ),
                            ProfileSection(
                              gap: _gap,
                              labelGap: 0,
                              rows: [
                                TcListRow(
                                  title: LocaleKeys.aiSettingsReadAloud.tr(),
                                  subtitle: LocaleKeys
                                      .aiSettingsReadAloudSubtitle
                                      .tr(),
                                  leadingIcon: AppIcons.volume,
                                  trailing: TcListRowTrailing.toggle,
                                  toggleValue: store.readAloud,
                                  onToggle: store.setReadAloud,
                                ),
                                TcListRow(
                                  title: LocaleKeys.aiSettingsShareScreen.tr(),
                                  subtitle: (assistant.female
                                          ? LocaleKeys
                                              .aiSettingsShareScreenFemale
                                          : LocaleKeys
                                              .aiSettingsShareScreenMale)
                                      .tr(args: [name]),
                                  leadingIcon: AppIcons.copy,
                                  onTap: () => openShareScreen(context),
                                ),
                                TcListRow(
                                  title: LocaleKeys.aiSettingsGlasses.tr(),
                                  subtitle:
                                      LocaleKeys.aiSettingsGlassesSubtitle.tr(),
                                  leadingIcon: AppIcons.eye,
                                  trailing: TcListRowTrailing.value,
                                  value: LocaleKeys.aiSettingsOff.tr(),
                                  onTap: () => showNotAvailable(context),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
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

/// "Short" and "Detailed", side by side; one is chosen.
class _AnswerLength extends StatelessWidget {
  const _AnswerLength({required this.detailed, required this.onChanged});

  final bool detailed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final gap = TcSpacing.s8 * scale;
    final short = _Choice(
      label: LocaleKeys.aiSettingsShort.tr(),
      selected: !detailed,
      onTap: () => onChanged(false),
    );
    final long = _Choice(
      label: LocaleKeys.aiSettingsDetailed.tr(),
      selected: detailed,
      onTap: () => onChanged(true),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - gap) / 2;
        // Under each other once a word wouldn't fit beside the check.
        if ([short, long].any((c) => c.minWidth(context) > half)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [short, long],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [Expanded(child: short), Expanded(child: long)],
          ),
        );
      },
    );
  }
}

/// A 52-high pill; the chosen one is filled and has a check, so the state
/// isn't shown by colour alone.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const double _height = 52;
  static const double _checkSize = 18;

  /// What it needs to show its check and its longest word.
  double minWidth(BuildContext context) =>
      (TcSpacing.s12 * 2 + _checkSize + TcSpacing.s8) * context.tcScale +
      measureText(context, label, context.tcText.labelMedium).word;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final color = selected ? c.textOnBrand : c.textPrimary;

    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: selected ? c.bgBrand : c.bgSurfaceRaised,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? c.borderStrong : c.borderDefault,
              width: TcBorders.regular,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: _height * scale),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: TcSpacing.s12 * scale,
                  vertical: TcSpacing.s8 * scale,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: TcSpacing.s8 * scale,
                  children: [
                    if (selected)
                      TcIcon(AppIcons.check, size: _checkSize, color: color),
                    Flexible(
                      child: TcWholeWords(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.tcText.labelMedium.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
