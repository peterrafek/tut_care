import 'package:flutter/material.dart';

import '../accessibility/tc_ui_scale.dart';
import 'tc_colors.dart';
import 'tc_typography.dart';

/// Short accessors for the design tokens.
///
/// ```dart
/// Text('Hi', style: context.tcText.titleLarge.copyWith(
///   color: context.tcColors.textPrimary,
/// ));
/// ```
extension TcThemeContext on BuildContext {
  TcColors get tcColors =>
      Theme.of(this).extension<TcColors>() ?? TcColors.light;

  TcTextStyles get tcText =>
      Theme.of(this).extension<TcTextStyles>() ?? TcTextStyles.english;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  /// The user's "Text & button size" (1.0 = 100%). Multiply control sizes
  /// and spacing by it so buttons and gaps grow together with the text.
  double get tcScale => TcUiScale.of(this);
}
