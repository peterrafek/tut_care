import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/follow_up_message.dart';
import 'message_bubbles.dart';

/// I08 · Follow-up conversation.
///
/// Opened by the message button on C28. Shows the questions the client asked
/// and the answers, with a field to type a new question and a mic button for
/// asking by voice. Back returns to C28.
///
/// Until conversations come from the API, [messages] defaults to the
/// design's sample.
class FollowUpView extends StatefulWidget {
  const FollowUpView({super.key, this.messages});

  final List<FollowUpMessage>? messages;

  @override
  State<FollowUpView> createState() => _FollowUpViewState();
}

class _FollowUpViewState extends State<FollowUpView> {
  final _controller = TextEditingController();

  /// Figma: space between bubbles.
  static const double _gap = TcSpacing.s12;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Asking, typed or by voice, needs the AI, which isn't connected yet. What
  /// was typed stays, and the microphone isn't opened.
  void _ask() =>
      showNotAvailable(context, message: LocaleKeys.liveAssistAskUnavailable);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final messages = widget.messages ?? FollowUpMessage.designSample();

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TcAppBar(title: LocaleKeys.followUpAppBarTitle.tr()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    TcSpacing.s24 * scale,
                    TcSpacing.s16 * scale,
                    TcSpacing.s24 * scale,
                    TcSpacing.s16 * scale,
                  ),
                  child: TcContentWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap * scale,
                      children: [
                        for (final message in messages)
                          MessageBubble(
                            message: message,
                            // Playback needs the recording, which isn't
                            // stored yet.
                            onPlay: () => showNotAvailable(context),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  // Figma: 24 below the field, above the system gesture area.
                  padding: EdgeInsetsDirectional.fromSTEB(
                    TcSpacing.s24 * scale,
                    0,
                    TcSpacing.s24 * scale,
                    TcSpacing.s24 * scale,
                  ),
                  child: TcContentWidth(
                    child: _QuestionBar(
                      controller: _controller,
                      onAsk: _ask,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pill-shaped field for a new question and the round mic button after
/// it.
class _QuestionBar extends StatelessWidget {
  const _QuestionBar({required this.controller, required this.onAsk});

  final TextEditingController controller;

  /// The microphone, or Send on the keyboard.
  final VoidCallback onAsk;

  /// What Flutter keeps free for the caret.
  static const double _caret = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final height = TcSizes.touchPrimary * scale;
    final hint = LocaleKeys.followUpInputHint.tr();

    final hintStyle = text.bodyLarge.copyWith(color: colors.textSecondary);

    return LayoutBuilder(
      builder: (context, constraints) {
        // The question needs the width when its hint doesn't fit on one line:
        // the hint wraps, and the rest keeps its size at 100%.
        final room = constraints.maxWidth -
            (TcSizes.touchPrimary + TcSpacing.s8 + TcSpacing.s16 * 2) * scale -
            TcBorders.regular * 2 -
            _caret;
        final tight = measureText(context, hint, hintStyle).line > room;
        final size = tight ? math.min(1.0, scale) : scale;

        OutlineInputBorder border(Color color, double width) =>
            OutlineInputBorder(
              borderRadius: tight ? TcRadius.xlAll : TcRadius.fullAll,
              borderSide: BorderSide(color: color, width: width),
              gapPadding: 0,
            );

        return Row(
          spacing: TcSpacing.s8 * size,
          children: [
            Expanded(
              child: Semantics(
                label: hint,
                textField: true,
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  // Keeps the keyboard and the text.
                  onEditingComplete: onAsk,
                  style: text.bodyLarge.copyWith(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: tight ? null : hint,
                    hintStyle: hintStyle,
                    hint: tight
                        ? TcWholeWords(child: Text(hint, style: hintStyle))
                        : null,
                    filled: true,
                    fillColor: colors.bgSurfaceSunken,
                    isDense: true,
                    constraints: BoxConstraints(minHeight: height),
                    // Figma measures the 16 from inside the 1.5 border; Flutter
                    // keeps 3px free for the caret on the text's right.
                    contentPadding: EdgeInsetsDirectional.fromSTEB(
                      TcSpacing.s16 * size +
                          TcBorders.regular -
                          (context.isRtl ? 3 : 0),
                      (height -
                              text.bodyLarge.fontSize! *
                                  text.bodyLarge.height!) /
                          2,
                      TcSpacing.s16 * size + TcBorders.regular,
                      (height -
                              text.bodyLarge.fontSize! *
                                  text.bodyLarge.height!) /
                          2,
                    ),
                    border: border(colors.borderDefault, TcBorders.regular),
                    enabledBorder:
                        border(colors.borderDefault, TcBorders.regular),
                    focusedBorder: border(colors.borderFocus, TcBorders.focus),
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: LocaleKeys.commonStartVoiceInput.tr(),
              onTap: onAsk,
              excludeSemantics: true,
              child: Material(
                color: colors.bgBrand,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onAsk,
                  child: SizedBox.square(
                    dimension: TcSizes.touchPrimary * size,
                    child: Center(
                      child: TcIcon(AppIcons.mic,
                          size: TcSizes.icon * size / scale,
                          color: colors.textOnBrand),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
