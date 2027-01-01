import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// The raised card C28 puts the assistant and the meeting point in:
/// `bg/surface-raised`, a 1px `border/subtle` outline, Elevation/1.
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.padding, required this.child});

  final EdgeInsetsDirectional padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
        boxShadow: TcShadows.elevation1(colors.shadow),
      ),
      child: child,
    );
  }
}

/// A round 56px button holding one icon: call (quiet) or chat (filled).
class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final size = TcSizes.touchPrimary * context.tcScale;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Center(child: TcIcon(icon, color: foreground)),
          ),
        ),
      ),
    );
  }
}

/// Top card of C28: the assistant's name and what they do, with the call and
/// chat buttons at the end.
class BookingAssistantCard extends StatelessWidget {
  const BookingAssistantCard({
    super.key,
    required this.name,
    required this.meta,
    required this.callLabel,
    required this.messageLabel,
    required this.onCall,
    required this.onMessage,
  });

  final String name;
  final String meta;
  final String callLabel;
  final String messageLabel;

  /// Calling and chatting need a phone number and a chat service, which don't
  /// exist yet.
  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return BookingCard(
      padding: EdgeInsetsDirectional.symmetric(vertical: TcSpacing.s16 * scale),
      child: TcWordRow(
        gap: TcSpacing.s16 * scale,
        padding: TcSpacing.s16 * scale,
        stackedPadding: TcSpacing.s16,
        stackedGap: TcSpacing.s8 * scale,
        whenStacked: TcWordRowTrailing.belowStart,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: TcSpacing.s16 * scale,
          children: [
            _CircleAction(
              icon: AppIcons.phone,
              label: callLabel,
              background: colors.bgBrandSubtle,
              foreground: colors.textBrand,
              onPressed: onCall,
            ),
            _CircleAction(
              icon: AppIcons.message,
              label: messageLabel,
              background: colors.bgBrand,
              foreground: colors.textOnBrand,
              onPressed: onMessage,
            ),
          ],
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: text.titleMedium.copyWith(color: colors.textPrimary),
              ),
              Text(
                meta,
                style: text.bodyMedium.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Peter is on the way": the booking's status in a `bg/brand` card with the
/// navigation arrow in a round badge.
class BookingStatusCard extends StatelessWidget {
  const BookingStatusCard({
    super.key,
    required this.title,
    required this.message,
    this.onTap,
  });

  final String title;
  final String message;

  /// Opens the next step of the booking (C30 · Service complete).
  final VoidCallback? onTap;

  static const double _badgeSize = 56;

  /// Figma: the card is 102 tall, with 20 around its content.
  static const double _minHeight = 102;
  static const double _padding = 20;

  /// Figma: 2px between the title and the message.
  static const double _textGap = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          color: colors.bgBrand,
          borderRadius: TcRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: _minHeight * scale),
              padding: EdgeInsetsDirectional.symmetric(
                vertical: _padding * scale,
              ),
              child: TcWordRow(
                gap: TcSpacing.s16 * scale,
                padding: _padding * scale,
                stackedPadding: _padding,
                stackedGap: TcSpacing.s8 * scale,
                leading: ExcludeSemantics(
                  child: Container(
                    width: _badgeSize * scale,
                    height: _badgeSize * scale,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.textOnBrand,
                      shape: BoxShape.circle,
                    ),
                    child: TcIcon(AppIcons.navigation, color: colors.bgBrand),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _textGap * scale,
                  children: [
                    Text(
                      title,
                      style:
                          text.titleLarge.copyWith(color: colors.textOnBrand),
                    ),
                    Text(
                      message,
                      style: text.bodyLarge.copyWith(color: colors.textOnBrand),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Meeting point  12 Tahrir St entrance": a pin, the label and the place at
/// the other end. The label wraps when it is long (it did in English).
class BookingMeetingCard extends StatelessWidget {
  const BookingMeetingCard({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  /// Figma: 18 above and below the text (not on the 4-point grid).
  static const double _verticalPadding = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return BookingCard(
      padding: EdgeInsetsDirectional.symmetric(
        vertical: _verticalPadding * scale,
      ),
      child: MergeSemantics(
        child: TcWordRow(
          gap: TcSpacing.s8 * scale,
          padding: TcSpacing.s16 * scale,
          stackedPadding: TcSpacing.s16,
          stackedGap: TcSpacing.s4 * scale,
          whenStacked: TcWordRowTrailing.belowEnd,
          // Figma: the label gets a third of the room, the place the rest.
          maxTextShare: 1 / 3,
          leading: ExcludeSemantics(
            child: TcIcon(AppIcons.mapPin, color: colors.textSecondary),
          ),
          trailing: Text(
            value,
            textAlign: TextAlign.end,
            style: text.labelMedium.copyWith(color: colors.textPrimary),
          ),
          child: Text(
            label,
            style: text.bodyMedium.copyWith(color: colors.textSecondary),
          ),
        ),
      ),
    );
  }
}
