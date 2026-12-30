import 'checkout_state.dart';

sealed class CheckoutIntent {
  const CheckoutIntent();
}

final class SelectCheckoutMethodIntent extends CheckoutIntent {
  const SelectCheckoutMethodIntent({required this.method});

  final CheckoutMethod method;
}
