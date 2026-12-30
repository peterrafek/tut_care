import 'package:equatable/equatable.dart';

import '../payment_method/views_model/payment_method.dart';

/// What the trip costs, in EGP.
class PaymentAmount extends Equatable {
  const PaymentAmount(this.amount);

  final int amount;

  @override
  List<Object?> get props => [amount];
}

/// A saved Visa. Only the last four digits are kept: never the full number,
/// the expiry or the CVV.
class SavedCard extends Equatable {
  const SavedCard({required this.id, required this.last4});

  final String id;
  final String last4;

  @override
  List<Object?> get props => [id, last4];
}

/// One payment to make.
class PaymentRequest {
  const PaymentRequest({
    required this.amount,
    required this.method,
    this.card,
  });

  final PaymentAmount amount;
  final PaymentMethod method;

  /// The card to charge when [method] is [PaymentMethod.visa].
  final SavedCard? card;
}

/// How a payment ended.
enum PaymentResult { success, failure }
