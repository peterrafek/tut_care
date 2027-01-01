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
