import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import 'counteroffer_intent.dart';
import 'counteroffer_state.dart';

/// The price on C26 · Counteroffer sheet. Created by the sheet with the offer
/// it starts from, so it isn't registered in the service locator.
class CounterofferCubit extends Cubit<CounterofferState> {
  CounterofferCubit(int initialPrice)
      : super(CounterofferState(price: math.max(0, initialPrice)));

  void doIntent({required CounterofferIntent intent}) {
    switch (intent) {
      case IncreaseCounterofferIntent():
        emit(CounterofferState(price: state.price + 1));
      case DecreaseCounterofferIntent():
        emit(CounterofferState(price: math.max(0, state.price - 1)));
    }
  }
}
