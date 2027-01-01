import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';

/// Figma component "Toggle" (node 217:110).
///
/// 56×32 pill with a 2px border and a 24px knob. "On" shows a check mark in
/// the knob so the state is not conveyed by colour alone.
///
/// In settings, prefer [TcListRow] with a toggle trailing — the whole row is
/// the tap target and is announced as "Setting, switch, on". Use this widget
/// directly only where the design shows a toggle on its own.
class TcSwitch extends StatelessWidget {
  const TcSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  /// Null disables the toggle.
  final ValueChanged<bool>? onChanged;

  /// Required when the switch is not inside a labelled row.
  final String? semanticLabel;

  /// Track width before scaling (rows use it to plan their layout).
  static const double width = 56;
  static const double _height = 32;
  static const double _knob = 24;
  static const double _checkIcon = 16;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final duration =
        animate ? const Duration(milliseconds: 150) : Duration.zero;

    final track = AnimatedContainer(
      duration: duration,
      width: width * scale,
      height: _height * scale,
      padding: EdgeInsets.symmetric(horizontal: TcSpacing.s4 * scale),
      decoration: BoxDecoration(
        color: value ? c.bgBrand : c.bgSurfaceSunken,
        borderRadius: TcRadius.fullAll,
        border: Border.all(
          color: value ? c.borderStrong : c.borderDefault,
          width: TcBorders.medium,
        ),
      ),
      child: AnimatedAlign(
        duration: duration,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: _knob * scale,
          height: _knob * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: value ? c.textOnBrand : c.textSecondary,
            shape: BoxShape.circle,
          ),
          child: value
              ? TcIcon(AppIcons.check, size: _checkIcon, color: c.bgBrand)
              : null,
        ),
      ),
    );

    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ExcludeSemantics(child: track),
      ),
    );
  }
}
