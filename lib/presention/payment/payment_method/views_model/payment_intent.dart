import '../../payment_data/payment_models.dart';
import 'payment_method.dart';

sealed class PaymentIntent {}

/// The screen opened. [amount] is what the previous screen passed on; when it
/// is null the trip fare comes from the payment service. [afterFailure] is
/// true when a payment just failed and the client chose another method, [cash]
/// when they chose cash instead.
class StartPaymentIntent extends PaymentIntent {
  StartPaymentIntent({
    this.amount,
    this.afterFailure = false,
    this.cash = false,
  });

  final PaymentAmount? amount;
  final bool afterFailure;
  final bool cash;
}

/// The client tapped a payment method row (InstaPay, Fawry, Cash; for Visa
/// see [SelectCardIntent]).
class SelectPaymentMethodIntent extends PaymentIntent {
  SelectPaymentMethodIntent({required this.method});

  final PaymentMethod method;
}

/// The client tapped a saved card's row.
class SelectCardIntent extends PaymentIntent {
  SelectCardIntent({required this.cardId});

  final String cardId;
}

/// The client tapped Pay (or Done after the Fawry code, or "I sent").
class PayIntent extends PaymentIntent {}

/// A card was added in "Add new Visa": only its last four digits arrive here.
class AddCardIntent extends PaymentIntent {
  AddCardIntent({required this.last4});

  final String last4;
}

/// The client confirmed removing a card.
class RemoveCardIntent extends PaymentIntent {
  RemoveCardIntent({required this.cardId});

  final String cardId;
}

/// Payment failed's "Choose another method": show the failure banner and move
/// off the card that failed, to InstaPay.
class PaymentFailedEntryIntent extends PaymentIntent {}

/// The screen acted on the last payment's outcome.
class OutcomeHandledIntent extends PaymentIntent {}
