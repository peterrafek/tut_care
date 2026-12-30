import '../../../api/subscription/usage.dart';

/// Which limit the user hit and when it renews. The backend's "limit reached"
/// answer carries both (the API file has no such answer yet).
class LimitReachedArgs {
  const LimitReachedArgs({required this.kind, this.renewsOn});

  final LimitKind kind;

  /// For the monthly limits: the day the plan renews. Daily limits reset at
  /// 12:00 AM Cairo time, so they need no date.
  final DateTime? renewsOn;
}
