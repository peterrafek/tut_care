import 'payment_models.dart';

/// How the Payment screen is opened.
class PaymentArgs {
  const PaymentArgs({
    this.amount,
    this.afterFailure = false,
    this.cash = false,
  });

  /// What the trip costs, as the previous screen knows it. When null the
  /// amount comes from the payment service.
  final PaymentAmount? amount;

  /// True when a payment just failed ("Choose another method"): a red banner
  /// tops the screen and InstaPay is selected instead of the saved Visa.
  final bool afterFailure;

  /// True for "Pay in cash instead": Cash is selected.
  final bool cash;
}

/// What "All done" shows.
class PaymentDoneArgs {
  const PaymentDoneArgs({
    required this.amount,
    required this.methodLabel,
    required this.paidAt,
  });

  final PaymentAmount amount;

  /// How the client paid, as words: "Card ending 4421", "InstaPay".
  final String methodLabel;
  final DateTime paidAt;
}

/// What "Payment failed" shows, and how it was reached.
class PaymentFailedArgs {
  const PaymentFailedArgs({
    required this.amount,
    required this.methodLabel,
    this.fromPayment = false,
  });

  final PaymentAmount amount;

  /// How the client tried to pay, as words: "Card ending 4421", "InstaPay".
  final String methodLabel;

  /// True when the Payment screen is underneath. Its buttons then close this
  /// screen and tell Payment what to do; they don't open a second Payment.
  final bool fromPayment;
}

/// What Payment failed's buttons tell the Payment screen underneath.
enum PaymentFailedChoice { tryAgain, payCash, chooseAnother }
