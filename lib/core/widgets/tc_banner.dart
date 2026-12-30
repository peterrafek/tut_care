import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';

/// Figma "Banner" types in use. Success and Warning can be added when a
/// screen needs them.
enum TcBannerType { info, error }

/// Figma component "Banner" (node 217:190), Type=Info or Type=Error.
///
/// Subtle background with a 4px accent on the start edge, an icon and a
/// title above the message. Info is brand coloured with an info icon; Error
/// is danger coloured with a warning triangle.
class TcBanner extends StatelessWidget {
  const TcBanner({
    super.key,
    this.title,
    required this.message,
    this.type = TcBannerType.info,
  });

  final TcBannerType type;

  /// Optional. Without it the banner shows only the message.
  final String? title;
  final String message;

  static const double _accentWidth = 4;
  static const double _verticalPadding = 14;
  static const double _titleGap = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final isError = type == TcBannerType.error;
    final background = isError ? colors.bgDangerSubtle : colors.bgBrandSubtle;
    final accent = isError ? colors.borderDanger : colors.bgBrand;
    final foreground = isError ? colors.textDanger : colors.textBrand;

    // The accent is a straight bar clipped by the rounded corners. A border on
    // one side with a radius draws a thin curved crescent instead.
    return ClipRRect(
      borderRadius: TcRadius.mdAll,
      child: DecoratedBox(
        decoration: BoxDecoration(color: background),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: TcSpacing.s16 * scale + _accentWidth,
                end: TcSpacing.s16 * scale,
                top: _verticalPadding * scale,
                bottom: _verticalPadding * scale,
              ),
              child: MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TcSpacing.s12 * scale,
                  children: [
                    TcIcon(
                      isError ? AppIcons.alert : AppIcons.info,
                      color: foreground,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _titleGap * scale,
                        children: [
                          if (title != null)
                            Text(
                              title!,
                              style: text.labelMedium.copyWith(
                                color: foreground,
                              ),
                            ),
                          Text(
                            message,
                            style: text.bodyMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _accentWidth,
              child: ColoredBox(color: accent),
            ),
          ],
        ),
      ),
    );
  }
}
