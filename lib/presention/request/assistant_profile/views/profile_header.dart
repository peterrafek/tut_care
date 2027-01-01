import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// A row of filled stars in `text/warning`, as C25 shows the rating.
///
/// Decorative: the rating is also written as text beside it. It carries a
/// screen-reader label only when [semanticsLabel] is given.
class ProfileStars extends StatelessWidget {
  const ProfileStars({
    super.key,
    required this.size,
    this.count = 5,
    this.semanticsLabel,
  });

  /// Size of one star at 100%. Figma sets the stars edge to edge.
  final double size;
  final int count;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final color = context.tcColors.textWarning;
    final stars = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          TcIcon(AppIcons.starFilled, size: size, color: color),
      ],
    );
    if (semanticsLabel == null) return ExcludeSemantics(child: stars);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: stars,
    );
  }
}

/// Top of C25: the avatar with the assistant's initials, their name, the
/// rating line and the "reviewed by Tut Care" pill. All centred.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.initials,
    required this.name,
    required this.ratingSummary,
    required this.verifiedLabel,
  });

  final String initials;
  final String name;
  final String ratingSummary;
  final String verifiedLabel;

  static const double _avatarSize = 88;
  static const double _starSize = 20;

  /// Figma: the pill's 20px shield sits 10 from its start edge and 4 from the
  /// text, which ends 12 from the other edge. Not all on the 4-point grid.
  static const double _pillIconSize = 20;
  static const double _pillStartPadding = 10;
  static const double _pillEndPadding = 12;
  static const double _pillVerticalPadding = 6;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return Column(
      children: [
        ExcludeSemantics(
          child: Container(
            width: _avatarSize * scale,
            height: _avatarSize * scale,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.bgBrandSubtle,
              shape: BoxShape.circle,
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Text(
              initials,
              style: text.titleLarge.copyWith(color: colors.textBrand),
            ),
          ),
        ),
        SizedBox(height: TcSpacing.s8 * scale),
        Semantics(
          header: true,
          child: TcWholeWords(
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: text.titleLarge.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        SizedBox(height: TcSpacing.s8 * scale),
        // The rating is read as text; the stars only repeat it.
        // Large text goes under them.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: TcSpacing.s4 * scale,
          runSpacing: TcSpacing.s4 * scale,
          children: [
            const ProfileStars(size: _starSize),
            TcWholeWords(
              child: Text(
                ratingSummary,
                textAlign: TextAlign.center,
                style: text.bodyMedium.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
        SizedBox(height: TcSpacing.s8 * scale),
        Container(
          padding: EdgeInsetsDirectional.fromSTEB(
            _pillStartPadding * scale,
            _pillVerticalPadding * scale,
            _pillEndPadding * scale,
            _pillVerticalPadding * scale,
          ),
          decoration: BoxDecoration(
            color: colors.bgSuccessSubtle,
            borderRadius: TcRadius.fullAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: TcSpacing.s4 * scale,
            children: [
              ExcludeSemantics(
                child: TcIcon(
                  AppIcons.shieldCheck,
                  size: _pillIconSize,
                  color: colors.textSuccess,
                ),
              ),
              Flexible(
                child: TcWholeWords(
                  child: Text(
                    verifiedLabel,
                    style: text.caption.copyWith(color: colors.textSuccess),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Screen-reader text for a row of [stars] stars, e.g. "5 out of 5 stars".
String starsLabel(BuildContext context, int stars) =>
    LocaleKeys.assistantProfileStarsValue
        .tr(args: [context.localDigits('$stars')]);
