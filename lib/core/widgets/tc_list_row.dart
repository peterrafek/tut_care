import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_switch.dart';
import 'tc_whole_words.dart';
import 'tc_word_row.dart';

/// What sits at the end of a [TcListRow] (Figma "Trailing" property).
enum TcListRowTrailing { chevron, toggle, value, none }

/// Figma component "List Row" (node 218:244).
///
/// The whole row is one tap target (min 64px): 16px horizontal / 12px
/// vertical padding, 16px gap, 40px circular leading tile, Label/Large title
/// and Body/Medium subtitle. Toggle rows are announced as one element:
/// "Setting, switch, on".
///
/// When a word doesn't fit (large text, a small phone) the value goes under
/// the title, and then the text goes under the icon and the trailing part.
class TcListRow extends StatelessWidget {
  const TcListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.trailing = TcListRowTrailing.chevron,
    this.value,
    this.toggleValue = false,
    this.onTap,
    this.onToggle,
  });

  final String title;
  final String? subtitle;

  /// Asset from `AppIcons`; null hides the leading tile.
  final String? leadingIcon;

  final TcListRowTrailing trailing;

  /// Text shown before the chevron when [trailing] is [TcListRowTrailing.value]
  /// (e.g. the current language "English").
  final String? value;

  /// Current state when [trailing] is [TcListRowTrailing.toggle].
  final bool toggleValue;

  /// For chevron / value / none rows.
  final VoidCallback? onTap;

  /// For toggle rows — tapping anywhere on the row flips the toggle.
  final ValueChanged<bool>? onToggle;

  bool get _isToggle => trailing == TcListRowTrailing.toggle;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    final tapHandler = _isToggle
        ? (onToggle == null ? null : () => onToggle!(!toggleValue))
        : onTap;

    final leading = leadingIcon == null
        ? null
        : Container(
            width: TcSizes.listLeading * scale,
            height: TcSizes.listLeading * scale,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgBrandSubtle,
              shape: BoxShape.circle,
            ),
            child: TcIcon(leadingIcon!, color: c.textBrand),
          );

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final valueBelow = _valueBelow(context, constraints.maxWidth);
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: TcSizes.listRowMin * scale),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: TcSpacing.s12 * scale,
            ),
            child: TcWordRow(
              leading: leading,
              trailing: _trailing(
                context,
                constraints.maxWidth,
                valueBelow: valueBelow,
              ),
              gap: TcSpacing.s16 * scale,
              padding: TcSpacing.s16 * scale,
              stackedPadding: TcSpacing.s16,
              stackedGap: TcSpacing.s8 * scale,
              minTextWidth: isLargeText(context) ? _minTextWidth : 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2 * scale,
                children: [
                  Text(
                    title,
                    style: t.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: t.bodyMedium.copyWith(color: c.textSecondary),
                    ),
                  if (valueBelow)
                    Text(
                      value!,
                      style: t.bodyMedium.copyWith(color: c.textBrand),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    final row = Material(
      color: c.bgSurfaceRaised,
      child: InkWell(onTap: tapHandler, child: content),
    );

    if (_isToggle) {
      return MergeSemantics(
        child: Semantics(toggled: toggleValue, child: row),
      );
    }
    return MergeSemantics(
      child: Semantics(button: onTap != null, child: row),
    );
  }

  /// Large text goes under the icon when it would get less than this beside
  /// it.
  static const double _minTextWidth = 96;

  /// A value may take up to this share of the row before it wraps.
  static const double _maxValueShare = 0.45;

  /// Whether the value goes under the title: beside it, a word of the title
  /// or of the value would not fit.
  bool _valueBelow(BuildContext context, double width) {
    if (trailing != TcListRowTrailing.value || value == null) return false;
    final t = context.tcText;
    final scale = context.tcScale;
    final gap = TcSpacing.s16 * scale;
    final row = width - gap * 2;
    final valueRoom = row * _maxValueShare;
    final valueSize = measureText(context, value!, t.bodyMedium);
    final titleRoom = row -
        (leadingIcon == null ? 0 : TcSizes.listLeading * scale + gap) -
        math.min(valueSize.line, valueRoom) -
        TcSizes.icon * scale -
        gap * 2;
    return valueSize.word > valueRoom ||
        measureText(context, title, t.labelLarge).word > titleRoom;
  }

  Widget? _trailing(
    BuildContext context,
    double width, {
    required bool valueBelow,
  }) {
    final c = context.tcColors;
    final gap = TcSpacing.s16 * context.tcScale;
    final chevron = TcIcon(
      AppIcons.chevronRight,
      color: c.textSecondary,
      matchTextDirection: true,
    );
    switch (trailing) {
      case TcListRowTrailing.chevron:
        return chevron;
      case TcListRowTrailing.value:
        if (value == null || valueBelow) return chevron;
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            // A long value (e.g. a translated status) wraps within its share
            // instead of pushing the row past the screen edge.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (width - gap * 2) * _maxValueShare,
              ),
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: context.tcText.bodyMedium.copyWith(color: c.textBrand),
              ),
            ),
            chevron,
          ],
        );
      case TcListRowTrailing.toggle:
        // The row handles taps and semantics; the switch is visual only.
        return ExcludeSemantics(
          child: IgnorePointer(
            child: TcSwitch(value: toggleValue, onChanged: onToggle),
          ),
        );
      case TcListRowTrailing.none:
        return null;
    }
  }
}
