import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// Figma "Button" styles. Use one [primary] per screen.
enum TcButtonVariant { primary, secondary, tertiary, danger }

/// Figma component "Button" (node 217:82).
///
/// Pill, min height 56, horizontal padding 24, gap 8, Label/Large text.
/// States follow Figma: Pressed, Focused (3px `border/focus` ring for
/// keyboard / switch access) and Disabled (`onPressed == null`).
///
/// When large text leaves too little room, the label is never broken inside a
/// word: the side padding shrinks first, then the icon and label together.
class TcButton extends StatelessWidget {
  const TcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TcButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.trailingIconSize = TcSizes.icon,
    this.contentGap = TcSpacing.s8,
    this.expand = true,
    this.horizontalPadding = TcSpacing.s24,
    this.minHeight = TcSizes.touchPrimary,
    this.labelStyle,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final TcButtonVariant variant;

  /// Optional leading icon asset (24px).
  final String? icon;

  /// Optional trailing icon asset (24px). Directional, so it mirrors in RTL.
  final String? trailingIcon;

  /// Size of [trailingIcon] at 100%.
  final double trailingIconSize;

  /// Gap between the label and the icons at 100%.
  final double contentGap;

  /// Horizontal padding at 100%; compact rows of several buttons reduce it.
  final double horizontalPadding;

  /// The least [horizontalPadding] is reduced to, at any size.
  static const double _minHorizontalPadding = TcSpacing.s16;

  /// Minimum height at 100% (Figma: 56, 48 for in-card links).
  final double minHeight;

  /// Replaces the default Label/Large text style.
  final TextStyle? labelStyle;

  /// Fill the available width (most buttons in the design do).
  final bool expand;

  /// A request started by this button is running: the label is replaced by a
  /// spinner, the button keeps its look and ignores taps. A screen reader
  /// still reads the label, as a disabled button.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final text = Text(label, textAlign: TextAlign.center);
    final button = TextButton(
      // While loading the button stays enabled-looking but does nothing.
      onPressed: loading && onPressed != null ? () {} : onPressed,
      style: _style(context, scale),
      child: TcWholeWords(
        sidePadding: horizontalPadding * scale,
        minSidePadding: math.min(
          horizontalPadding * scale,
          _minHorizontalPadding,
        ),
        // A hugging button keeps its label on one line.
        oneLine: !expand,
        child: loading
            ? Semantics(
                label: label,
                enabled: false,
                child: ExcludeSemantics(child: _Spinner(scale: scale)),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: contentGap * scale,
                children: [
                  if (icon != null) TcIcon(icon!),
                  // Full-width buttons let long labels (large text) wrap; a
                  // hugging button has unbounded width, where Flexible would throw.
                  expand ? Flexible(child: text) : text,
                  if (trailingIcon != null)
                    TcIcon(
                      trailingIcon!,
                      size: trailingIconSize,
                      matchTextDirection: true,
                    ),
                ],
              ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  /// A pill. A large label on several lines makes the button so tall that
  /// round ends would cut into the text, so its corners then stay as round as
  /// a one-line button's.
  OutlinedBorder _shape(BuildContext context, double scale, TextStyle style) {
    if (!isLargeText(context)) return const StadiumBorder();
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final oneLine =
        math.max(minHeight * scale, line + TcSpacing.s8 * 2 * scale);
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(oneLine / 2),
    );
  }

  ButtonStyle _style(BuildContext context, double scale) {
    final c = context.tcColors;

    Color background(Set<WidgetState> states) {
      final disabled = states.contains(WidgetState.disabled);
      final pressed = states.contains(WidgetState.pressed);
      switch (variant) {
        case TcButtonVariant.primary:
          if (disabled) return c.bgDisabled;
          return pressed ? c.bgBrandPressed : c.bgBrand;
        case TcButtonVariant.secondary:
          if (disabled) return c.bgDisabled;
          return pressed ? c.bgBrandSubtle : c.bgCanvas;
        case TcButtonVariant.tertiary:
          if (disabled) return Colors.transparent;
          return pressed ? c.bgBrandSubtle : Colors.transparent;
        case TcButtonVariant.danger:
          if (disabled) return c.bgDisabled;
          return pressed ? c.bgDanger.withValues(alpha: 0.88) : c.bgDanger;
      }
    }

    Color foreground(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return c.textDisabled;
      return switch (variant) {
        TcButtonVariant.primary => c.textOnBrand,
        TcButtonVariant.secondary || TcButtonVariant.tertiary => c.textBrand,
        TcButtonVariant.danger => c.textOnDanger,
      };
    }

    BorderSide side(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return BorderSide.none;
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: c.borderFocus, width: TcBorders.focus);
      }
      if (variant == TcButtonVariant.secondary) {
        return BorderSide(color: c.borderStrong, width: TcBorders.medium);
      }
      return BorderSide.none;
    }

    final textStyle = labelStyle ?? context.tcText.labelLarge;
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(TcSizes.touchPrimary * scale, minHeight * scale),
      ),
      padding: WidgetStatePropertyAll(
        // The horizontal padding is around the content: see [TcWholeWords].
        EdgeInsets.symmetric(vertical: TcSpacing.s8 * scale),
      ),
      shape: WidgetStatePropertyAll(_shape(context, scale, textStyle)),
      textStyle: WidgetStatePropertyAll(textStyle),
      backgroundColor: WidgetStateProperty.resolveWith(background),
      foregroundColor: WidgetStateProperty.resolveWith(foreground),
      iconColor: WidgetStateProperty.resolveWith(foreground),
      side: WidgetStateProperty.resolveWith(side),
      // Pressed colours come from the design, not from a ripple overlay.
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// The progress indicator a loading [TcButton] shows in place of its label,
/// in the label's colour.
class _Spinner extends StatelessWidget {
  const _Spinner({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    return SizedBox.square(
      dimension: TcSizes.icon * scale,
      child: CircularProgressIndicator(strokeWidth: 3, color: color),
    );
  }
}
