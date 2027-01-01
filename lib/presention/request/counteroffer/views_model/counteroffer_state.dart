import 'package:equatable/equatable.dart';

class CounterofferState extends Equatable {
  const CounterofferState({required this.price});

  /// The counteroffer being composed, in EGP.
  final int price;

  @override
  List<Object?> get props => [price];
}
