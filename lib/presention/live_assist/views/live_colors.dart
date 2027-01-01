import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Which tokens Live Assist's controls use.
///
/// They lie on the camera's picture, not on a themed surface, so a few come
/// from one theme's set in both modes. Where the design's colour isn't a
/// token, this is the closest one.
@immutable
class LiveColors {
  const LiveColors._({
    required this.round,
    required this.onRound,
    required this.torchOn,
    required this.onTorchOn,
    required this.end,
    required this.onEnd,
    required this.pause,
    required this.onPause,
    required this.ask,
    required this.onAsk,
    required this.outline,
    required this.scrim,
    required this.isDark,
  });

  factory LiveColors.of(BuildContext context) {
    final c = context.tcColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LiveColors._(
      round: c.bgSurfaceRaised,
      onRound: c.textPrimary,
      torchOn: dark ? c.bgBrand : c.textPrimary,
      onTorchOn: c.textOnBrand,
      end: c.borderDanger,
      onEnd: c.textOnDanger,
      pause: dark ? c.bgBrand : c.bgCanvas,
      onPause: dark ? c.textOnBrand : c.textPrimary,
      ask: dark ? c.bgSurfaceRaised : c.bgOverlay,
      onAsk: dark ? c.textPrimary : c.textOnBrand,
      outline: dark ? c.borderSubtle : null,
      scrim: dark ? c.bgSurfaceSunken : c.bgOverlay,
      isDark: dark,
    );
  }

  /// Back and Flashlight.
  final Color round;
  final Color onRound;

  /// Flashlight while it is on, without an outline.
  final Color torchOn;
  final Color onTorchOn;

  final Color end;
  final Color onEnd;
  final Color pause;
  final Color onPause;
  final Color ask;
  final Color onAsk;

  /// Around Back, Flashlight (while it is off) and Ask in dark mode.
  final Color? outline;

  /// What the gradients fade to.
  final Color scrim;
  final bool isDark;

  /// Behind the picture, while there is none.
  Color get backdrop => TcColors.dark.bgCanvas;

  /// White in both modes.
  Color get label => TcColors.light.textOnBrand;
}
