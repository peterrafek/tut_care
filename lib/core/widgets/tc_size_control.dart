import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../accessibility/app_preferences.dart';
import '../accessibility/app_preferences_cubit.dart';
import '../accessibility/app_preferences_intent.dart';
import '../accessibility/tc_ui_scale.dart';
import '../constans/app_icons.dart';
import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// Figma component "Size Control" (node 377:50865), already connected to
/// [AppPreferencesCubit]. Drop it into Home / Live as is.
///
/// − / + step 10% between 80% and 200%; Reset returns to 100% and is hidden
/// at 100%. Scales text, buttons and spacing app-wide, and is the same value
/// as Settings → Accessibility → Text size.
class TcSizeControl extends StatelessWidget {
  const TcSizeControl({super.key, required this.width});

  /// See [TcSizeControlView.width].
  final double width;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppPreferencesCubit, AppPreferences>(
      builder: (context, prefs) {
        final cubit = context.read<AppPreferencesCubit>();
        return TcSizeControlView(
          width: width,
          percent: prefs.uiScalePercent,
          showReset: !prefs.isDefaultUiScale,
          onDecrease: prefs.canDecreaseUiScale
              ? () => cubit.doIntent(intent: DecreaseUiScaleIntent())
              : null,
          onIncrease: prefs.canIncreaseUiScale
              ? () => cubit.doIntent(intent: IncreaseUiScaleIntent())
              : null,
          onReset: () => cubit.doIntent(intent: ResetUiScaleIntent()),
        );
      },
    );
  }
}

/// Presentation-only Size Control (no state). Prefer [TcSizeControl].
///
/// Pill: min height 68, padding 6 (counted from the outer edge, so 4.5 inside
/// the 1.5px `border/default`), gap 8.
/// 56px round − (brand-subtle) and + (brand) buttons with 28px icons.
/// Keeps its own size whatever the setting is (see [build]).
///
/// The page's margins do grow, so the control gets narrower. Once the text
/// would no longer be readable beside Reset, Reset goes under it.
/// Screen readers get one adjustable element:
/// "Text & button size, 130 percent" — swipe up / down to change.
class TcSizeControlView extends StatelessWidget {
  const TcSizeControlView({
    super.key,
    required this.width,
    required this.percent,
    required this.showReset,
    required this.onDecrease,
    required this.onIncrease,
    required this.onReset,
  });

  /// The width the control gets on its page. Passed in because the pages it is
  /// on measure their content first, which rules out a `LayoutBuilder` here.
  final double width;

  final int percent;
  final bool showReset;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final VoidCallback onReset;

  static const double _minHeight = 68;
  static const double _padding = 6;
  static const double _resetHeight = 48;

  /// How much the title may shrink to stay beside Reset.
  static const double _minTitleScale = .65;

  @override
  Widget build(BuildContext context) {
    // The control is the one thing that never grows with the setting it
    // changes (Figma: still 68 high at 130%). At 200% it would no longer
    // fit the screen, and people couldn't turn the size back down.
    return TcUiScale(
      factor: 1,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Builder(builder: _content),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final title = LocaleKeys.sizeControlTitle.tr();
    final step = (AppPreferences.uiScaleStep * 100).round();

    String percentLabel(int value) =>
        LocaleKeys.commonPercentValue.tr(args: ['$value']);

    final resetLabel = LocaleKeys.sizeControlReset.tr();
    // What is left between the round buttons.
    final middle = width -
        (_padding * 2 + (TcSizes.touchPrimary + TcSpacing.s8) * 2) * scale;
    final besideReset = middle -
        measureText(context, resetLabel, t.labelMedium).line -
        (TcSpacing.s12 * 2 + TcSpacing.s8) * scale;
    final resetBelow = showReset &&
        besideReset <
            measureText(context, title, t.caption).line * _minTitleScale;

    final titleText = Text(
      title,
      maxLines: resetBelow ? null : 1,
      textAlign: TextAlign.center,
      style: t.caption.copyWith(color: c.textSecondary),
    );
    final reset = Semantics(
      button: true,
      child: InkWell(
        onTap: onReset,
        borderRadius: TcRadius.fullAll,
        child: Container(
          constraints: BoxConstraints(minHeight: _resetHeight * scale),
          padding: EdgeInsets.symmetric(horizontal: TcSpacing.s12 * scale),
          alignment: Alignment.center,
          child: Text(
            resetLabel,
            style: t.labelMedium.copyWith(color: c.textBrand),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      value: percentLabel(percent),
      increasedValue: onIncrease == null ? null : percentLabel(percent + step),
      decreasedValue: onDecrease == null ? null : percentLabel(percent - step),
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      child: Container(
        constraints: BoxConstraints(minHeight: _minHeight * scale),
        padding: EdgeInsets.all((_padding - TcBorders.regular) * scale),
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: TcRadius.fullAll,
          border: Border.all(color: c.borderDefault, width: TcBorders.regular),
        ),
        child: Row(
          spacing: TcSpacing.s8 * scale,
          children: [
            _RoundButton(
              icon: AppIcons.minus,
              background: c.bgBrandSubtle,
              foreground: c.textBrand,
              onTap: onDecrease,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // One line beside Reset even when the page margins
                        // leave less room (it shrinks a little instead).
                        if (resetBelow)
                          TcWholeWords(child: titleText)
                        else
                          FittedBox(fit: BoxFit.scaleDown, child: titleText),
                        TcWholeWords(
                          child: Text(
                            '$percent%',
                            textAlign: TextAlign.center,
                            style: t.titleMedium.copyWith(color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (resetBelow) reset,
                ],
              ),
            ),
            if (showReset && !resetBelow) reset,
            _RoundButton(
              icon: AppIcons.plus,
              background: c.bgBrand,
              foreground: c.textOnBrand,
              onTap: onIncrease,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = TcSizes.touchPrimary * context.tcScale;
    // Exposed through the parent's adjustable semantics instead.
    return ExcludeSemantics(
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: TcIcon(icon, size: TcSizes.iconInTile, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
