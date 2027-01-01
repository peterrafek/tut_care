import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

class ServicesCardState extends Equatable {
  const ServicesCardState({
    this.card,
    this.picking = false,
    this.cameraDenials = 0,
  });

  /// The last photo of the card the person chose or took; null until then.
  /// The design doesn't show it yet; it is kept for the next step.
  final Uint8List? card;

  /// A picker is open; a second tap doesn't open another.
  final bool picking;

  /// How often scanning failed because the camera isn't allowed: each time
  /// says so.
  final int cameraDenials;

  bool get hasCard => card != null;

  ServicesCardState copyWith({
    Uint8List? card,
    bool? picking,
    int? cameraDenials,
  }) =>
      ServicesCardState(
        card: card ?? this.card,
        picking: picking ?? this.picking,
        cameraDenials: cameraDenials ?? this.cameraDenials,
      );

  @override
  List<Object?> get props => [card, picking, cameraDenials];
}
