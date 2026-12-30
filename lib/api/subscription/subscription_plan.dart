import 'package:flutter/foundation.dart';

import '../../core/l10n/locale_keys.dart';

/// The plans, in the order the screen lists them.
enum PlanId { free, basic, plus, pro }

/// How a plan is billed. The screen's toggle picks one.
enum BillingPeriod { weekly, monthly, yearly }

/// One line of a plan card: a translation key, the numbers it shows and
/// whether the plan includes it (a line that isn't included gets an X, not a
/// check, and is read as not included).
@immutable
class PlanFeature {
  const PlanFeature(this.key, {this.numbers = const [], this.included = true});

  final String key;

  /// Numbers for the key's `{}` placeholders, in order. The screen writes
  /// them in the language's digits.
  final List<int> numbers;
  final bool included;

  @override
  bool operator ==(Object other) =>
      other is PlanFeature &&
      other.key == key &&
      listEquals(other.numbers, numbers) &&
      other.included == included;

  @override
  int get hashCode => Object.hash(key, Object.hashAll(numbers), included);

  @override
  String toString() => 'PlanFeature($key, $numbers, included: $included)';
}

/// One subscription plan: what it costs per billing period and its limits.
///
/// Prices are whole EGP. A plan with no price for a period (Pro has no
/// weekly option) isn't available on it. Free has no price: it is free
/// forever, on every period.
///
/// Nothing here is a widget or a string the user reads: names and lines are
/// translation keys, so the catalogue can come from the backend later and
/// only [SubscriptionCatalogue.plans] needs to change. Internal costs and
/// revenue are not part of it, and must never be.
@immutable
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.nameKey,
    required this.taglineKey,
    required this.prices,
    required this.imagesPerDay,
    required this.imagesPerMonth,
    required this.descriptionWords,
    required this.fullDescriptions,
    required this.voiceCommandsPerDay,
    required this.canTopUp,
    this.speechMinutes,
    this.walkingHours,
    this.includesTrialInfo = false,
    this.mostPopular = false,
  });

  final PlanId id;

  /// Translation keys of the plan's name ("Plus") and its tagline ("Regular
  /// daily use").
  final String nameKey;
  final String taglineKey;

  /// EGP per billing period. A missing period means "not available".
  final Map<BillingPeriod, int> prices;

  final int imagesPerDay;
  final int imagesPerMonth;

  /// Descriptions are up to this many words; [fullDescriptions] says whether
  /// they are "Full" or "Short".
  final int descriptionWords;
  final bool fullDescriptions;

  /// Minutes of speech in Live Camera & Screen Share a month, and about how
  /// many hours of walking that is. Null: the plan doesn't include it.
  final int? speechMinutes;
  final int? walkingHours;

  final int voiceCommandsPerDay;

  /// Whether the plan can be topped up when it runs out.
  final bool canTopUp;

  /// Lists the free trial (the first days with Basic limits) on its card.
  final bool includesTrialInfo;

  /// Gets the "Most popular" badge and the highlighted card.
  final bool mostPopular;

  bool get isFree => id == PlanId.free;

  /// The same plan with other prices (the store's, in a release build).
  SubscriptionPlan withPrices(Map<BillingPeriod, int> newPrices) =>
      SubscriptionPlan(
        id: id,
        nameKey: nameKey,
        taglineKey: taglineKey,
        prices: newPrices,
        imagesPerDay: imagesPerDay,
        imagesPerMonth: imagesPerMonth,
        descriptionWords: descriptionWords,
        fullDescriptions: fullDescriptions,
        voiceCommandsPerDay: voiceCommandsPerDay,
        canTopUp: canTopUp,
        speechMinutes: speechMinutes,
        walkingHours: walkingHours,
        includesTrialInfo: includesTrialInfo,
        mostPopular: mostPopular,
      );

  bool get includesSpeech => speechMinutes != null;

  /// Price in EGP for [period], or null when the plan isn't sold on it.
  int? priceFor(BillingPeriod period) => prices[period];

  /// Free is on every period; a paid plan only where it has a price.
  bool isAvailable(BillingPeriod period) =>
      isFree || prices.containsKey(period);

  /// Counts up to this many use the plural form in Arabic ("3 أوصاف"); more
  /// use the singular ("12 وصف").
  static const int pluralLimit = 10;

  static String _counted(int n, String few, String many) =>
      n <= pluralLimit ? few : many;

  /// The card's lines, in display order.
  List<PlanFeature> get features => [
        PlanFeature(
          _counted(
            imagesPerDay,
            LocaleKeys.subscriptionImagesPerDay,
            LocaleKeys.subscriptionImagesPerDayMany,
          ),
          numbers: [imagesPerDay, imagesPerMonth],
        ),
        PlanFeature(
          fullDescriptions
              ? LocaleKeys.subscriptionDescriptionFull
              : LocaleKeys.subscriptionDescriptionShort,
          numbers: [descriptionWords],
        ),
        if (includesSpeech)
          PlanFeature(
            _counted(
              walkingHours!,
              LocaleKeys.subscriptionSpeech,
              LocaleKeys.subscriptionSpeechMany,
            ),
            numbers: [speechMinutes!, walkingHours!],
          )
        else
          const PlanFeature(
            LocaleKeys.subscriptionSpeechNotIncluded,
            included: false,
          ),
        PlanFeature(
          _counted(
            voiceCommandsPerDay,
            LocaleKeys.subscriptionVoiceCommands,
            LocaleKeys.subscriptionVoiceCommandsMany,
          ),
          numbers: [voiceCommandsPerDay],
        ),
        const PlanFeature(LocaleKeys.subscriptionReadInFull),
        if (canTopUp) const PlanFeature(LocaleKeys.subscriptionTopUpFeature),
        if (includesTrialInfo)
          const PlanFeature(
            LocaleKeys.subscriptionTrial,
            numbers: [SubscriptionCatalogue.trialDays],
          ),
      ];
}

