sealed class EndTripIntent {}

/// "End trip" on the first popup (and "Try again" after a failure): end the
/// trip [tripId] now.
class ConfirmEndTripIntent extends EndTripIntent {
  ConfirmEndTripIntent({required this.tripId});

  final String tripId;
}
