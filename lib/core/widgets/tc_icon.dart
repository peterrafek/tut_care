import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/theme.dart';

/// Renders an icon from `assets/icons` (see `AppIcons`) in a theme colour.
///
/// Icon library spec: 24px, 2px stroke. The SVGs are single-colour, so they
/// are tinted here; the colour defaults to the surrounding [IconTheme]
/// (set automatically inside buttons) and then to `text/primary`.
///
/// Icons are decorative by default. Give a [semanticLabel] only when the
/// icon is the sole content of something meaningful; buttons carry their
/// own label instead.
class TcIcon extends StatelessWidget {
  const TcIcon(
    this.asset, {
    super.key,
    this.size = TcSizes.icon,
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    this.tintStrokesOnly = false,
  });

  final String asset;

  /// Size at 100%; grows with the user's "Text & button size".
  final double size;
  final Color? color;
  final String? semanticLabel;

  /// Set for directional icons (chevrons, back arrows) so they mirror in RTL.
  final bool matchTextDirection;

  /// Recolours only the strokes, for two-tone icons whose fills must keep
  /// their own colour (a full tint would flatten them).
  final bool tintStrokesOnly;

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? context.tcColors.textPrimary;
    final dimension = size * context.tcScale;
    return SvgPicture.asset(
      asset,
      width: dimension,
      height: dimension,
      matchTextDirection: matchTextDirection,
      colorMapper: tintStrokesOnly ? _StrokeColorMapper(resolvedColor) : null,
      colorFilter: tintStrokesOnly
          ? null
          : ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}

class _StrokeColorMapper extends ColorMapper {
  const _StrokeColorMapper(this.strokeColor);

  final Color strokeColor;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) =>
      attributeName == 'stroke' ? strokeColor : color;

  // The SVG cache keys on the mapper, so equal colours must compare equal.
  @override
  bool operator ==(Object other) =>
      other is _StrokeColorMapper && other.strokeColor == strokeColor;

  @override
  int get hashCode => strokeColor.hashCode;
}
