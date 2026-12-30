import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_switch.dart';

/// What sits at the end of a [TcListRow] (Figma "Trailing" property).
enum TcListRowTrailing { chevron, toggle, value, none }

/// Figma component "List Row" (node 218:244).
///
/// The whole row is one tap target (min 64px): 16px horizontal / 12px
/// vertical padding, 16px gap, 40px circular leading tile, Label/Large title
/// and Body/Medium subtitle. Toggle rows are announced as one element:
/// "Setting, switch, on".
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

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: TcSizes.listRowMin * scale),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: TcSpacing.s16 * scale,
          vertical: TcSpacing.s12 * scale,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: TcSpacing.s16 * scale,
            children: [
              if (leadingIcon != null && _roomForLeading(context, constraints))
                Container(
                  width: TcSizes.listLeading * scale,
                  height: TcSizes.listLeading * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bgBrandSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: TcIcon(leadingIcon!, color: c.textBrand),
                ),
              Expanded(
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
                  ],
                ),
              ),
              ..._trailing(context, constraints.maxWidth),
            ],
          ),
        ),
      ),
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

  /// Text needs at least this much width next to the icon and the switch.
  static const double _minTextWidth = 96;

  /// At very large sizes (e.g. 200% on a phone) the decorative leading icon
  /// gives way so the title keeps enough room.
  bool _roomForLeading(BuildContext context, BoxConstraints constraints) {
    final scale = context.tcScale;
    final gap = TcSpacing.s16 * scale;
    final trailingWidth = switch (trailing) {
      TcListRowTrailing.toggle => TcSwitch.width * scale + gap,
      TcListRowTrailing.chevron ||
      TcListRowTrailing.value =>
        TcSizes.icon * scale + gap,
      TcListRowTrailing.none => 0.0,
    };
    final rest = constraints.maxWidth -
        TcSizes.listLeading * scale -
        gap -
        trailingWidth;
    return rest >= _minTextWidth;
  }

  /// A value may take up to this share of the row before it wraps.
  static const double _maxValueShare = 0.45;

  List<Widget> _trailing(BuildContext context, double rowWidth) {
    final c = context.tcColors;
    final chevron = TcIcon(
      AppIcons.chevronRight,
      color: c.textSecondary,
      matchTextDirection: true,
    );
    switch (trailing) {
      case TcListRowTrailing.chevron:
        return [chevron];
      case TcListRowTrailing.value:
        return [
          // A long value (e.g. a translated status) wraps within its share
          // instead of pushing the row past the screen edge.
          if (value != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: rowWidth * _maxValueShare),
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: context.tcText.bodyMedium.copyWith(color: c.textBrand),
              ),
            ),
          chevron,
        ];
      case TcListRowTrailing.toggle:
        // The row handles taps and semantics; the switch is visual only.
        return [
          ExcludeSemantics(
            child: IgnorePointer(
              child: TcSwitch(value: toggleValue, onChanged: onToggle),
            ),
          ),
        ];
      case TcListRowTrailing.none:
        return const [];
    }
  }
}
