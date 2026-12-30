import 'package:easy_localization/easy_localization.dart';

import '../../../../core/l10n/locale_keys.dart';

/// One review shown on C25.
class AssistantReview {
  const AssistantReview({
    required this.reviewer,
    required this.text,
    this.stars = 5,
  });

  final String reviewer;
  final String text;

  /// Out of 5.
  final int stars;
}

/// What C25 · Assistant profile shows about an assistant.
///
/// The values are display text, already in the app language. Until profiles
/// come from the API the screen shows the design's sample, [designSample].
class AssistantProfile {
  const AssistantProfile({
    required this.name,
    required this.initials,
    required this.ratingSummary,
    required this.verifiedLabel,
    required this.area,
    required this.experience,
    required this.languages,
    required this.car,
    required this.skillsTitle,
    required this.skills,
    required this.about,
    required this.reviews,
    required this.offerSummary,
    required this.acceptLabel,
  });

  /// Peter Sherif: the assistant whose offer C23 shows first.
  factory AssistantProfile.designSample() => AssistantProfile(
        name: LocaleKeys.yourRequestOffer1Name.tr(),
        initials: LocaleKeys.yourRequestOffer1Initials.tr(),
        ratingSummary: LocaleKeys.assistantProfileRating.tr(),
        verifiedLabel: LocaleKeys.assistantProfileVerified.tr(),
        area: LocaleKeys.assistantProfileArea.tr(),
        experience: LocaleKeys.assistantProfileExperience.tr(),
        languages: LocaleKeys.assistantProfileLanguages.tr(),
        car: LocaleKeys.assistantProfileCar.tr(),
        skillsTitle: LocaleKeys.assistantProfileSkillsTitle.tr(),
        skills: [
          LocaleKeys.assistantProfileSkill1.tr(),
          LocaleKeys.assistantProfileSkill2.tr(),
          LocaleKeys.assistantProfileSkill3.tr(),
          LocaleKeys.assistantProfileSkill4.tr(),
        ],
        about: LocaleKeys.assistantProfileAbout.tr(),
        reviews: [
          AssistantReview(
            reviewer: LocaleKeys.assistantProfileReview1Name.tr(),
            text: LocaleKeys.assistantProfileReview1Text.tr(),
          ),
          AssistantReview(
            reviewer: LocaleKeys.assistantProfileReview2Name.tr(),
            text: LocaleKeys.assistantProfileReview2Text.tr(),
          ),
        ],
        offerSummary: LocaleKeys.assistantProfileOfferValue.tr(),
        acceptLabel: LocaleKeys.assistantProfileAccept.tr(),
      );

  final String name;
  final String initials;

  /// Rating and number of reviews, e.g. "4.8 · 126 reviews".
  final String ratingSummary;

  /// What Tut Care checked, e.g. "ID & documents reviewed by Tut Care".
  final String verifiedLabel;

  /// General area and distance.
  final String area;
  final String experience;
  final String languages;

  /// Whether the assistant has a car ("Yes" / "No").
  final String car;

  /// "Skills (in Peter's words)".
  final String skillsTitle;
  final List<String> skills;
  final String about;
  final List<AssistantReview> reviews;

  /// The assistant's offer on the request, e.g. "80 EGP · accepts your price".
  final String offerSummary;

  /// Label of the button that accepts the offer, e.g. "Accept Peter · 80 EGP".
  final String acceptLabel;
}
