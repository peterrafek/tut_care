import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../accessibility/tc_focus_on_open.dart';
import '../constans/app_icons.dart';
import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import 'tc_icon.dart';
import 'tc_whole_words.dart';

/// Figma component "App Bar" (node 218:72).
///
/// 48×48 back button labelled "Back", a centred title announced as the screen
/// header, and an empty 48×48 end slot that keeps the title centred.
///
/// When large text leaves too little room for the title's longest word, the
/// title takes the empty slot too.
class TcAppBar extends StatelessWidget {
  const TcAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.titleStyle,
    this.focusTitle = true,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  /// Replaces the default Title/Medium style (some screens use a lighter one).
  final TextStyle? titleStyle;

  /// Moves a screen reader's focus to the title when the screen opens. Off
  /// when the screen has another title that takes it.
  final bool focusTitle;

  static const double _minHeight = 64;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final slotSize = TcSizes.touchMin * scale;
    final style = titleStyle ?? context.tcText.titleMedium;
    final longestWord = measureText(context, title, style).word;
    final heading = TcWholeWords(
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: style.copyWith(color: colors.textPrimary),
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _minHeight * scale),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: TcSpacing.s8 * scale,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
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
                child: focusTitle
                    ? TcFocusOnOpen(child: heading)
                    : Semantics(header: true, child: heading),
              ),
              if (longestWord <=
                  constraints.maxWidth - (slotSize + TcSpacing.s4 * scale) * 2)
                SizedBox.square(dimension: slotSize),
            ],
          ),
        ),
      ),
    );
  }
}
