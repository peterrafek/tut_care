import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';

/// Figma component "Selectable Card" (node 218:317).
///
/// Used for role, assistance type, language, theme and voice choices.
/// Selected = 3px `border/strong` + filled icon tile + checked radio, so the
/// state is never shown by colour alone. 20px padding, 16px gap, radius lg.
///
/// Announced as a radio button ("English, selected"). Set [multiSelect] for
/// "choose all that apply" lists (announced as a checkbox instead).
class TcSelectableCard extends StatelessWidget {
  const TcSelectableCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
    this.iconBuilder,
    this.multiSelect = false,
    this.semanticHint,
    this.titleLocale,
  });

  /// The language [title] is written in, when it differs from the app's
  /// (e.g. "Deutsch" on the Language screen), so screen readers pronounce
  /// it in that language and the right font is picked.
  final Locale? titleLocale;

  /// Extra screen-reader text, e.g. the position in the list ("1 of 2").
  final String? semanticHint;

  final String title;
  final String? description;

  /// Asset from `AppIcons`; null hides the icon tile.
  final String? icon;

  /// Replaces [icon] when a design needs a non-standard icon in the tile.
  /// Receives the tile's foreground colour for the current state.
  final Widget Function(Color color)? iconBuilder;
  final bool selected;
  final VoidCallback? onTap;
  final bool multiSelect;

  static const double _radio = 28;
  static const double _radioCheck = 18;

  /// Text needs at least this much width next to the tile and the radio.
  static const double _minTextWidth = 96;

  /// At very large sizes (e.g. 200% on a phone) the decorative icon tile
  /// gives way so the title keeps enough room.
  static bool _roomForTile(double scale, BoxConstraints constraints) {
    final gap = TcSpacing.s16 * scale;
    final rest = constraints.maxWidth -
        TcSizes.iconTile * scale -
        gap -
        _radio * scale -
        gap;
    return rest >= _minTextWidth;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final iconColor = selected ? c.textOnBrand : c.textBrand;

    final card = Container(
      padding: EdgeInsets.all(TcSpacing.s20 * scale),
      decoration: BoxDecoration(
        color: selected ? c.bgBrandSubtle : c.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(
          color: selected ? c.borderStrong : c.borderDefault,
          width: selected ? TcBorders.focus : TcBorders.regular,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: TcSpacing.s16 * scale,
          children: [
            if ((icon != null || iconBuilder != null) &&
                _roomForTile(scale, constraints))
              Container(
                width: TcSizes.iconTile * scale,
                height: TcSizes.iconTile * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? c.bgBrand : c.bgBrandSubtle,
                  borderRadius: TcRadius.mdAll,
                ),
                child: iconBuilder?.call(iconColor) ??
                    TcIcon(icon!, size: TcSizes.iconInTile, color: iconColor),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TcSpacing.s4 * scale,
                children: [
                  Text.rich(
                    TextSpan(text: title, locale: titleLocale),
                    locale: titleLocale,
                    style: t.titleMedium.copyWith(color: c.textPrimary),
                  ),
                  if (description != null)
                    Text(
                      description!,
                      style: t.bodyMedium.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
            Container(
              width: _radio * scale,
              height: _radio * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? c.bgBrand : null,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.borderStrong : c.borderDefault,
                  width: TcBorders.medium,
                ),
              ),
              child: selected
                  ? TcIcon(
                      AppIcons.check,
                      size: _radioCheck,
                      color: c.textOnBrand,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: !multiSelect,
        hint: semanticHint,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: TcRadius.lgAll,
            child: card,
          ),
        ),
      ),
    );
  }
}
