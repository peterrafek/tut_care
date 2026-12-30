import 'package:equatable/equatable.dart';

import '../../payment_data/payment_models.dart';
import 'payment_method.dart';

/// What the Payment screen asks its screen to do once, then forgets.
enum PaymentOutcome { success, failure }

class PaymentState extends Equatable {
  const PaymentState({
    required this.amount,
    required this.cards,
    required this.selected,
    this.selectedCardId,
    this.fawryCodeShown = false,
    this.failureShown = false,
    this.processing = false,
    this.outcome,
  });

  /// What the trip costs.
  final PaymentAmount amount;

  /// The saved cards, in the order they are shown.
  final List<SavedCard> cards;

  /// The method the client picked. Exactly one is selected at a time.
  final PaymentMethod selected;

  /// Which card, when [selected] is [PaymentMethod.visa].
  final String? selectedCardId;

  /// True after Pay with Fawry selected: the code panel is open under the
  /// Fawry row and the main button reads Done.
  final bool fawryCodeShown;

  /// True when the screen was opened after a payment failed: a red banner
  /// sits on top.
  final bool failureShown;

  /// A payment is being made: the main button is off, so it can't be tapped
  /// twice.
  final bool processing;

  /// The result of the last payment, until the screen has acted on it.
  final PaymentOutcome? outcome;

  SavedCard? get selectedCard {
    for (final card in cards) {
      if (card.id == selectedCardId) return card;
    }
    return null;
  }

  PaymentState copyWith({
    PaymentAmount? amount,
    List<SavedCard>? cards,
    PaymentMethod? selected,
    String? selectedCardId,
    bool clearSelectedCard = false,
    bool? fawryCodeShown,
    bool? failureShown,
    bool? processing,
    PaymentOutcome? outcome,
    bool clearOutcome = false,
  }) =>
      PaymentState(
        amount: amount ?? this.amount,
        cards: cards ?? this.cards,
        selected: selected ?? this.selected,
        selectedCardId:
            clearSelectedCard ? null : selectedCardId ?? this.selectedCardId,
        fawryCodeShown: fawryCodeShown ?? this.fawryCodeShown,
        failureShown: failureShown ?? this.failureShown,
        processing: processing ?? this.processing,
        outcome: clearOutcome ? null : outcome ?? this.outcome,
      );

  @override
  List<Object?> get props => [
        amount,
        cards,
        selected,
        selectedCardId,
        fawryCodeShown,
        failureShown,
        processing,
        outcome,
      ];
}
