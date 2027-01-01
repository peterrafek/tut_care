import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../accessibility/tc_ui_scale.dart';
import '../constans/app_icons.dart';
import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// Figma component "Text Field" (node 218:293).
///
/// Visible label above the field (never placeholder-only), optional mic
/// button for dictation, helper text below. Error = 2px red border + alert
/// icon + red helper text (announced to screen readers).
///
/// Field: min height 56, radius md, padding start 16 / end 8, Body/Large.
/// Borders: default 1.5 `border/default`, focused 3 `border/focus`,
/// error 2 `border/danger`.
///
/// When large text leaves too little room, the padding and the mic keep their
/// 100% size and the hint goes over several lines instead of being cut off.
class TcTextField extends StatelessWidget {
  const TcTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.helperText,
    this.errorText,
    this.onMicTap,
    this.micSemanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.autofocus = false,
    this.fieldMinHeight = TcSizes.touchPrimary,
    this.textDirection,
    this.textAlign = TextAlign.start,
  });

  /// Minimum height of the input box, before scaling. Figma's default is 56;
  /// the "Filled" state is taller.
  final double fieldMinHeight;

  /// Overrides the reading direction of the value (e.g. a phone number
  /// stays left-to-right in Arabic).
  final ui.TextDirection? textDirection;
  final TextAlign textAlign;

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Placeholder inside the field.
  final String? hint;
  final String? helperText;

  /// When set, the field shows its error state and this text replaces
  /// [helperText].
  final String? errorText;

  /// Shows the mic button (Figma "voiceInput"). Every free-text field in the
  /// design offers voice input.
  final VoidCallback? onMicTap;

  /// Defaults to "Start voice input".
  final String? micSemanticLabel;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  /// Use null for a field that grows with its content (Figma "Filled" state
  /// shows a two-line value).
  final int? maxLines;
  final int? minLines;
  final bool enabled;
  final bool autofocus;

  bool get _hasError => errorText != null && errorText!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: TcRadius.mdAll,
          borderSide: BorderSide(color: color, width: width),
          // The label sits above the field, so the floating-label gap, which
          // Flutter also adds to the text inset, must stay out.
          gapPadding: 0,
        );

    final idleBorder = _hasError
        ? border(c.borderDanger, TcBorders.medium)
        : border(c.borderDefault, TcBorders.regular);
    final focusBorder = _hasError
        ? border(c.borderDanger, TcBorders.medium)
        : border(c.borderFocus, TcBorders.focus);

    // InputDecoration.constraints doesn't stretch the box, so the minimum
    // height comes from vertical padding around one line of text.
    final bodyStyle = t.bodyLarge;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(bodyStyle.fontSize!) *
            bodyStyle.height!;
    final verticalPadding = math.max(
      TcSpacing.s12 * scale,
      (fieldMinHeight * scale - lineHeight) / 2,
    );

    TextField field({required bool tight}) => TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          minLines: minLines,
          enabled: enabled,
          autofocus: autofocus,
          textDirection: textDirection,
          textAlign: textAlign,
          // Reveals the whole box above the keyboard, not just the caret line.
          scrollPadding: EdgeInsets.all(verticalPadding + TcSpacing.s8 * scale),
          style: t.bodyLarge.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: tight ? null : hint,
            hintStyle: t.bodyLarge.copyWith(color: c.textSecondary),
            hint: !tight || hint == null
                ? null
                : TcWholeWords(
                    child: Text(
                      hint!,
                      textAlign: textAlign,
                      style: t.bodyLarge.copyWith(color: c.textSecondary),
                    ),
                  ),
            filled: true,
            fillColor: c.bgSurfaceRaised,
            isDense: true,
            constraints: BoxConstraints(minHeight: fieldMinHeight * scale),
            // Figma measures the padding from inside the 1.5 border. Flutter
            // also keeps 3px free for the caret on the right of the text, which
            // in RTL is the side the text starts from.
            contentPadding: EdgeInsetsDirectional.fromSTEB(
              TcSpacing.s16 * (tight ? math.min(1, scale) : scale) +
                  TcBorders.regular -
                  (context.isRtl ? 3 : 0),
              verticalPadding,
              TcSpacing.s8 * (tight ? math.min(1, scale) : scale) +
                  TcBorders.regular,
              verticalPadding,
            ),
            enabledBorder: idleBorder,
            disabledBorder: idleBorder,
            focusedBorder: focusBorder,
            suffixIcon: onMicTap == null
                ? null
                : TcUiScale(
                    factor: tight ? math.min(1, scale) : scale,
                    child: Builder(builder: _micButton),
                  ),
            suffixIconConstraints: BoxConstraints(
              minWidth: (TcSizes.fieldVoiceButton + TcSpacing.s8) *
                  (tight ? math.min(1, scale) : scale),
              minHeight: TcSizes.fieldVoiceButton *
                  (tight ? math.min(1, scale) : scale),
            ),
          ),
        );

    final message = _hasError ? errorText : helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TcSpacing.s8 * scale,
      children: [
        // The label is read as part of the field, not as separate text.
        ExcludeSemantics(
          child: TcWholeWords(
            child: Text(
              label,
              style: t.labelMedium.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        Semantics(
          label: label,
          child: LayoutBuilder(
            builder: (context, constraints) => field(
              tight: _isTight(context, constraints.maxWidth, bodyStyle),
            ),
          ),
        ),
        if (message != null && message.isNotEmpty)
          Semantics(
            liveRegion: _hasError,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6 * scale,
              children: [
                if (_hasError)
                  Padding(
                    padding: EdgeInsets.only(top: 3 * scale),
                    child: TcIcon(
                      AppIcons.alert,
                      size: 18,
                      color: c.textDanger,
                    ),
                  ),
                Expanded(
                  child: TcWholeWords(
                    child: Text(
                      message,
                      style: t.bodyMedium.copyWith(
                        color: _hasError ? c.textDanger : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Whether the hint doesn't fit on one line, or there is hardly room to see
  /// what is typed.
  bool _isTight(BuildContext context, double width, TextStyle style) {
    final scale = context.tcScale;
    final mic = onMicTap == null
        ? TcSpacing.s8 * scale
        : (TcSizes.touchMin + TcSpacing.s8) * scale;
    // Flutter keeps this free for the caret.
    const caret = 3;
    final room =
        width - (TcSpacing.s16 * scale + TcBorders.regular * 2) - mic - caret;
    final hintWidth =
        hint == null ? 0.0 : measureText(context, hint!, style).line;
    final fewLetters =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * 5;
    return room < math.max(hintWidth, fewLetters);
  }

  Widget _micButton(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final size = TcSizes.fieldVoiceButton * scale;
    // The circle is drawn at Figma's 44; the tap target extends to 48.
    final tapSize = TcSizes.touchMin * scale;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        end: TcSpacing.s8 * scale + TcBorders.regular - (tapSize - size) / 2,
      ),
      child: Semantics(
        button: true,
        label: micSemanticLabel ?? LocaleKeys.commonStartVoiceInput.tr(),
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onMicTap,
            radius: size / 2,
            child: SizedBox.square(
              dimension: tapSize,
              child: Center(
                child: Ink(
                  width: size,
                  height: size,
                  decoration: ShapeDecoration(
                    color: c.bgBrandSubtle,
                    shape: const CircleBorder(),
                  ),
                  child: Center(
                    child: TcIcon(AppIcons.mic, color: c.textBrand),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
