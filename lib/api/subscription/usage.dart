import 'subscription_plan.dart';

/// Extra balance bought as top-ups: used only after the plan's own limit,
/// valid for three months.
class ExtraBalance {
  const ExtraBalance({
    this.images = 0,
    this.speechMinutes = 0,
    required this.validUntil,
  });

  final int images;
  final int speechMinutes;
  final DateTime validUntil;

  bool get isEmpty => images <= 0 && speechMinutes <= 0;
}

/// What the user has left, as the backend counts it (the app only displays
/// it; the backend enforces the limits).
class UsageSnapshot {
  const UsageSnapshot({
    required this.plan,
    required this.renewsOn,
    required this.imagesLeftToday,
    required this.imagesLeftMonth,
    required this.speechMinutesLeft,
    required this.voiceCommandsLeftToday,
    this.extra,
    this.trialEndsOn,
  });

  final PlanId plan;

  /// The next renewal (the backend's date).
  final DateTime renewsOn;
  final int imagesLeftToday;
  final int imagesLeftMonth;

  /// Null when the plan has no speech.
  final int? speechMinutesLeft;
  final int voiceCommandsLeftToday;
  final ExtraBalance? extra;

  /// Set while the free trial (a backend trial, not a Play offer) runs.
  final DateTime? trialEndsOn;
}

/// What a limit is about, for the "limit reached" notice.
enum LimitKind { imagesToday, imagesMonth, speechMonth, commandsToday }

/// Which limit the user hit and when it renews. The backend's "limit reached"
/// answer carries both (the API file has no such answer yet).
class LimitReached {
  const LimitReached({required this.kind, this.renewsOn});

  final LimitKind kind;

  /// For the monthly limits: the day the plan renews. Daily limits reset at
  /// 12:00 AM Cairo time, so they need no date.
  final DateTime? renewsOn;
}

/// Whole days left in a trial ending at [end]: at least one while it runs.
int trialDaysLeft(DateTime end, {DateTime? now}) {
  final hours = end.difference(now ?? DateTime.now()).inHours;
  return hours <= 24 ? 1 : (hours / 24).ceil();
}
