import 'dart:math' as math;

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

/// Where the cards' titles go, the same for all the cards of a page.
///
/// Next to the icon tile as designed, as long as every word of every title
/// fits on a line there. Otherwise under it, where there is more room; the
/// side padding then stops growing with the size, and a word that is still
/// too long makes the titles a little smaller instead of being broken up.
class HomeCardLayout {
  const HomeCardLayout._({
    required this.stacked,
    required this.sidePadding,
    required this.titleScaler,
  });

  /// For cards [width] wide with these [titles].
  factory HomeCardLayout.of(
    BuildContext context, {
    required double width,
    required List<String> titles,
  }) {
    final scale = context.tcScale;
    final scaler = MediaQuery.textScalerOf(context);
    var longest = 0.0;
    for (final title in titles) {
      final painter = TextPainter(
        text: TextSpan(text: title, style: context.tcText.titleMedium),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      longest = math.max(longest, painter.minIntrinsicWidth);
      painter.dispose();
    }

    const padding = HomeActionCard._padding;
    final inside = width - TcBorders.strong * 2;
    final besideTile = inside -
        (padding * 2 +
                TcSizes.iconTile +
                HomeActionCard._tileGap +
                HomeActionCard._chevronGap +
                TcSizes.icon) *
            scale;
    if (longest <= besideTile) {
      return HomeCardLayout._(
        stacked: false,
        sidePadding: padding * scale,
        titleScaler: scaler,
      );
    }
    final underTile = inside - padding * 2;
    return HomeCardLayout._(
      stacked: true,
      sidePadding: padding,
      titleScaler: longest <= underTile
          ? scaler
          : TextScaler.linear(scaler.scale(1) * underTile / longest),
    );
  }

  final bool stacked;
  final double sidePadding;
  final TextScaler titleScaler;
}

/// One big action on Home: an icon tile, a title and a chevron.
///
/// Figma: radius lg, 56px icon tile (radius md) with a 28px icon, 16 between
/// the tile and the title, title in Title Medium, a 24px chevron that mirrors
/// in Arabic. [HomeCardStyle.outlined] has a 2.5px strong outline; the filled
/// look swaps the tile to `on brand` so it stands out on the brand fill.
///
/// With large text on a small phone the title goes under the tile, at the
/// card's full width: see [HomeCardLayout].
///
/// The whole card is one button read as its title.
class HomeActionCard extends StatelessWidget {
  const HomeActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.style,
    required this.layout,
    required this.onTap,
  });

  /// Asset from `AppIcons`.
  final String icon;
  final String title;
  final HomeCardStyle style;
  final HomeCardLayout layout;
  final VoidCallback? onTap;

  /// Figma: space between the card's edge and its tile and chevron.
  static const double _padding = 18;

  static const double _tileGap = TcSpacing.s16;

  /// Less than the 16 after the tile, so the longest Arabic title
  /// ("اسأل الذكاء الاصطناعي") stays on one line.
  static const double _chevronGap = TcSpacing.s8;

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

    final tile = Container(
      width: TcSizes.iconTile * scale,
      height: TcSizes.iconTile * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tileColor, borderRadius: TcRadius.mdAll),
      child: TcIcon(icon, size: TcSizes.iconInTile, color: tileIconColor),
    );
    final text = Text(
      title,
      textScaler: layout.titleScaler,
      style: t.titleMedium.copyWith(color: titleColor),
    );
    final chevron = TcIcon(
      AppIcons.chevronRight,
      color: chevronColor,
      matchTextDirection: true,
    );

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
                    horizontal: layout.sidePadding,
                    vertical: _padding * scale,
                  ),
                  child: layout.stacked
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [tile, chevron],
                            ),
                            SizedBox(height: TcSpacing.s16 * scale),
                            text,
                          ],
                        )
                      : Row(
                          children: [
                            tile,
                            SizedBox(width: _tileGap * scale),
                            Expanded(child: text),
                            SizedBox(width: _chevronGap * scale),
                            chevron,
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
