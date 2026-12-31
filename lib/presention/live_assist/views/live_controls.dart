import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/live_assist_state.dart';
import 'live_colors.dart';
import 'live_icon.dart';

/// Shades that keep the controls readable on any picture. The picture itself
/// is never darkened.
class LiveGradients extends StatelessWidget {
  const LiveGradients({super.key});

  static const double _topHeight = 200;
  static const double _bottomLight = 224;
  static const double _bottomDark = 284;

  @override
  Widget build(BuildContext context) {
    final colors = LiveColors.of(context);
    Color shade(double opacity) => colors.scrim.withValues(alpha: opacity);
    // Taller with larger text, so the labels stay on it.
    final grow = math.max(
      1.0,
      math.max(context.tcScale, MediaQuery.textScalerOf(context).scale(1)),
    );

    return IgnorePointer(
      child: Stack(
        children: [
          if (colors.isDark)
            Align(
              alignment: Alignment.topCenter,
              child: _Shade(height: _topHeight, colors: [shade(.6), shade(0)]),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: colors.isDark
                ? _Shade(
                    height: _bottomDark * grow,
                    colors: [shade(0), shade(.6), shade(.85)],
                    stops: const [0, .55, 1],
                  )
                : _Shade(
                    height: _bottomLight * grow,
                    colors: [shade(0), shade(.5)],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Shade extends StatelessWidget {
  const _Shade({required this.height, required this.colors, this.stops});

  final double height;
  final List<Color> colors;
  final List<double>? stops;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
            stops: stops,
          ),
        ),
      );
}

/// Back at the start, the flashlight at the end.
class LiveTopControls extends StatelessWidget {
  const LiveTopControls({
    super.key,
    required this.hasTorch,
    required this.torchOn,
    required this.onBack,
    required this.onTorch,
  });

  /// Without a torch there is no flashlight button.
  final bool hasTorch;
  final bool torchOn;
  final VoidCallback onBack;
  final VoidCallback onTorch;

  /// Design: the 48 buttons are centred 60 below the screen's top edge.
  static const double _top = 36;

  @override
  Widget build(BuildContext context) {
    final colors = LiveColors.of(context);
    final inset = MediaQuery.paddingOf(context).top;
    final torchState =
        torchOn ? LocaleKeys.liveAssistOn : LocaleKeys.liveAssistOff;

    Widget button(
      String icon,
      VoidCallback onTap, {
      bool mirror = false,
      bool on = false,
    }) =>
        _RoundButton(
          icon: icon,
          size: TcSizes.touchMin,
          scale: math.max(1, context.tcScale),
          fill: on ? colors.torchOn : colors.round,
          iconColor: on ? colors.onTorchOn : colors.onRound,
          outline: on ? null : colors.outline,
          mirror: mirror,
          onTap: onTap,
        );

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        TcSpacing.screenMargin,
        math.max(_top, inset + TcSpacing.s8),
        TcSpacing.screenMargin,
        0,
      ),
      child: TcContentWidth(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ButtonSemantics(
              label: LocaleKeys.commonBack.tr(),
              onTap: onBack,
              child: button(AppIcons.liveBack, onBack, mirror: true),
            ),
            if (hasTorch)
              _ButtonSemantics(
                label: LocaleKeys.liveAssistFlashlight.tr(),
                value: torchState.tr(),
                onTap: onTorch,
                child: button(AppIcons.flashlight, onTorch, on: torchOn),
              ),
          ],
        ),
      ),
    );
  }
}

/// End, Pause / Resume and Ask, with their labels on one baseline.
class LiveBottomControls extends StatelessWidget {
  const LiveBottomControls({
    super.key,
    required this.status,
    required this.onEnd,
    required this.onPause,
    required this.onAsk,
  });

  final LiveStatus status;
  final VoidCallback onEnd;
  final VoidCallback onPause;
  final VoidCallback onAsk;

  static const double _side = 64;
  static const double _middle = 80;

