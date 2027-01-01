import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../availability/bookings_feature.dart';

/// Ends a trip on the server.
///
/// Behind an interface so the real API can replace [FakeTripEndingService]
/// without any change to the screens or the cubit.
abstract interface class TripEndingService {
  /// Ends the trip [tripId]. Completes when the server has confirmed it, and
  /// throws a [TripEndException] when the trip could not be ended (it is then
  /// still active).
  Future<void> endTrip(String tripId);
}

/// The trip could not be ended; it is still active.
class TripEndException implements Exception {
  const TripEndException([this.cause]);

  /// What went wrong, for logs only. Never shown to the user.
  final Object? cause;

  @override
  String toString() => 'TripEndException($cause)';
}

// ─────────────────────────────────────────────────────────────────────────
// FAKE: there is no trip API yet. Replace this class (and its entry in
// di.config.dart) with an implementation that calls the backend.
// ─────────────────────────────────────────────────────────────────────────

/// FAKE [TripEndingService]: waits a moment and succeeds, or fails when the
/// debug switch is on. It talks to no server and keeps nothing.
///
/// Release builds always fail, because nothing was ended. Debug builds fail
/// when asked to:
///  * start the app with `--dart-define=FAKE_TRIP_END_FAILS=true`, or
///  * long-press the time on the in-trip screen to switch it on and off
///    while the app runs (see `InTripView`).
@LazySingleton(as: TripEndingService)
class FakeTripEndingService implements TripEndingService {
  FakeTripEndingService() : this.withLatency(const Duration(milliseconds: 900));

  FakeTripEndingService.withLatency(this.latency);

  /// How long the fake "request" takes, so the loading state can be seen.
  final Duration latency;

  /// Debug only: while true, [endTrip] fails.
  static bool failing = const bool.fromEnvironment('FAKE_TRIP_END_FAILS');

  /// Debug only: flips [failing] and returns the new value. Does nothing (and
  /// returns false) in release builds.
  static bool toggleFailing() {
    if (!kDebugMode) return false;
    return failing = !failing;
  }

  /// The trips this fake has "ended", oldest first (for tests).
  final List<String> endedTripIds = [];

  /// How many times [endTrip] was called, failed calls included.
  int calls = 0;

  @override
  Future<void> endTrip(String tripId) async {
    calls++;
    await Future<void>.delayed(latency);
    if (!BookingsFeature.isEnabled) {
      throw const TripEndException('FAKE: there is no trip API yet');
    }
    if (kDebugMode && failing) {
      throw const TripEndException('FAKE: failure switched on for debugging');
    }
    endedTripIds.add(tripId);
  }
}
