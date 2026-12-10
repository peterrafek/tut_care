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
    required this.title,
    required this.message,
    this.type = TcBannerType.info,
  });

  final TcBannerType type;

  final String title;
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

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s16 * scale,
        vertical: _verticalPadding * scale,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: TcRadius.mdAll,
        border: BorderDirectional(
          start: BorderSide(color: accent, width: _accentWidth),
        ),
      ),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TcSpacing.s12 * scale,
          children: [
            TcIcon(isError ? AppIcons.alert : AppIcons.info, color: foreground),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _titleGap * scale,
                children: [
                  Text(
                    title,
                    style: text.labelMedium.copyWith(color: foreground),
                  ),
                  Text(
                    message,
                    style: text.bodyMedium.copyWith(color: colors.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
