import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/phone/phone_number.dart';
import '../../../../core/theme/theme.dart';

/// Figma "6-digit code": one hidden text field drawn as six boxes, so SMS
/// autofill and screen readers treat the code as a single input.
class VerificationCodeField extends StatefulWidget {
  const VerificationCodeField({
    super.key,
    required this.semanticLabel,
    this.controller,
    this.enabled = true,
    this.hasError = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String semanticLabel;

  /// Lets the screen read the code; the field makes its own when null.
  final TextEditingController? controller;
  final bool enabled;

  /// Draws the boxes with the error border.
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<VerificationCodeField> createState() => _VerificationCodeFieldState();
}

class _VerificationCodeFieldState extends State<VerificationCodeField> {
  static const int _length = 6;

  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  final _focusNode = FocusNode();

  /// The code was refused and not changed since.
  bool _refused = false;

  @override
  void didUpdateWidget(VerificationCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) _refused = true;
  }

  /// A refused code stays to be checked. All six boxes are full then, so the
  /// next digit starts a new code instead of being dropped.
  TextEditingValue _startOver(TextEditingValue old, TextEditingValue typed) {
    final refused = _refused;
    if (typed.text != old.text) _refused = false;
    final full = old.text.length == _length;
    if (!refused || !full || typed.text.length <= _length) return typed;
    if (!typed.text.startsWith(old.text)) return typed;
    final added = typed.text.substring(_length);
    return TextEditingValue(
      text: added,
      selection: TextSelection.collapsed(offset: added.length),
    );
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// The box waiting for the next digit; the last box once the code is full.
  int? get _activeIndex => _focusNode.hasFocus
      ? _controller.text.characters.length.clamp(0, _length - 1)
      : null;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;

    return Stack(
      children: [
        ExcludeSemantics(
          child: ListenableBuilder(
            listenable: Listenable.merge([_controller, _focusNode]),
            builder: (context, _) {
              final digits = _controller.text.characters.toList();
              return Row(
                spacing: TcSpacing.s8 * scale,
                children: [
                  for (var i = 0; i < _length; i++)
                    Expanded(
                      child: _DigitBox(
                        digit: i < digits.length ? digits[i] : '',
                        active: i == _activeIndex,
                        error: widget.hasError,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            // Fully transparent widgets are otherwise hidden from screen
            // readers.
            alwaysIncludeSemantics: true,
            child: Semantics(
              label: widget.semanticLabel,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                onTap: _moveCaretToEnd,
                inputFormatters: [
                  // Arabic digits become 0-9; a pasted code with spaces or
                  // dashes keeps only its digits.
                  const _AsciiDigits(),
                  FilteringTextInputFormatter.digitsOnly,
                  TextInputFormatter.withFunction(_startOver),
                  LengthLimitingTextInputFormatter(_length),
                ],
                decoration: const InputDecoration.collapsed(hintText: ''),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Digits are always added after the last one, wherever the boxes are tapped.
  void _moveCaretToEnd() {
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }
}

/// Turns Arabic-Indic digits (٠-٩) into 0-9 as they are typed or pasted.
class _AsciiDigits extends TextInputFormatter {
  const _AsciiDigits();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final converted = PhoneNumber.digitsToAscii(newValue.text);
    return converted == newValue.text
        ? newValue
        : newValue.copyWith(text: converted);
  }
}

/// One Figma "Digit" box: 64px tall, 3px focus ring on the active box.
class _DigitBox extends StatelessWidget {
  const _DigitBox({
    required this.digit,
    required this.active,
    required this.error,
  });

  final String digit;
  final bool active;
  final bool error;

  static const double _minHeight = 64;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return Container(
      constraints: BoxConstraints(minHeight: _minHeight * scale),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.mdAll,
        border: Border.all(
          color: error
              ? colors.borderDanger
              : active
                  ? colors.borderFocus
                  : colors.borderDefault,
          width: active
              ? TcBorders.focus
              : error
                  ? TcBorders.medium
                  : TcBorders.regular,
        ),
      ),
      child: Text(
        digit,
        style: context.tcText.titleLarge.copyWith(color: colors.textPrimary),
      ),
    );
  }
}
