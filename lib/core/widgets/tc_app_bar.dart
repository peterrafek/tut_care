import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../constans/app_icons.dart';
import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';

/// Figma component "App Bar" (node 218:72).
///
/// 48×48 back button labelled "Back", a centred title announced as the screen
/// header, and an empty 48×48 end slot that keeps the title centred.
class TcAppBar extends StatelessWidget {
  const TcAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.titleStyle,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  /// Replaces the default Title/Medium style (some screens use a lighter one).
  final TextStyle? titleStyle;

  static const double _minHeight = 64;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final slotSize = TcSizes.touchMin * scale;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _minHeight * scale),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: TcSpacing.s8 * scale,
        ),
        child: Row(
          spacing: TcSpacing.s4 * scale,
          children: [
            MergeSemantics(
              child: Semantics(
                label: LocaleKeys.commonBack.tr(),
                child: IconButton(
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints.tight(Size.square(slotSize)),
                  style: const ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: TcIcon(
                    AppIcons.chevronLeft,
                    color: colors.textPrimary,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: (titleStyle ?? context.tcText.titleMedium).copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox.square(dimension: slotSize),
          ],
        ),
      ),
    );
  }
}
