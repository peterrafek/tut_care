import 'payment_models.dart';

/// Everything the payment screens need from the outside world: the fare, the
/// saved cards and making a payment.
///
/// There is no payment API yet, so the only implementation is
/// `MockPaymentService`. Replace it with a real one that implements this
/// interface and register that instead; no screen changes.
abstract interface class PaymentService {
  /// What the trip costs.
  PaymentAmount get tripFare;

  /// The client's saved cards, in the order they are shown.
  List<SavedCard> get savedCards;

  /// Saves a card. Only [last4] is passed on: the full number, the expiry and
  /// the CVV never leave the "Add new Visa" sheet.
  Future<SavedCard> addCard({required String last4});

  Future<void> removeCard(String id);

  /// Makes the payment.
  Future<PaymentResult> pay(PaymentRequest request);
}
