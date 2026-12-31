import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:tut_care/api/subscription/local_subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_backend.dart';
import 'package:tut_care/api/subscription/subscription_change.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/billing/play_billing_service.dart';

import '../../helpers/fake_services.dart';

const _weekly = BillingPeriod.weekly;
const _monthly = BillingPeriod.monthly;
const _yearly = BillingPeriod.yearly;

PurchaseReceipt _receipt(PlanId plan, BillingPeriod period) => PurchaseReceipt(
      productId: LocalSubscriptionBackend.productId(plan, period),
      token: 't',
    );

void main() {
  group('changeBetween', () {
    for (final (from, to, change) in [
      (
        (PlanId.basic, _monthly),
        (PlanId.pro, _monthly),
        SubscriptionChange.upgrade,
      ),
      // The plan decides, whatever the period.
      (
        (PlanId.basic, _yearly),
        (PlanId.plus, _weekly),
        SubscriptionChange.upgrade,
      ),
      (
        (PlanId.pro, _monthly),
        (PlanId.plus, _yearly),
        SubscriptionChange.downgrade,
      ),
      (
        (PlanId.plus, _monthly),
        (PlanId.plus, _yearly),
        SubscriptionChange.longerPeriod,
      ),
      (
        (PlanId.plus, _yearly),
        (PlanId.plus, _monthly),
        SubscriptionChange.downgrade,
      ),
      ((PlanId.plus, _monthly), (PlanId.plus, _monthly), null),
    ]) {
      test('$from to $to', () => expect(changeBetween(from, to), change));
    }
  });

  group('SubscriptionRepository', () {
    late FakeBillingService billing;
    late SubscriptionRepository repo;

    setUp(() {
      billing = FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
        ],
      );
      repo = SubscriptionRepository(
        billing,
        FakeSubscriptionBackend(),
        useLocal: true,
      );
    });

    test('a first purchase replaces nothing; any other one replaces', () async {
      await repo.subscribe(PlanId.plus, _monthly).drain<void>();
      await repo.subscribe(PlanId.plus, _yearly).drain<void>();
      await repo.subscribe(PlanId.pro, _yearly).drain<void>();
      await repo.subscribe(PlanId.basic, _weekly).drain<void>();
      expect(billing.changes, [
        null,
        SubscriptionChange.longerPeriod,
        SubscriptionChange.upgrade,
        SubscriptionChange.downgrade,
      ]);
    });

    test(
      'alreadyHas: the same plan and period only, until it is cancelled',
      () async {
        expect(repo.alreadyHas(PlanId.plus, _monthly), isFalse);
        await repo.subscribe(PlanId.plus, _monthly).drain<void>();
        expect(repo.alreadyHas(PlanId.plus, _monthly), isTrue);
        expect(repo.alreadyHas(PlanId.plus, _yearly), isFalse);
        expect(repo.alreadyHas(PlanId.pro, _monthly), isFalse);
        billing.renews = false;
        await repo.refresh();
        expect(repo.alreadyHas(PlanId.plus, _monthly), isFalse);
      },
    );

    test(
      'cancelled: still active until its date, but it does not renew',
      () async {
        await repo.subscribe(PlanId.pro, _monthly).drain<void>();
        expect(repo.activeSubscription!.willRenew, isTrue);
        await repo.openSubscriptionPage();
        expect(billing.pagesOpened, ['local.pro.monthly']);
        billing.renews = false;
        final after = await repo.refresh();
        expect(after!.willRenew, isFalse);
        expect(after.renewsOn, DateTime(2027, 3, 14));
        expect(repo.currentPlan, PlanId.pro);
      },
    );

    test('a store that can not say changes nothing', () async {
      await repo.subscribe(PlanId.pro, _monthly).drain<void>();
      billing.renews = null;
      expect((await repo.refresh())!.willRenew, isTrue);
    });

    test('refreshing never makes a plan active', () async {
      billing.renews = true;
      expect(await repo.refresh(), isNull);
      expect(repo.currentPlan, PlanId.free);
    });

    test('a top-up is credited after the backend verified it', () async {
      final steps =
          await repo.topUp(SubscriptionCatalogue.topUps.first).toList();
      expect(steps.first, isA<PurchaseConfirming>());
      expect((steps.last as PurchaseToppedUp).balance.images, 50);
      expect(billing.completed, hasLength(1));
    });
  });

  group('LocalSubscriptionBackend', () {
    final now = DateTime(2027, 1, 10);

    test(
      'a lower plan waits for the renewal, a higher one starts now',
      () async {
        final backend = LocalSubscriptionBackend(now: () => now);
        await backend.verifyPurchase(_receipt(PlanId.plus, _monthly));
        final later = await backend.verifyPurchase(
          _receipt(PlanId.basic, _monthly),
        );
        expect(later.plan, PlanId.plus);
        expect(later.next, (PlanId.basic, _monthly));
        expect(later.renewsOn, DateTime(2027, 2, 10));
        final higher = await backend.verifyPurchase(
          _receipt(PlanId.pro, _monthly),
        );
        expect(higher.plan, PlanId.pro);
        expect(higher.next, isNull);
      },
    );

    test('buying the same one again keeps the renewal date', () async {
      var today = now;
      final backend = LocalSubscriptionBackend(now: () => today);
      await backend.verifyPurchase(_receipt(PlanId.plus, _monthly));
      today = DateTime(2027, 1, 20);
      final again = await backend.verifyPurchase(
        _receipt(PlanId.plus, _monthly),
      );
      expect(again.renewsOn, DateTime(2027, 2, 10));
      expect(again.willRenew, isTrue);
    });
  });

  group('PlayBillingService', () {
    test('uses the replacement mode Google recommends', () {
      expect(
        {
          for (final c in SubscriptionChange.values)
            c: PlayBillingService.replacementModeFor(c),
        },
        {
          SubscriptionChange.upgrade: ReplacementMode.chargeProratedPrice,
          SubscriptionChange.downgrade: ReplacementMode.deferred,
          SubscriptionChange.longerPeriod: ReplacementMode.chargeFullPrice,
        },
      );
    });

    test('a first subscription is a plain purchase', () async {
      final store = _FakeStore();
      await PlayBillingService(store).buySubscription('new');
      expect(store.bought.single, isNot(isA<GooglePlayPurchaseParam>()));
    });

    test('a change replaces the subscription Google Play has', () async {
      final store = _FakeStore(owned: _owned('old'));
      await PlayBillingService(
        store,
      ).buySubscription('new', change: SubscriptionChange.upgrade);
      final param = store.bought.single as GooglePlayPurchaseParam;
      expect(
        param.changeSubscriptionParam!.oldPurchaseDetails.productID,
        'old',
      );
      expect(
        param.changeSubscriptionParam!.replacementMode,
        ReplacementMode.chargeProratedPrice,
      );
    });

    test(
      'one the app does not know about is replaced too, never doubled',
      () async {
        final store = _FakeStore(owned: _owned('old'));
        await PlayBillingService(store).buySubscription('new');
        final param = store.bought.single as GooglePlayPurchaseParam;
        expect(
          param.changeSubscriptionParam!.replacementMode,
          ReplacementMode.deferred,
        );
      },
    );

    test('a change with nothing to replace does not buy', () async {
      final store = _FakeStore();
      await expectLater(
        PlayBillingService(
          store,
        ).buySubscription('new', change: SubscriptionChange.upgrade),
        throwsA(isA<BillingUnavailable>()),
      );
      expect(store.bought, isEmpty);
    });

    test('says whether the subscription renews', () async {
      final service = PlayBillingService(
        _FakeStore(owned: _owned('old', renews: false)),
      );
      expect(await service.willRenew('old'), isFalse);
      expect(await service.willRenew('other'), isNull);
      expect(await PlayBillingService(_FakeStore()).willRenew('old'), isNull);
    });
  });

  test('the release backend still verifies nothing', () {
    expect(
      () => const UnavailableSubscriptionBackend().verifyPurchase(
        _receipt(PlanId.pro, _monthly),
      ),
      throwsA(isA<VerificationFailed>()),
    );
  });
}

