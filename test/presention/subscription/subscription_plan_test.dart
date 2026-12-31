import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/l10n/tc_digits.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_cubit.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_intent.dart';
import 'package:tut_care/presention/subscription/views_model/subscription_plan.dart';
import '../../helpers/fake_services.dart';

SubscriptionPlan _plan(PlanId id) =>
    SubscriptionCatalogue.plans.firstWhere((p) => p.id == id);

SubscriptionCubit _cubit() => SubscriptionCubit(
      SubscriptionRepository(FakeBillingService(), FakeSubscriptionBackend(),
          useLocal: true),
    );

void main() {
  group('Catalogue', () {
    test('lists Free, Basic, Plus, Pro in that order', () {
      expect(SubscriptionCatalogue.plans.map((p) => p.id), [
        PlanId.free,
        PlanId.basic,
        PlanId.plus,
        PlanId.pro,
      ]);
    });

    test('only Plus is the most popular', () {
      expect(
        SubscriptionCatalogue.plans
            .where((p) => p.mostPopular)
            .map((p) => p.id),
        [PlanId.plus],
      );
    });

    test('the trial is 3 days with Basic limits', () {
      expect(SubscriptionCatalogue.trialDays, 3);
      expect(SubscriptionCatalogue.trialPlan, PlanId.basic);
    });

    test('Monthly is the default period', () {
      expect(SubscriptionCatalogue.defaultPeriod, BillingPeriod.monthly);
    });

    test('each plan has a tagline and a name', () {
      expect(SubscriptionCatalogue.plans.map((p) => p.taglineKey), [
        'subscription.taglineFree',
        'subscription.taglineBasic',
        'subscription.taglinePlus',
        'subscription.taglinePro',
      ]);
    });

    test('has 6 lines on Free and 5 on the paid cards', () {
      expect(SubscriptionCatalogue.plans.map((p) => p.features.length), [
        6,
        5,
        5,
        5,
      ]);
    });
  });

  group('Limits', () {
    // images/day, images/month, words, full?, speech min, walking h, voice/day,
    // top up.
    const expected = {
      PlanId.free: [3, 30, 20, false, null, null, 10, false],
      PlanId.basic: [4, 120, 40, true, 15, 4, 20, true],
      PlanId.plus: [8, 240, 40, true, 40, 10, 30, true],
      PlanId.pro: [12, 360, 40, true, 90, 22, 50, true],
    };
    for (final MapEntry(key: id, value: v) in expected.entries) {
      test(id.name, () {
        final plan = _plan(id);
        expect(plan.imagesPerDay, v[0]);
        expect(plan.imagesPerMonth, v[1]);
        expect(plan.descriptionWords, v[2]);
        expect(plan.fullDescriptions, v[3]);
        expect(plan.speechMinutes, v[4]);
        expect(plan.walkingHours, v[5]);
        expect(plan.voiceCommandsPerDay, v[6]);
        expect(plan.canTopUp, v[7]);
        expect(plan.includesSpeech, v[4] != null);
      });
    }

    test('only Free lists the trial', () {
      expect(
        SubscriptionCatalogue.plans
            .where((p) => p.includesTrialInfo)
            .map((p) => p.id),
        [PlanId.free],
      );
    });
  });

  group('Card lines', () {
    List<String> keys(PlanId id) =>
        _plan(id).features.map((f) => f.key).toList();

    test('Free: speech is not included, shows the trial', () {
      final lines = _plan(PlanId.free).features;
      expect(keys(PlanId.free), [
        'subscription.imagesPerDay',
        'subscription.descriptionShort',
        'subscription.speechNotIncluded',
        'subscription.voiceCommands',
        'subscription.readInFull',
        'subscription.trial',
      ]);
      expect(lines.where((f) => !f.included).map((f) => f.key), [
        'subscription.speechNotIncluded',
      ]);
      expect(lines.last.numbers, [3]);
    });

    test('paid plans: speech minutes, no top-up line, no trial', () {
      for (final id in [PlanId.basic, PlanId.plus, PlanId.pro]) {
        expect(
          keys(id),
          isNot(contains('subscription.topUpFeature')),
          reason: id.name,
        );
        expect(keys(id), isNot(contains('subscription.trial')));
        expect(
          _plan(id).features.every((f) => f.included),
          isTrue,
          reason: id.name,
        );
      }
      expect(
        _plan(PlanId.plus).features[2],
        const PlanFeature('subscription.speech', numbers: [40, 10]),
      );
    });

    test('every plan reads money, medicine and warnings in full', () {
      for (final plan in SubscriptionCatalogue.plans) {
        expect(
          plan.features.map((f) => f.key),
          contains('subscription.readInFull'),
        );
      }
    });

    test('the numbers are the limits', () {
      expect(_plan(PlanId.basic).features[0].numbers, [4, 120]);
      expect(_plan(PlanId.pro).features[0].numbers, [12, 360]);
      expect(_plan(PlanId.free).features[1].numbers, [20]);
      expect(_plan(PlanId.pro).features[3].numbers, [50]);
    });

    test('Arabic plural form: up to 10 is plural, above is singular', () {
      expect(keys(PlanId.free)[0], 'subscription.imagesPerDay'); // 3
      expect(keys(PlanId.plus)[0], 'subscription.imagesPerDay'); // 8
      expect(keys(PlanId.pro)[0], 'subscription.imagesPerDayMany'); // 12
      expect(keys(PlanId.plus)[2], 'subscription.speech'); // 10 hours
      expect(keys(PlanId.pro)[2], 'subscription.speechMany'); // 22 hours
      expect(keys(PlanId.free)[3], 'subscription.voiceCommands'); // 10
      expect(keys(PlanId.basic)[3], 'subscription.voiceCommandsMany'); // 20
    });
  });

  group('Top-ups', () {
    test('the four packs, in order, with their ids, sizes and prices', () {
      expect(
        SubscriptionCatalogue.topUps.map(
          (p) => [p.id, p.kind, p.amount, p.priceEgp],
        ),
        [
          ['topup_images_50', TopUpKind.images, 50, 35],
          ['topup_images_100', TopUpKind.images, 100, 65],
          ['topup_speech_15', TopUpKind.speech, 15, 29],
          ['topup_speech_45', TopUpKind.speech, 45, 79],
        ],
      );
    });

    test('the old live-camera ids are gone', () {
      expect(
        SubscriptionCatalogue.topUps.where(
          (p) => p.id.startsWith('topup_live'),
        ),
        isEmpty,
      );
    });
  });

  group('Prices (EGP)', () {
    // plan: weekly / monthly / yearly. null = not sold on that period.
    const expected = {
      PlanId.free: [null, 0, null],
      PlanId.basic: [29, 109, 1090],
      PlanId.plus: [55, 229, 2290],
      PlanId.pro: [null, 399, 3990],
    };

    for (final MapEntry(key: id, value: prices) in expected.entries) {
      for (final period in BillingPeriod.values) {
        test('${id.name} ${period.name}', () {
          expect(_plan(id).priceFor(period), prices[period.index]);
        });
      }
    }

    test('Free costs 0 and is available on every period', () {
      expect(_plan(PlanId.free).priceFor(BillingPeriod.monthly), 0);
      for (final period in BillingPeriod.values) {
        expect(_plan(PlanId.free).isAvailable(period), isTrue);
      }
    });

    test('a longer period costs more than a shorter one', () {
      for (final plan in SubscriptionCatalogue.plans.where((p) => !p.isFree)) {
        final monthly = plan.priceFor(BillingPeriod.monthly)!;
        final yearly = plan.priceFor(BillingPeriod.yearly)!;
        expect(yearly, greaterThan(monthly), reason: plan.id.name);
        final weekly = plan.priceFor(BillingPeriod.weekly);
        if (weekly != null) expect(monthly, greaterThan(weekly));
      }
    });
  });

  group('Availability', () {
    test('Pro is unavailable on Weekly', () {
      expect(_plan(PlanId.pro).isAvailable(BillingPeriod.weekly), isFalse);
      expect(_plan(PlanId.pro).priceFor(BillingPeriod.weekly), isNull);
    });

    test('Pro is available on Monthly and Yearly', () {
      expect(_plan(PlanId.pro).isAvailable(BillingPeriod.monthly), isTrue);
      expect(_plan(PlanId.pro).isAvailable(BillingPeriod.yearly), isTrue);
    });

    test('every other plan is available on every period', () {
      for (final plan in SubscriptionCatalogue.plans.where(
        (p) => p.id != PlanId.pro,
      )) {
        for (final period in BillingPeriod.values) {
          expect(plan.isAvailable(period), isTrue, reason: plan.id.name);
        }
      }
    });
  });

  group('Arabic-Indic digits', () {
    test('every price is written with Arabic-Indic digits', () {
      const arabic = {
        0: '٠',
        29: '٢٩',
        55: '٥٥',
        109: '١٠٩',
        229: '٢٢٩',
        399: '٣٩٩',
        1090: '١٠٩٠',
        2290: '٢٢٩٠',
        3990: '٣٩٩٠',
      };
      for (final MapEntry(key: price, value: text) in arabic.entries) {
        expect(TcDigits.localize('$price', isArabic: true), text);
      }
    });

    test('every catalogue price is covered', () {
      final prices = {
        for (final plan in SubscriptionCatalogue.plans) ...plan.prices.values,
      };
      expect(prices, {0, 29, 55, 109, 229, 399, 1090, 2290, 3990});
      // And the top-up prices.
      expect(SubscriptionCatalogue.topUps.map((p) => p.priceEgp), [
        35,
        65,
        29,
        79,
      ]);
    });

    test('English keeps Western digits', () {
      expect(TcDigits.localize('3990', isArabic: false), '3990');
    });

    test('a number inside text is converted, the words are kept', () {
      expect(TcDigits.localize('80 EGP', isArabic: true), '٨٠ EGP');
    });
  });

  group('SubscriptionCubit', () {
    test('starts on Monthly', () {
      expect(_cubit().state.period, BillingPeriod.monthly);
    });

    test('SelectBillingPeriodIntent changes the period', () {
      final cubit = _cubit();
      for (final period in BillingPeriod.values) {
        cubit.doIntent(intent: SelectBillingPeriodIntent(period: period));
        expect(cubit.state.period, period);
      }
      cubit.close();
    });
  });
}
