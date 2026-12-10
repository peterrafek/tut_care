import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/theme.dart';

/// Figma "6-digit code": one hidden text field drawn as six boxes, so SMS
/// autofill and screen readers treat the code as a single input.
class VerificationCodeField extends StatefulWidget {
  const VerificationCodeField({super.key, required this.semanticLabel});

  final String semanticLabel;

  @override
  State<VerificationCodeField> createState() => _VerificationCodeFieldState();
}

class _VerificationCodeFieldState extends State<VerificationCodeField> {
  static const int _length = 6;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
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
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                onTap: _moveCaretToEnd,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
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

/// One Figma "Digit" box: 64px tall, 3px focus ring on the active box.
class _DigitBox extends StatelessWidget {
  const _DigitBox({required this.digit, required this.active});

  final String digit;
  final bool active;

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
          color: active ? colors.borderFocus : colors.borderDefault,
          width: active ? TcBorders.focus : TcBorders.regular,
        ),
      ),
      child: Text(
        digit,
        style: context.tcText.titleLarge.copyWith(color: colors.textPrimary),
      ),
    );
  }
}
