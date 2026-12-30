import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
                            onPlay: () {},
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
                      // Asking needs the questions API and voice capture for
                      // follow-ups, neither of which exists yet.
                      onMic: () {},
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
  const _QuestionBar({required this.controller, required this.onMic});

  final TextEditingController controller;
  final VoidCallback onMic;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final height = TcSizes.touchPrimary * scale;
    final hint = LocaleKeys.followUpInputHint.tr();

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: TcRadius.fullAll,
          borderSide: BorderSide(color: color, width: width),
          gapPadding: 0,
        );

    return Row(
      spacing: TcSpacing.s8 * scale,
      children: [
        Expanded(
          child: Semantics(
            label: hint,
            textField: true,
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              style: text.bodyLarge.copyWith(color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: text.bodyLarge.copyWith(color: colors.textSecondary),
                filled: true,
                fillColor: colors.bgSurfaceSunken,
                isDense: true,
                constraints: BoxConstraints(minHeight: height),
                // Figma measures the 16 from inside the 1.5 border; Flutter
                // keeps 3px free for the caret on the text's right.
                contentPadding: EdgeInsetsDirectional.fromSTEB(
                  TcSpacing.s16 * scale +
                      TcBorders.regular -
                      (context.isRtl ? 3 : 0),
                  (height - text.bodyLarge.fontSize! * text.bodyLarge.height!) /
                      2,
                  TcSpacing.s16 * scale + TcBorders.regular,
                  (height - text.bodyLarge.fontSize! * text.bodyLarge.height!) /
                      2,
                ),
                border: border(colors.borderDefault, TcBorders.regular),
                enabledBorder: border(colors.borderDefault, TcBorders.regular),
                focusedBorder: border(colors.borderFocus, TcBorders.focus),
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: LocaleKeys.commonStartVoiceInput.tr(),
          onTap: onMic,
          excludeSemantics: true,
          child: Material(
            color: colors.bgBrand,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onMic,
              child: SizedBox.square(
                dimension: height,
                child: Center(
                  child: TcIcon(AppIcons.mic, color: colors.textOnBrand),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
