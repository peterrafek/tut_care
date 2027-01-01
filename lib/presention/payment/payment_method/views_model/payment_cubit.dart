import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../payment_data/payment_models.dart';
import '../../payment_data/payment_service.dart';
import 'payment_intent.dart';
import 'payment_method.dart';
import 'payment_state.dart';

/// State of the Payment screen: the fare, the saved cards, which method is
/// selected, and a payment in progress.
@injectable
class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit(this._service) : super(_initial(_service, _service.tripFare));

  final PaymentService _service;

  /// A card is selected when there is one, as in the design; otherwise the
  /// first method after the cards.
  static PaymentState _initial(PaymentService service, PaymentAmount amount) {
    final cards = service.savedCards;
    return PaymentState(
      amount: amount,
      cards: cards,
      selected: cards.isEmpty ? PaymentMethod.instaPay : PaymentMethod.visa,
      selectedCardId: cards.isEmpty ? null : cards.first.id,
    );
  }

  Future<void> doIntent({required PaymentIntent intent}) async {
    switch (intent) {
      case StartPaymentIntent():
        emit(_initial(_service, intent.amount ?? _service.tripFare));
        if (intent.afterFailure) {
          await doIntent(intent: PaymentFailedEntryIntent());
        } else if (intent.cash) {
          await doIntent(
            intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
          );
        }
      case SelectPaymentMethodIntent():
        if (intent.method == PaymentMethod.visa) {
          if (state.cards.isNotEmpty) {
            await doIntent(
              intent: SelectCardIntent(cardId: state.cards.first.id),
            );
          }
        } else if (state.selected != intent.method) {
          // Moving off Fawry closes its code panel.
          emit(
            state.copyWith(
              selected: intent.method,
              clearSelectedCard: true,
              fawryCodeShown: false,
            ),
          );
        }
      case SelectCardIntent():
        if (state.selected != PaymentMethod.visa ||
            state.selectedCardId != intent.cardId) {
          emit(
            state.copyWith(
              selected: PaymentMethod.visa,
              selectedCardId: intent.cardId,
              fawryCodeShown: false,
            ),
          );
        }
      case PayIntent():
        await _pay();
      case AddCardIntent():
        final card = await _service.addCard(last4: intent.last4);
        if (isClosed) return;
        emit(
          state.copyWith(
            cards: _service.savedCards,
            selected: PaymentMethod.visa,
            selectedCardId: card.id,
            fawryCodeShown: false,
          ),
        );
      case RemoveCardIntent():
        await _service.removeCard(intent.cardId);
        if (isClosed) return;
        _afterRemoving(intent.cardId);
      case PaymentFailedEntryIntent():
        emit(
          state.copyWith(
            selected: PaymentMethod.instaPay,
            clearSelectedCard: true,
            fawryCodeShown: false,
            failureShown: true,
          ),
        );
      case OutcomeHandledIntent():
        emit(state.copyWith(clearOutcome: true));
    }
  }

  Future<void> _pay() async {
    // A second tap while a payment is going does nothing.
    if (state.processing) return;
    // Pay with Fawry first shows the code to give at a store.
    if (state.selected == PaymentMethod.fawry && !state.fawryCodeShown) {
      emit(state.copyWith(fawryCodeShown: true));
      return;
    }
    emit(state.copyWith(processing: true, clearOutcome: true));
    final result = await _service.pay(
      PaymentRequest(
        amount: state.amount,
        method: state.selected,
        card: state.selectedCard,
      ),
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        processing: false,
        outcome: result == PaymentResult.success
            ? PaymentOutcome.success
            : PaymentOutcome.failure,
      ),
    );
  }

  /// Removes the row; if it was the selected one, the first method that is
  /// left is selected.
  void _afterRemoving(String cardId) {
    final cards = _service.savedCards;
    final removedSelected =
        state.selected == PaymentMethod.visa && state.selectedCardId == cardId;
    if (!removedSelected) {
      emit(state.copyWith(cards: cards));
      return;
    }
    emit(
      state.copyWith(
        cards: cards,
        selected: cards.isEmpty ? PaymentMethod.instaPay : PaymentMethod.visa,
        selectedCardId: cards.isEmpty ? null : cards.first.id,
        clearSelectedCard: cards.isEmpty,
        fawryCodeShown: false,
      ),
    );
  }
}