  @override
  Widget build(BuildContext context) {
    final colors = LiveColors.of(context);
    final tokens = context.tcColors;
    final paused = status == LiveStatus.paused;
    final failed = status == LiveStatus.error;
    final canPause = paused || status == LiveStatus.live;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.screenMargin,
      ),
      child: TcContentWidth(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // The buttons grow with "Text & button size" as far as all three
            // fit next to each other.
            final fits = (width - TcSpacing.s16 * 2) / (_side * 2 + _middle);
            final scale = math.min(context.tcScale, fits);
            // As wide as a label can be without touching the next one.
            final labelWidth = (width - TcSpacing.s8 * 2) / 3;

            Widget control({
              required String label,
              required String icon,
              required double size,
              required Color fill,
              required Color iconColor,
              required VoidCallback? onTap,
              Color? outline,
              String? value,
            }) =>
                _LabelledButton(
                  label: label,
                  value: value,
                  labelColor: colors.label,
                  labelWidth: labelWidth,
                  buttonArea: _middle * scale,
                  onTap: onTap,
                  button: _RoundButton(
                    icon: icon,
                    size: size,
                    scale: math.max(scale, TcSizes.touchMin / size),
                    fill: fill,
                    iconColor: iconColor,
                    outline: outline,
                    onTap: onTap,
                  ),
                );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: control(
                      label: LocaleKeys.liveAssistEnd.tr(),
                      icon: AppIcons.cross,
                      size: _side,
                      fill: colors.end,
                      iconColor: colors.onEnd,
                      onTap: onEnd,
                    ),
                  ),
                ),
                control(
                  label: (paused
                          ? LocaleKeys.liveAssistResume
                          : LocaleKeys.liveAssistPause)
                      .tr(),
                  value: paused
                      ? LocaleKeys.liveAssistPausedState.tr()
                      : canPause
                          ? LocaleKeys.navLive.tr()
                          : null,
                  icon: paused ? AppIcons.play : AppIcons.pause,
                  size: _middle,
                  fill: failed ? tokens.bgDisabled : colors.pause,
                  iconColor: failed ? tokens.textDisabled : colors.onPause,
                  onTap: canPause ? onPause : null,
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: control(
                      label: LocaleKeys.liveAssistAsk.tr(),
                      icon: AppIcons.liveMic,
                      size: _side,
                      fill: colors.ask,
                      iconColor: colors.onAsk,
                      outline: colors.outline,
                      onTap: onAsk,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A round button centred in [buttonArea] with its label under it. The label
/// is part of the tap target.
class _LabelledButton extends StatelessWidget {
  const _LabelledButton({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.labelWidth,
    required this.buttonArea,
    required this.onTap,
    required this.button,
  });

  final String label;
  final String? value;
  final Color labelColor;
  final double labelWidth;
  final double buttonArea;
  final VoidCallback? onTap;
  final Widget button;

  /// Design: Pause ends 68 above the screen's bottom edge, and the labels'
  /// baseline is 24 below it.
  static const double _under = 68;
  static const double _baseline = 24;

  @override
  Widget build(BuildContext context) {
    final style = context.tcText.labelMedium.copyWith(color: labelColor);
    final scaler = _fitted(context, style);
    final grown = style.fontSize! * (scaler.scale(1) - 1);

    return _ButtonSemantics(
      label: label,
      value: value,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: buttonArea,
              child: Center(widthFactor: 1, child: button),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: _under,
                maxWidth: labelWidth,
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: math.max(
                    MediaQuery.paddingOf(context).bottom,
                    TcSpacing.s16,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Baseline(
                    baseline: _baseline + math.max(0, grown),
                    baselineType: TextBaseline.alphabetic,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      textScaler: scaler,
                      style: style,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The user's text size, or the largest at which the longest word still
  /// fits on a line: a label may wrap, but never inside a word.
  TextScaler _fitted(BuildContext context, TextStyle style) {
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    final longest = painter.minIntrinsicWidth;
    painter.dispose();
    return longest <= labelWidth
        ? scaler
        : TextScaler.linear(scaler.scale(1) * labelWidth / longest);
  }
}

/// One element for screen readers: name, state and action.
class _ButtonSemantics extends StatelessWidget {
  const _ButtonSemantics({
    required this.label,
    required this.onTap,
    required this.child,
    this.value,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        button: true,
        enabled: onTap != null,
        label: label,
        value: value,
        onTap: onTap,
        excludeSemantics: true,
        child: child,
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.size,
    required this.scale,
    required this.fill,
    required this.iconColor,
    required this.outline,
    required this.onTap,
    this.mirror = false,
  });

  final String icon;

  /// The circle at 100%; the icon is half as large.
  final double size;
  final double scale;
  final Color fill;
  final Color iconColor;
  final Color? outline;
  final bool mirror;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size * scale,
      child: Material(
        color: fill,
        shape: CircleBorder(
          side: outline == null
              ? BorderSide.none
              : BorderSide(color: outline!, width: TcBorders.regular),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: LiveIcon(
              icon,
              size: size / 2 * scale,
              color: iconColor,
              mirror: mirror,
            ),
          ),
        ),
      ),
    );
  }
}
