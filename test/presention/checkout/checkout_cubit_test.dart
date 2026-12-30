import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_cubit.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_intent.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_state.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

CheckoutCubit _cubit(PlanId plan, BillingPeriod period) =>
    CheckoutCubit(CheckoutArgs(plan: plan, period: period));

void main() {
  group('CheckoutCubit', () {
    test('starts on Visa with the plan and period it was given', () {
      final cubit = _cubit(PlanId.pro, BillingPeriod.monthly);
      expect(cubit.state.plan.id, PlanId.pro);
      expect(cubit.state.period, BillingPeriod.monthly);
      expect(cubit.state.method, CheckoutMethod.visa);
      expect(cubit.state.autoRenews, isTrue);
      cubit.close();
    });

    test('the price is the catalogue price of the plan on that period', () {
      expect(_cubit(PlanId.pro, BillingPeriod.monthly).state.price, 349);
      expect(_cubit(PlanId.pro, BillingPeriod.yearly).state.price, 3490);
      expect(_cubit(PlanId.basic, BillingPeriod.weekly).state.price, 29);
      expect(_cubit(PlanId.plus, BillingPeriod.monthly).state.price, 199);
    });

    test('a plan not sold on the period has no price', () {
      expect(_cubit(PlanId.pro, BillingPeriod.weekly).state.price, isNull);
    });

    test('selecting Fawry switches the method and stops auto-renewal',
        () async {
      final cubit = _cubit(PlanId.pro, BillingPeriod.monthly);
      cubit.doIntent(
        intent: const SelectCheckoutMethodIntent(method: CheckoutMethod.fawry),
      );
      expect(cubit.state.method, CheckoutMethod.fawry);
      expect(cubit.state.autoRenews, isFalse);
      cubit.doIntent(
        intent: const SelectCheckoutMethodIntent(method: CheckoutMethod.visa),
      );
      expect(cubit.state.method, CheckoutMethod.visa);
      expect(cubit.state.autoRenews, isTrue);
      await cubit.close();
    });

    test('selecting the same method again emits nothing', () async {
      final cubit = _cubit(PlanId.pro, BillingPeriod.monthly);
      final states = <CheckoutState>[];
      final sub = cubit.stream.listen(states.add);
      cubit.doIntent(
        intent: const SelectCheckoutMethodIntent(method: CheckoutMethod.visa),
      );
      await Future<void>.delayed(Duration.zero);
      expect(states, isEmpty);
      await sub.cancel();
      await cubit.close();
    });

    test('changing the method keeps the plan and period', () {
      final cubit = _cubit(PlanId.basic, BillingPeriod.yearly);
      cubit.doIntent(
        intent: const SelectCheckoutMethodIntent(method: CheckoutMethod.fawry),
      );
      expect(cubit.state.plan.id, PlanId.basic);
      expect(cubit.state.period, BillingPeriod.yearly);
      cubit.close();
    });
  });
}
