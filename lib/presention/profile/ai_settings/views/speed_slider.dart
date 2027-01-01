import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../core/cache/ai_settings_store.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// "Slower … 1.0× Faster" above the speaking-speed slider.
class SpeedLabels extends StatelessWidget {
  const SpeedLabels({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final label = t.bodyMedium.copyWith(color: c.textSecondary);

    // The slider announces the value; these are only visual.
    return ExcludeSemantics(
      child: TcWordRow(
        gap: TcSpacing.s8 * scale,
        stackedGap: TcSpacing.s4 * scale,
        whenStacked: TcWordRowTrailing.belowEnd,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: TcSpacing.s8 * scale,
          children: [
            Text(
              AiSettingsStore.formatSpeed(value),
              textDirection: TextDirection.ltr,
              style: t.bodyMedium.copyWith(
                color: c.textBrand,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(LocaleKeys.aiSettingsFaster.tr(), style: label),
          ],
        ),
        child: Text(LocaleKeys.aiSettingsSlower.tr(), style: label),
      ),
    );
  }
}

/// Speaking speed, 0.5× to 2.0× in steps of 0.1.
class SpeedSlider extends StatelessWidget {
  const SpeedSlider({super.key, required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  static const double _trackHeight = 6;
  static const double _thumbRadius = 11;
  static const double _thumbGap = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    const min = AiSettingsStore.minSpeed;
    const max = AiSettingsStore.maxSpeed;

    // One control for screen readers: "Speaking speed, 1.0×".
    return MergeSemantics(
      child: Semantics(
        label: LocaleKeys.aiSettingsSpeed.tr(),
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
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) / AiSettingsStore.speedStep).round(),
              semanticFormatterCallback: AiSettingsStore.formatSpeed,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}
