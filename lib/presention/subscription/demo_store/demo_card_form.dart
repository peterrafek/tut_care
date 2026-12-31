import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/billing/demo_store.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../payment/add_card/views_model/card_input_formatters.dart';
import '../views/subscription_sheet.dart';
import 'demo_store_parts.dart';

/// The demo sheet's second step, "Add new Visa".
///
/// It only looks like a form. No code reads the fields: they have no
/// controller and no callback, so what is typed is never saved, logged or
/// sent, and is gone when the step closes. The keyboard is told not to learn
/// from them and autofill is off. Save, Cancel and Back all go back.
class DemoCardForm extends StatelessWidget {
  const DemoCardForm({super.key, required this.onDone});

  final VoidCallback onDone;

  static const double _titleTop = 17;
  static const double _titleGap = 14;
  static const double _fieldGap = 13;
  static const double _columnGap = 14;

  @override
  Widget build(BuildContext context) {
    if (!DemoStore.isAvailable) return const SizedBox.shrink();
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return SubscriptionSheet(
      children: [
        DemoStoreHeader(onBack: onDone),
        DemoStoreSection(
          top: _titleTop,
          bottom: 0,
          children: [
            TcFocusOnOpen(
              child: Text(
                LocaleKeys.addCardTitle.tr(),
                style: text.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: _titleGap * scale),
            _CardField(
              label: LocaleKeys.addCardCardNumber.tr(),
              hint: LocaleKeys.demoStoreNumberHint.tr(),
              formatters: const [cardNumberFormatter],
            ),
            SizedBox(height: _fieldGap * scale),
            _CardField(
              label: LocaleKeys.addCardName.tr(),
              hint: LocaleKeys.demoStoreNameHint.tr(),
            ),
            SizedBox(height: _fieldGap * scale),
            LayoutBuilder(
              builder: (context, constraints) {
                final expiry = _CardField(
                  label: LocaleKeys.addCardExpiry.tr(),
                  hint: LocaleKeys.addCardExpiryHint.tr(),
                  formatters: const [expiryFormatter],
                );
                final cvv = _CardField(
                  label: LocaleKeys.addCardCvv.tr(),
                  hint: LocaleKeys.demoStoreCvvHint.tr(),
                  formatters: cvvFormatters,
                  last: true,
                );
                final gap = _columnGap * scale;
                final half = (constraints.maxWidth - gap) / 2;
                // Under each other once large text doesn't fit in a half.
                if (isLargeText(context) &&
                    [expiry, cvv].any((f) => f.minWidth(context) > half)) {
                  return Column(
                    spacing: _fieldGap * scale,
                    children: [expiry, cvv],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: gap,
                  children: [Expanded(child: expiry), Expanded(child: cvv)],
                );
              },
            ),
            SizedBox(height: TcSpacing.s20 * scale),
            TcButton(
              label: LocaleKeys.addCardSave.tr(),
              labelStyle: text.labelMedium,
              onPressed: onDone,
            ),
            SizedBox(height: TcSpacing.s12 * scale),
            TcButton(
              label: LocaleKeys.addCardCancel.tr(),
              variant: TcButtonVariant.secondary,
              labelStyle: text.labelMedium,
              onPressed: onDone,
            ),
          ],
        ),
      ],
    );
  }
}

/// A label and its box, as the design draws them (lighter than `TcTextField`,
/// which also can't switch off autofill and keyboard learning).
class _CardField extends StatelessWidget {
  const _CardField({
    required this.label,
    required this.hint,
    this.formatters,
    this.last = false,
  });

  final String label;
  final String hint;

  /// Set for the digits-only fields.
  final List<TextInputFormatter>? formatters;
  final bool last;

  static const double _height = 52;
  static const double _border = 1;
  static const double _labelGap = 7;

  /// The sides don't grow with large text, which needs the width.
  static double _side(BuildContext context) =>
      TcSpacing.s16 * math.min(1, context.tcScale);

  /// With its hint on one line and the words of its label whole.
  double minWidth(BuildContext context) => math.max(
        measureText(context, label, context.tcText.caption).word,
        measureText(context, hint, context.tcText.bodyMedium).line +
            2 * _side(context),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final isNumber = formatters != null;
    // Digits keep their order in Arabic, on the side the line starts.
    final direction = isNumber ? ui.TextDirection.ltr : null;
    final style = text.bodyMedium;
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: TcRadius.mdAll,
          borderSide: BorderSide(color: color, width: width),
          // Flutter also adds the floating label's gap to the text inset.
          gapPadding: 0,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read as the field's name, not as separate text.
        ExcludeSemantics(
          child: TcWholeWords(
            child: Text(
              label,
              style: text.caption.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        SizedBox(height: _labelGap * scale),
        Semantics(
          label: label,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A hint that is too long for the field is drawn smaller.
              final fits = !isLargeText(context) ||
                  measureText(context, hint, style).line <=
                      constraints.maxWidth - 2 * _side(context);
              return TextField(
                inputFormatters: formatters,
                keyboardType:
                    isNumber ? TextInputType.number : TextInputType.name,
                textInputAction:
                    last ? TextInputAction.done : TextInputAction.next,
                textDirection: direction,
                textAlign:
                    isNumber && context.isRtl ? TextAlign.end : TextAlign.start,
                autofillHints: null,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                style: style.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: fits ? hint : null,
                  hint: fits
                      ? null
                      : TcWholeWords(
                          oneLine: true,
                          child: Text(
                            hint,
                            textDirection: direction,
                            style: style.copyWith(color: colors.textDisabled),
                          ),
                        ),
                  hintTextDirection: direction,
                  hintStyle: style.copyWith(color: colors.textDisabled),
                  isDense: true,
                  filled: true,
                  fillColor: colors.bgSurfaceRaised,
                  contentPadding: EdgeInsetsDirectional.symmetric(
                    horizontal: _side(context),
                    vertical: math.max(
                      TcSpacing.s12 * scale,
                      (_height * scale - line) / 2,
                    ),
                  ),
                  enabledBorder: border(colors.borderDefault, _border),
                  focusedBorder: border(colors.borderFocus, TcBorders.focus),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
