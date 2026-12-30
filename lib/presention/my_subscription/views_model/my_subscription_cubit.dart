import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import 'my_subscription_intent.dart';
import 'my_subscription_state.dart';

class MySubscriptionCubit extends Cubit<MySubscriptionState> {
  MySubscriptionCubit(this._repository) : super(const MySubscriptionState());

  final SubscriptionRepository _repository;

  void doIntent({required MySubscriptionIntent intent}) {
    switch (intent) {
      case LoadUsageIntent():
        _load();
    }
  }

  Future<void> _load() async {
    final usage = await _repository.loadUsage();
    if (isClosed) return;
    emit(MySubscriptionState(loading: false, usage: usage));
  }
}
