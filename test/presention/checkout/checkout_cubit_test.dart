import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_args.dart';
import 'package:tut_care/presention/checkout/views_model/checkout_cubit.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

CheckoutCubit _cubit(
  PlanId plan,
  BillingPeriod period,
  int price, {
  DateTime? now,
}) =>
    CheckoutCubit(
      CheckoutArgs(plan: plan, period: period, priceEgp: price),
      now: () => now ?? DateTime(2026, 12, 30),
    );

void main() {
  group('CheckoutCubit', () {
    test('keeps the plan, the period and the price it was given', () {
      final cubit = _cubit(PlanId.pro, BillingPeriod.monthly, 399);
      expect(cubit.state.plan.id, PlanId.pro);
      expect(cubit.state.period, BillingPeriod.monthly);
      expect(cubit.state.priceEgp, 399);
      cubit.close();
    });

    test('shows the price it was handed, not the catalogue price', () {
      // In a release build the price is the store's.
      final cubit = _cubit(PlanId.plus, BillingPeriod.monthly, 250);
      expect(cubit.state.priceEgp, 250);
      cubit.close();
    });

    test('renewal is one period after now', () {
      final now = DateTime(2026, 12, 30);
      expect(
        _cubit(PlanId.basic, BillingPeriod.weekly, 29, now: now)
            .state
            .renewalDate,
        DateTime(2027, 1, 6),
      );
      expect(
        _cubit(PlanId.pro, BillingPeriod.monthly, 399, now: now)
            .state
            .renewalDate,
        DateTime(2027, 1, 30),
      );
      expect(
        _cubit(PlanId.pro, BillingPeriod.yearly, 3990, now: now)
            .state
            .renewalDate,
        DateTime(2027, 12, 30),
      );
    });
  });
}
