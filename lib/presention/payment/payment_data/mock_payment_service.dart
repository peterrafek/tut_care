import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/availability/bookings_feature.dart';
import '../../../core/cache/local_user_data.dart';
import 'payment_models.dart';
import 'payment_service.dart';

/// MOCK. Stands in for the payment API until it exists.
///
/// Holds the design's sample data (80 EGP, a Visa ending 4421) in memory. A
/// payment succeeds after a short wait, unless [failNext] was switched on
/// (debug builds only show that switch), in which case the next payment fails
/// once. In a release build no payment ever succeeds. Replace this class, and its registration in `di.config.dart`, with
/// the real service.
@LazySingleton(as: PaymentService)
class MockPaymentService implements PaymentService {
  MockPaymentService({
    LocalUserData? userData,
    this.latency = const Duration(milliseconds: 900),
  }) {
    userData?.onClear(() => _cards = [_sampleCard]);
  }

  /// How long a payment takes. Tests pass [Duration.zero].
  final Duration latency;

  /// Debug only: make the next payment fail. Switched off again after use.
  final ValueNotifier<bool> failNext = ValueNotifier(false);

  static const _sampleCard = SavedCard(id: 'card-4421', last4: '4421');

  List<SavedCard> _cards = [_sampleCard];
  var _nextCardNumber = 1;

  @override
  PaymentAmount get tripFare => const PaymentAmount(80);

  @override
  List<SavedCard> get savedCards => List.unmodifiable(_cards);

  @override
  Future<SavedCard> addCard({required String last4}) async {
    final card = SavedCard(id: 'card-new-${_nextCardNumber++}', last4: last4);
    _cards.add(card);
    return card;
  }

  @override
  Future<void> removeCard(String id) async {
    _cards.removeWhere((card) => card.id == id);
  }

  @override
  Future<PaymentResult> pay(PaymentRequest request) async {
    await Future<void>.delayed(latency);
    if (!BookingsFeature.isEnabled) return PaymentResult.failure;
    if (failNext.value) {
      failNext.value = false;
      return PaymentResult.failure;
    }
    return PaymentResult.success;
  }
}