/// What a top-up pack adds.
enum TopUpKind { images, speech }

/// A pack bought when the plan runs out.
@immutable
class TopUpPack {
  const TopUpPack({
    required this.id,
    required this.kind,
    required this.amount,
    required this.priceEgp,
  });

  /// Stable id the backend knows the pack by.
  final String id;
  final TopUpKind kind;

  /// Images, or minutes of camera speech.
  final int amount;
  final int priceEgp;

  TopUpPack withPrice(int price) =>
      TopUpPack(id: id, kind: kind, amount: amount, priceEgp: price);
}

/// The plans, prices and top-ups of the content brief (S12 · Subscription).
///
/// DEBUG BUILDS AND TESTS ONLY. These numbers are the brief's, used while the
/// backend has no plans endpoint and the store products don't exist yet. A
/// release build never shows them as prices and never unlocks a plan from
/// them: `SubscriptionRepository` takes release prices from the store.
abstract final class SubscriptionCatalogue {
  static const BillingPeriod defaultPeriod = BillingPeriod.monthly;

  /// The free trial: the first days, with the Basic plan's limits.
  static const int trialDays = 3;
  static const PlanId trialPlan = PlanId.basic;

  static const List<SubscriptionPlan> plans = [
    SubscriptionPlan(
      id: PlanId.free,
      nameKey: LocaleKeys.subscriptionPlanFree,
      taglineKey: LocaleKeys.subscriptionTaglineFree,
      // Free forever: 0, and on every period (see isAvailable).
      prices: {BillingPeriod.monthly: 0},
      imagesPerDay: 3,
      imagesPerMonth: 30,
      descriptionWords: 20,
      fullDescriptions: false,
      voiceCommandsPerDay: 10,
      canTopUp: false,
      includesTrialInfo: true,
    ),
    SubscriptionPlan(
      id: PlanId.basic,
      nameKey: LocaleKeys.subscriptionPlanBasic,
      taglineKey: LocaleKeys.subscriptionTaglineBasic,
      prices: {
        BillingPeriod.weekly: 29,
        BillingPeriod.monthly: 109,
        BillingPeriod.yearly: 1090,
      },
      imagesPerDay: 4,
      imagesPerMonth: 120,
      descriptionWords: 40,
      fullDescriptions: true,
      speechMinutes: 15,
      walkingHours: 4,
      voiceCommandsPerDay: 20,
      canTopUp: true,
    ),
    SubscriptionPlan(
      id: PlanId.plus,
      nameKey: LocaleKeys.subscriptionPlanPlus,
      taglineKey: LocaleKeys.subscriptionTaglinePlus,
      mostPopular: true,
      prices: {
        BillingPeriod.weekly: 55,
        BillingPeriod.monthly: 229,
        BillingPeriod.yearly: 2290,
      },
      imagesPerDay: 8,
      imagesPerMonth: 240,
      descriptionWords: 40,
      fullDescriptions: true,
      speechMinutes: 40,
      walkingHours: 10,
      voiceCommandsPerDay: 30,
      canTopUp: true,
    ),
    SubscriptionPlan(
      id: PlanId.pro,
      nameKey: LocaleKeys.subscriptionPlanPro,
      taglineKey: LocaleKeys.subscriptionTaglinePro,
      // No weekly option.
      prices: {BillingPeriod.monthly: 399, BillingPeriod.yearly: 3990},
      imagesPerDay: 12,
      imagesPerMonth: 360,
      descriptionWords: 40,
      fullDescriptions: true,
      speechMinutes: 90,
      walkingHours: 22,
      voiceCommandsPerDay: 50,
      canTopUp: true,
    ),
  ];

  /// The packs under the plans, in display order.
  static const List<TopUpPack> topUps = [
    TopUpPack(
      id: 'topup_images_50',
      kind: TopUpKind.images,
      amount: 50,
      priceEgp: 35,
    ),
    TopUpPack(
      id: 'topup_images_100',
      kind: TopUpKind.images,
      amount: 100,
      priceEgp: 65,
    ),
    TopUpPack(
      id: 'topup_speech_15',
      kind: TopUpKind.speech,
      amount: 15,
      priceEgp: 29,
    ),
    TopUpPack(
      id: 'topup_speech_45',
      kind: TopUpKind.speech,
      amount: 45,
      priceEgp: 79,
    ),
  ];
}
