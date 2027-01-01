import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/trips/trip_ending_service.dart';
import 'end_trip_intent.dart';
import 'end_trip_state.dart';

/// State and actions of ending a trip: one request at a time, and the trip
/// stays active when it fails.
@injectable
class EndTripCubit extends Cubit<EndTripState> {
  EndTripCubit(this._service) : super(const EndTripState());

  final TripEndingService _service;

  Future<void> doIntent({required EndTripIntent intent}) async {
    switch (intent) {
      case ConfirmEndTripIntent():
        await _endTrip(intent.tripId);
    }
  }

  Future<void> _endTrip(String tripId) async {
    // A second tap while the request runs, or after the trip ended, does
    // nothing.
    if (state.phase == EndTripPhase.ending ||
        state.phase == EndTripPhase.ended) {
      return;
    }
    emit(const EndTripState(phase: EndTripPhase.ending));
    try {
      await _service.endTrip(tripId);
      if (!isClosed) emit(const EndTripState(phase: EndTripPhase.ended));
    } catch (_) {
      // Any failure leaves the trip active; "Try again" asks again.
      if (!isClosed) emit(const EndTripState(phase: EndTripPhase.failed));
    }
  }
}