GooglePlayPurchaseDetails _owned(String product, {bool renews = true}) =>
    GooglePlayPurchaseDetails.fromPurchase(
      PurchaseWrapper(
        orderId: 'o',
        packageName: 'p',
        purchaseTime: 0,
        purchaseToken: 'token',
        signature: 's',
        products: [product],
        isAutoRenewing: renews,
        originalJson: '',
        isAcknowledged: true,
        purchaseState: PurchaseStateWrapper.purchased,
      ),
    ).single;

class _FakeStore implements InAppPurchase {
  _FakeStore({this.owned});

  final GooglePlayPurchaseDetails? owned;
  final bought = <PurchaseParam>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => const Stream.empty();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: [
          for (final id in ids)
            ProductDetails(
              id: id,
              title: id,
              description: '',
              price: '1',
              rawPrice: 1,
              currencyCode: 'EGP',
            ),
        ],
        notFoundIDs: const [],
      );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought.add(purchaseParam);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getPlatformAddition
          ? _FakeAddition(owned)
          : super.noSuchMethod(invocation);
}

class _FakeAddition implements InAppPurchaseAndroidPlatformAddition {
  _FakeAddition(this.owned);

  final GooglePlayPurchaseDetails? owned;

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async =>
      QueryPurchaseDetailsResponse(
        // ignore: use_null_aware_elements
        pastPurchases: [if (owned case final purchase?) purchase],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
