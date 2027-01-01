import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/assistant_profile.dart';
import 'profile_header.dart';
import 'profile_sections.dart';

/// C25 · Assistant profile.
///
/// Opened from "View profile & reviews" on an offer of C23. Shows who the
/// assistant is, with the offer and the button that accepts it pinned below
/// the scrolling profile. Back returns to C23.
///
/// Until profiles come from the API, [profile] defaults to the design's
/// sample (Peter Sherif).
class AssistantProfileView extends StatelessWidget {
  const AssistantProfileView({super.key, this.profile, this.onAccept});

  final AssistantProfile? profile;

  /// By default it opens C28 · Booking status, as Accept on the offer does.
  final VoidCallback? onAccept;

  /// Figma: space between the stacked sections.
  static const double _sectionGap = TcSpacing.s16;

  /// Figma: the offer line is 44 tall, 12 above the Accept button.
  static const double _offerGap = TcSpacing.s12;
  static const double _offerRowMinHeight = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final profile = this.profile ?? AssistantProfile.designSample();

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    TcAppBar(
                      title: LocaleKeys.assistantProfileAppBarTitle.tr(),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          TcSpacing.s24 * scale,
                          TcSpacing.s16 * scale,
                          TcSpacing.s24 * scale,
                          TcSpacing.s24 * scale,
                        ),
                        child: TcContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _sectionGap * scale,
                            children: [
                              ProfileHeader(
                                initials: profile.initials,
                                name: profile.name,
                                ratingSummary: profile.ratingSummary,
                                verifiedLabel: profile.verifiedLabel,
                              ),
                              ProfileDetailsCard(
                                area: profile.area,
                                areaLabel:
                                    LocaleKeys.assistantProfileAreaLabel.tr(),
                                experience: profile.experience,
                                experienceLabel: LocaleKeys
                                    .assistantProfileExperienceLabel
                                    .tr(),
                                languages: profile.languages,
                                languagesLabel: LocaleKeys
                                    .assistantProfileLanguagesLabel
                                    .tr(),
                                car: profile.car,
                                carLabel:
                                    LocaleKeys.assistantProfileCarLabel.tr(),
                              ),
                              ProfileSkills(
                                title: profile.skillsTitle,
                                skills: profile.skills,
                              ),
                              ProfileAboutCard(
                                title:
                                    LocaleKeys.assistantProfileAboutTitle.tr(),
                                body: profile.about,
                              ),
                              ProfileReviewsCard(
                                title: LocaleKeys.assistantProfileReviewsTitle
                                    .tr(),
                                reviews: profile.reviews,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _offerGap * scale,
                  children: [
                    _OfferLine(summary: profile.offerSummary),
                    TcButton(
                      label: profile.acceptLabel,
                      onPressed: onAccept ??
                          () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.bookingStatus),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Offer" on one side, the offer's price and status on the other.
class _OfferLine extends StatelessWidget {
  const _OfferLine({required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: AssistantProfileView._offerRowMinHeight * scale,
        ),
        child: TcWordRow(
          gap: TcSpacing.s16 * scale,
          stackedGap: TcSpacing.s4 * scale,
          leading: Text(
            LocaleKeys.assistantProfileOfferLabel.tr(),
            style: text.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          child: Text(
            summary,
            textAlign: TextAlign.end,
            style: text.labelMedium.copyWith(color: colors.textSuccess),
          ),
        ),
      ),
    );
  }
}
