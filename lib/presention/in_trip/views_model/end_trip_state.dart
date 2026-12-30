import 'package:equatable/equatable.dart';

/// Where ending the trip is: nothing asked yet, the request is running, it
/// failed (the trip is still active), or the trip has ended.
enum EndTripPhase { idle, ending, failed, ended }

class EndTripState extends Equatable {
  const EndTripState({this.phase = EndTripPhase.idle});

  final EndTripPhase phase;

  /// A request is running: the buttons ignore taps.
  bool get isEnding => phase == EndTripPhase.ending;

  @override
  List<Object?> get props => [phase];
}
