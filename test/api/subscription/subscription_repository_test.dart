import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';

import '../../helpers/fake_services.dart';

void main() {
  group('local catalogue (debug builds and tests)', () {
    final repository = SubscriptionRepository(
      FakeBillingService(),
      FakeSubscriptionBackend(),
      useLocal: true,
    );

    test('has the brief\'s prices', () {
      final c = repository.initial;
      int? price(PlanId id, BillingPeriod p) => c.plan(id).priceFor(p);
      expect(price(PlanId.free, BillingPeriod.monthly), 0);
      expect(price(PlanId.basic, BillingPeriod.weekly), 29);
      expect(price(PlanId.basic, BillingPeriod.monthly), 109);
      expect(price(PlanId.basic, BillingPeriod.yearly), 1090);
      expect(price(PlanId.plus, BillingPeriod.weekly), 55);
      expect(price(PlanId.plus, BillingPeriod.monthly), 229);
      expect(price(PlanId.plus, BillingPeriod.yearly), 2290);
      expect(price(PlanId.pro, BillingPeriod.weekly), isNull);
      expect(price(PlanId.pro, BillingPeriod.monthly), 399);
      expect(price(PlanId.pro, BillingPeriod.yearly), 3990);
    });

    test('yearly is the price of ten months', () {
      for (final id in [PlanId.basic, PlanId.plus, PlanId.pro]) {
        final plan = repository.initial.plan(id);
        expect(
          plan.priceFor(BillingPeriod.yearly),
          plan.priceFor(BillingPeriod.monthly)! * 10,
        );
      }
    });

    test('top-ups and the trial are the brief\'s', () {
      final c = repository.initial;
      expect(c.trialDays, 3);
      expect(
        {for (final p in c.topUps) p.id: (p.amount, p.priceEgp)},
        {
          'topup_images_50': (50, 35),
          'topup_images_100': (100, 65),
          'topup_speech_15': (15, 29),
          'topup_speech_45': (45, 79),
        },
      );
    });

    test('never asks the store', () async {
      final store = FakeBillingService();
      final repo = SubscriptionRepository(store, FakeSubscriptionBackend(),
          useLocal: true);
      final loaded = await repo.load();
      expect(store.priceCalls, 0);
      expect(loaded.pricesFromStore, isFalse);
    });
  });

  group('release builds', () {
    test('show no prices before the store answers', () {
      final repo = SubscriptionRepository(
          FakeBillingService(), FakeSubscriptionBackend(),
          useLocal: false);
      for (final id in [PlanId.basic, PlanId.plus, PlanId.pro]) {
        for (final period in BillingPeriod.values) {
          expect(repo.initial.plan(id).priceFor(period), isNull);
          expect(repo.initial.plan(id).isAvailable(period), isFalse);
        }
      }
      expect(repo.initial.plan(PlanId.free).isFree, isTrue);
    });

    test(
        'never use the brief\'s numbers: with no store products, nothing is '
        'for sale', () async {
      final repo = SubscriptionRepository(
          FakeBillingService(), FakeSubscriptionBackend(),
          useLocal: false);
      final loaded = await repo.load();
      expect(loaded.pricesFromStore, isTrue);
      for (final plan in loaded.plans.where((p) => !p.isFree)) {
        expect(plan.prices, isEmpty);
      }
      expect(loaded.topUps, isEmpty);
    });

    test('a store that is unavailable gives plans without prices', () async {
      final repo = SubscriptionRepository(
        FakeBillingService(unavailable: true),
        FakeSubscriptionBackend(),
        useLocal: false,
      );
      final loaded = await repo.load();
      expect(loaded.pricesFromStore, isFalse);
      expect(loaded.plan(PlanId.pro).prices, isEmpty);
    });
  });

  group('renewal date', () {
    test('a week is seven days, across a month end', () {
      expect(
        SubscriptionRepository.renewalDate(
          BillingPeriod.weekly,
          DateTime(2026, 12, 28),
        ),
        DateTime(2027, 1, 4),
      );
    });

    test('a month later keeps the day', () {
      expect(
        SubscriptionRepository.renewalDate(
          BillingPeriod.monthly,
          DateTime(2026, 12, 15),
        ),
        DateTime(2027, 1, 15),
      );
    });

    test('31 January + 1 month stops at the last day of February', () {
      expect(
        SubscriptionRepository.renewalDate(
          BillingPeriod.monthly,
          DateTime(2027, 1, 31),
        ),
        DateTime(2027, 2, 28),
      );
      expect(
        SubscriptionRepository.renewalDate(
          BillingPeriod.monthly,
          DateTime(2028, 1, 31),
        ),
        DateTime(2028, 2, 29),
      );
    });

    test('a year later, 29 February becomes 28 February', () {
      expect(
        SubscriptionRepository.renewalDate(
          BillingPeriod.yearly,
          DateTime(2028, 2, 29),
        ),
        DateTime(2029, 2, 28),
      );
    });
  });

  test('the current plan is Free until the backend says otherwise', () {
    expect(
      SubscriptionRepository(FakeBillingService(), FakeSubscriptionBackend(),
              useLocal: true)
          .currentPlan,
      PlanId.free,
    );
    // Silence "unused import" for the billing types in this file.
    expect(const BillingUnavailable('x').reason, 'x');
  });
}
