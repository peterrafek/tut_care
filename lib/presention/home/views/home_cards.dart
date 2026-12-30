import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/tc_icon.dart';

/// The two looks of a [HomeActionCard].
enum HomeCardStyle {
  /// Raised surface with a strong outline: the main action.
  outlined,

  /// Filled with the brand colour: the other actions.
  filled,
}

/// One big action on Home: an icon tile, a title and a chevron.
///
/// Figma: radius lg, 56px icon tile (radius md) with a 28px icon, 16 between
/// the tile and the title, title in Title Medium, a 24px chevron that mirrors
/// in Arabic. [HomeCardStyle.outlined] has a 2.5px strong outline; the filled
/// look swaps the tile to `on brand` so it stands out on the brand fill.
///
/// The whole card is one button read as its title.
class HomeActionCard extends StatelessWidget {
  const HomeActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.style,
    required this.onTap,
  });

  /// Asset from `AppIcons`.
  final String icon;
  final String title;
  final HomeCardStyle style;
  final VoidCallback? onTap;

  /// Figma: space between the card's edge and its tile and chevron.
  static const double _padding = 18;

  /// Smallest the card goes: the tile plus its padding.
  static double minHeight(double scale) =>
      (TcSizes.iconTile + _padding * 2) * scale;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final outlined = style == HomeCardStyle.outlined;

    final fill = outlined ? c.bgSurfaceRaised : c.bgBrand;
    final titleColor = outlined ? c.textPrimary : c.textOnBrand;
    final tileColor = outlined ? c.bgBrandSubtle : c.textOnBrand;
    final tileIconColor = c.textBrand;
    final chevronColor = outlined ? c.textBrand : c.textOnBrand;

    return Semantics(
      container: true,
      button: true,
      label: title,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: TcRadius.lgAll,
              border: outlined
                  ? Border.all(color: c.borderStrong, width: TcBorders.strong)
                  : null,
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: TcRadius.lgAll,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight(scale)),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: _padding * scale,
                    vertical: _padding * scale,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: TcSizes.iconTile * scale,
                        height: TcSizes.iconTile * scale,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: TcRadius.mdAll,
                        ),
                        child: TcIcon(
                          icon,
                          size: TcSizes.iconInTile,
                          color: tileIconColor,
                        ),
                      ),
                      SizedBox(width: TcSpacing.s16 * scale),
                      Expanded(
                        child: Text(
                          title,
                          style: t.titleMedium.copyWith(color: titleColor),
                        ),
                      ),
                      // Less than the 16 after the tile, so the longest Arabic
                      // title ("اسأل الذكاء الاصطناعي") stays on one line.
                      SizedBox(width: TcSpacing.s8 * scale),
                      TcIcon(
                        AppIcons.chevronRight,
                        color: chevronColor,
                        matchTextDirection: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
