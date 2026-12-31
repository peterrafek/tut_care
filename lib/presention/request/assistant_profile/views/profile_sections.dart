import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/assistant_profile.dart';
import 'profile_header.dart';

/// The raised card C25 puts its details, about text and reviews in:
/// `bg/surface-raised`, a 1px `border/subtle` outline, Elevation/1.
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.child, this.padding});

  final Widget child;

  /// Replaces the default padding, whose sides don't grow with large text.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    return Container(
      padding: padding ??
          EdgeInsetsDirectional.symmetric(
            horizontal: TcSpacing.s16 * math.min(1, scale),
            vertical: TcSpacing.s16 * scale,
          ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
        boxShadow: TcShadows.elevation1(colors.shadow),
      ),
      child: child,
    );
  }
}

/// "General area / Experience / Languages / Car": an icon, a label and the
/// value pushed to the other end, separated by hairlines.
class ProfileDetailsCard extends StatelessWidget {
  const ProfileDetailsCard({
    super.key,
    required this.area,
    required this.areaLabel,
    required this.experience,
    required this.experienceLabel,
    required this.languages,
    required this.languagesLabel,
    required this.car,
    required this.carLabel,
  });

  final String area;
  final String areaLabel;
  final String experience;
  final String experienceLabel;
  final String languages;
  final String languagesLabel;
  final String car;
  final String carLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    final rows = [
      _DetailRow(icon: AppIcons.mapPin, label: areaLabel, value: area),
      _DetailRow(
        icon: AppIcons.clock,
        label: experienceLabel,
        value: experience,
      ),
      _DetailRow(icon: AppIcons.globe, label: languagesLabel, value: languages),
      _DetailRow(icon: AppIcons.navigation, label: carLabel, value: car),
    ];

    return ProfileCard(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s16 * math.min(1, scale),
        vertical: TcSpacing.s8 * scale,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: colors.borderSubtle),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final String value;

  /// Figma: 44px rows with 24px of text, so 10px above and below, and a 20px
  /// icon 12px before the label.
  static const double _verticalPadding = 10;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: _verticalPadding * scale,
        ),
        child: TcWordRow(
          gap: TcSpacing.s12 * scale,
          stackedGap: TcSpacing.s4 * scale,
          whenStacked: TcWordRowTrailing.belowEnd,
          maxTrailingShare: .6,
          leading: ExcludeSemantics(
            child: TcIcon(icon, size: _iconSize, color: colors.textSecondary),
          ),
          trailing: Text(
            value,
            textAlign: TextAlign.end,
            style: text.labelMedium.copyWith(color: colors.textPrimary),
          ),
          child: Text(
            label,
            style: text.bodyMedium.copyWith(color: colors.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// "Skills (in Peter's words)": a title and the skills as outlined pills that
/// wrap onto as many lines as they need.
class ProfileSkills extends StatelessWidget {
  const ProfileSkills({super.key, required this.title, required this.skills});

  final String title;
  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: TcSpacing.s16 * scale,
      children: [
        Semantics(
          header: true,
          child: TcWholeWords(
            child: Text(
              title,
              style: text.titleMedium.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          child: Wrap(
            spacing: TcSpacing.s8 * scale,
            runSpacing: TcSpacing.s8 * scale,
            children: [for (final skill in skills) _SkillChip(label: skill)],
          ),
        ),
      ],
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label});

  final String label;

  static const double _minHeight = 44;

  static const double _horizontalPadding = TcSpacing.s16;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return Container(
      constraints: BoxConstraints(minHeight: _minHeight * scale),
      padding: EdgeInsetsDirectional.symmetric(
        vertical: TcSpacing.s8 * scale,
      ),
      decoration: BoxDecoration(
        color: colors.bgCanvas,
        borderRadius: TcRadius.fullAll,
        border: Border.all(
          color: colors.borderDefault,
          width: TcBorders.regular,
        ),
      ),
      // Hugs the text across, and centres it when the pill is taller than the
      // text.
      child: Center(
        widthFactor: 1,
        child: TcWholeWords(
          sidePadding: _horizontalPadding * scale,
          minSidePadding: TcSpacing.s8,
          child: Text(
            label,
            style:
                context.tcText.labelMedium.copyWith(color: colors.textPrimary),
          ),
        ),
      ),
    );
  }
}

/// "About": a title and a paragraph in a [ProfileCard].
class ProfileAboutCard extends StatelessWidget {
  const ProfileAboutCard({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: TcSpacing.s4 * scale,
        children: [
          Semantics(
            header: true,
            child: TcWholeWords(
              child: Text(
                title,
                style: text.titleMedium.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
          TcWholeWords(
            child: Text(body,
                style: text.bodyLarge.copyWith(color: colors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

/// "Recent reviews": the reviewer's name with their stars, then what they
/// wrote.
class ProfileReviewsCard extends StatelessWidget {
  const ProfileReviewsCard({
    super.key,
    required this.title,
    required this.reviews,
  });

  final String title;
  final List<AssistantReview> reviews;

  /// Figma: the gaps in this card are 14 under the title, 26 between reviews
  /// and 8 more than the card padding under the last one. None are on the
  /// 4-point grid.
  static const double _titleGap = 14;
  static const double _reviewGap = 26;
  static const double _endGap = 8;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _titleGap * scale,
        children: [
          Semantics(
            header: true,
            child: TcWholeWords(
              child: Text(
                title,
                style: text.titleMedium.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: _endGap * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _reviewGap * scale,
              children: [
                for (final review in reviews)
                  _ReviewItem(review: review, text: text, colors: colors),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({
    required this.review,
    required this.text,
    required this.colors,
  });

  final AssistantReview review;
  final TcTextStyles text;
  final TcColors colors;

  static const double _starSize = 16;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: TcSpacing.s4 * scale,
        children: [
          // The stars go under a name that leaves them no room.
          Wrap(
            spacing: TcSpacing.s8 * scale,
            runSpacing: TcSpacing.s4 * scale,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TcWholeWords(
                child: Text(
                  review.reviewer,
                  style: text.labelMedium.copyWith(color: colors.textPrimary),
                ),
              ),
              ProfileStars(
                size: _starSize,
                count: review.stars,
                semanticsLabel: starsLabel(context, review.stars),
              ),
            ],
          ),
          TcWholeWords(
            child: Text(
              review.text,
              style: text.bodyMedium.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
