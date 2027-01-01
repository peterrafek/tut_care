import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/theme.dart';

/// An icon on a Live Assist button. The design draws every icon there with a
/// [lineWidth] line, however large the icon is, while `TcIcon` lets the line
/// grow with it.
class LiveIcon extends StatelessWidget {
  const LiveIcon(
    this.asset, {
    super.key,
    required this.size,
    required this.color,
    this.mirror = false,
  });

  /// Asset from `AppIcons`: a line icon in a 24 x 24 box.
  final String asset;

  /// The size on the screen, with "Text & button size" already in it.
  final double size;
  final Color color;

  /// Set for directional icons, so they mirror in RTL.
  final bool mirror;

  static const double lineWidth = TcBorders.medium;

  @override
  Widget build(BuildContext context) => SvgPicture(
        LiveIconLoader(asset, strokeWidth: lineWidth * TcSizes.icon / size),
        width: size,
        height: size,
        matchTextDirection: mirror,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        excludeFromSemantics: true,
      );
}

/// The icon file with all its lines set to [strokeWidth], in the file's own
/// units.
@visibleForTesting
class LiveIconLoader extends SvgAssetLoader {
  const LiveIconLoader(super.assetName, {required this.strokeWidth});

  final double strokeWidth;

  static final RegExp _strokeWidth = RegExp('stroke-width="[^"]*"');

  @override
  String provideSvg(ByteData? message) => super
      .provideSvg(message)
      .replaceAll(_strokeWidth, 'stroke-width="$strokeWidth"');

  // Another width is another picture, also in the picture cache.
  @override
  SvgCacheKey cacheKey(BuildContext? context) => SvgCacheKey(
        keyData: (super.cacheKey(context), strokeWidth),
        colorMapper: colorMapper,
      );

  @override
  bool operator ==(Object other) =>
      other is LiveIconLoader &&
      other.strokeWidth == strokeWidth &&
      super == other;

  @override
  int get hashCode => Object.hash(super.hashCode, strokeWidth);
}
