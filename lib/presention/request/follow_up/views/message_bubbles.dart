import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/follow_up_message.dart';

/// Figma: bubbles are at most 280 wide.
const double _maxBubbleWidth = 280;

/// A chat bubble. The user's sit at the end in `bg/brand`; the assistant's at
/// the start in `bg/surface-sunken`. The corner next to the sender is small.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onPlay,
  });

  final FollowUpMessage message;

  /// Playing a recording needs the audio, which doesn't exist yet.
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final fromUser = message.isFromUser;
    final foreground = fromUser ? colors.textOnBrand : colors.textPrimary;

    const big = Radius.circular(TcRadius.lg);
    const small = Radius.circular(4);
    final radius = BorderRadiusDirectional.only(
      topStart: big,
      topEnd: big,
      bottomStart: fromUser ? big : small,
      bottomEnd: fromUser ? small : big,
    );

    final meta = TcWholeWords(
      child: Text(
        message.meta,
        // Figma: a sent message's time sits at the end, the assistant's
        // "AI · time" at the start.
        textAlign: fromUser ? TextAlign.end : TextAlign.start,
        style: text.caption.copyWith(color: foreground),
      ),
    );

    final Widget body;
    if (message.isVoice) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TcSpacing.s4 * scale,
        children: [
          TcWordRow(
            gap: TcSpacing.s12 * scale,
            stackedGap: TcSpacing.s4 * scale,
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: TcSpacing.s12 * scale,
              children: [
                _PlayButton(onPressed: onPlay),
                ExcludeSemantics(child: _Waveform(color: foreground)),
              ],
            ),
            child: Text(
              message.voiceDuration!,
              textAlign: TextAlign.end,
              style: text.caption.copyWith(color: foreground),
            ),
          ),
          meta,
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TcWholeWords(
            child: Text(
              message.text!,
              style: text.bodyLarge.copyWith(color: foreground),
            ),
          ),
          meta,
        ],
      );
    }

    return Align(
      alignment: fromUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _maxBubbleWidth * scale),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fromUser ? colors.bgBrand : colors.bgSurfaceSunken,
            borderRadius: radius,
          ),
          child: Padding(
            // The sides don't grow with large text, which needs the width.
            padding: EdgeInsetsDirectional.fromSTEB(
              TcSpacing.s16 * math.min(1, scale),
              (message.isVoice ? TcSpacing.s12 : TcSpacing.s16) * scale,
              TcSpacing.s16 * math.min(1, scale),
              TcSpacing.s12 * scale,
            ),
            child: body,
          ),
        ),
      ),
    );
  }
}

/// The 44px round play button of a voice question, inside a 48px tap target.
class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.onPressed});

  final VoidCallback onPressed;

  static const double _size = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final target = TcSizes.touchMin * scale;

    return Semantics(
      button: true,
      label: LocaleKeys.followUpPlayVoice.tr(),
      onTap: onPressed,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _size * scale,
        child: OverflowBox(
          minWidth: target,
          maxWidth: target,
          minHeight: target,
          maxHeight: target,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Center(
              child: Container(
                width: _size * scale,
                height: _size * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.textOnBrand,
                  shape: BoxShape.circle,
                ),
                child: TcIcon(AppIcons.play, color: colors.bgBrand),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma: 14 bars, 3 wide and 6 apart, centred on one line. In Arabic the
/// order is reversed.
class _Waveform extends StatelessWidget {
  const _Waveform({required this.color});

  final Color color;

  static const List<double> heights = [
    6, 14, 20, 10, 24, 16, 8, 18, 12, 22, 6, 14, 10, 18, //
  ];
  static const double barWidth = 3;
  static const double pitch = 6;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return CustomPaint(
      size: Size(
        ((heights.length - 1) * pitch + barWidth) * scale,
        24 * scale,
      ),
      painter: _WaveformPainter(
        color: color,
        scale: scale,
        reversed: context.isRtl,
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.color,
    required this.scale,
    required this.reversed,
  });

  final Color color;
  final double scale;
  final bool reversed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final heights =
        reversed ? _Waveform.heights.reversed.toList() : _Waveform.heights;
    final width = _Waveform.barWidth * scale;
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i] * scale;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * _Waveform.pitch * scale,
            (size.height - h) / 2,
            width,
            h,
          ),
          Radius.circular(width / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.color != color || old.scale != scale || old.reversed != reversed;
}
