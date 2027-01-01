import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_repository.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/api/user/account_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/request_flow_store.dart';
import 'package:tut_care/core/cache/suggestion_store.dart';
import 'package:tut_care/core/cache/terms_consent_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/presention/payment/payment_data/payment_service.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fake_services.dart';

/// Two people on one phone, one after the other, without closing the app. The
/// services are the ones the app registers, so this also fails when one of
/// them isn't connected to the clean-up. Only the server and the store are
/// fakes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeServer server;
  late Directory temp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies();
    addTearDown(getIt.reset);

    // The phone's temporary folder. Never the computer's own.
    temp = await Directory.systemTemp.createTemp('next_user_test');
    addTearDown(() => temp.delete(recursive: true));
    getIt
      ..unregister<CachedFiles>()
      ..registerSingleton(CachedFiles(folders: () async => [temp]));

    server = FakeServer((request) {
      if (request.path != '/auth/otp/verify') {
        return FakeReply.json(200, {'success': true, 'message': 'ok'});
      }
      final mona = (request.data as Map)['phone'] == '+201000000001';
      return FakeReply.json(200, {
        'success': true,
        'data': {
          'accessToken': mona ? 'mona-A' : 'omar-A',
          'refreshToken': mona ? 'mona-R' : 'omar-R',
          'expiresIn': 900,
          'isNewUser': false,
          'user': {
            '_id': mona ? 'u1' : 'u2',
            'phone': (request.data as Map)['phone'],
            'role': 'seeker',
            'status': 'active',
            'name': mona ? 'Mona' : 'Omar',
          },
        },
      });
    });
    getIt<Dio>()
      ..options.baseUrl = 'https://example.test/api/v1'
      ..httpClientAdapter = server;

    // The debug store asks to pay in a sheet; this one just says yes.
    getIt
      ..unregister<BillingService>()
      ..registerSingleton<BillingService>(
        FakeBillingService(
          onBuy: (id) => [
            BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
          ],
        ),
      );
  });

  Future<void> signIn(String phone) =>
      getIt<AuthRepository>().verifyOtp(phone: phone, code: '123456');

  SubscriptionRepository plans() => getIt<SubscriptionRepository>();

  Future<void> buy(PlanId plan) =>
      plans().subscribe(plan, BillingPeriod.monthly).drain<void>();

  /// Mona signs in and uses everything that remembers something.
  Future<void> useAsMona() async {
    await signIn('+201000000001');
    await getIt<ProfileStore>().save(name: 'Mona', area: 'Giza');
    await getIt<TermsConsentStore>().accept('1.0', DateTime.utc(2027));
    await getIt<SuggestionStore>().add('A ramp, please');
    await getIt<RequestFlowStore>().markRequestSent();
    await buy(PlanId.plus);
    for (final pack in SubscriptionCatalogue.topUps) {
      await plans().topUp(pack).drain<void>();
    }
    plans().trialEndsOn = DateTime(2027, 2);
    await getIt<PaymentService>().addCard(last4: '1111');
    // Nothing of a card is ever written to the phone.
    final saved = await SharedPreferences.getInstance();
    expect(
      [for (final key in saved.getKeys()) '$key=${saved.get(key)}'].join(),
      isNot(contains('1111')),
    );
    File('${temp.path}/scaled_mona.jpg').writeAsBytesSync([1, 2, 3]);

    // All of it is really there before anyone signs out.
    expect(plans().currentPlan, PlanId.plus);
    expect((await plans().loadUsage())?.extra?.images, greaterThan(0));
    expect(getIt<PaymentService>().savedCards, hasLength(2));
  }

  Future<void> expectNothingOfMona() async {
    expect(temp.listSync(), isEmpty);
    expect(plans().activeSubscription, isNull);
    expect(plans().currentPlan, PlanId.free);
    expect(plans().hasSubscription, isFalse);
    expect(plans().trialEndsOn, isNull);
    expect(await plans().loadUsage(), isNull);
    expect(getIt<PaymentService>().savedCards.map((c) => c.last4), ['4421']);
    expect(getIt<ProfileStore>().area, isNull);
    expect(getIt<TermsConsentStore>().consent, isNull);
    expect(getIt<SuggestionStore>().all, isEmpty);
    expect(getIt<RequestFlowStore>().isFirstRequest, isTrue);
  }

  /// Omar signs in, and only has what is his.
  Future<void> expectOmarStartsEmpty() async {
    await signIn('+201000000002');
    expect(await getIt<SessionStore>().accessToken, 'omar-A');
    expect(getIt<ProfileStore>().name, 'Omar');
    expect(getIt<ProfileStore>().phone, '+201000000002');
    await expectNothingOfMona();

    // Basic is a first subscription for him, not a downgrade from hers.
    expect(plans().changeFor(PlanId.basic, BillingPeriod.monthly), isNull);
    await buy(PlanId.basic);
    expect(plans().currentPlan, PlanId.basic);
    expect(plans().activeSubscription?.next, isNull);
    expect((await plans().loadUsage())?.extra, isNull);

    // And her balance isn't added to his.
    final images = SubscriptionCatalogue.topUps
        .firstWhere((pack) => pack.kind == TopUpKind.images);
    await plans().topUp(images).drain<void>();
    expect((await plans().loadUsage())?.extra?.images, images.amount);
    expect((await plans().loadUsage())?.extra?.speechMinutes, 0);
  }

  test('after logging out', () async {
    await useAsMona();
    await getIt<AuthRepository>().logout();
    expect(server.count('/auth/logout'), 1);
    expect(await getIt<SessionStore>().hasSession, isFalse);
    expect(getIt<ProfileStore>().name, isNull);
    await expectNothingOfMona();
    await expectOmarStartsEmpty();
  });

  test('after the server ended the session', () async {
    // The app's own cubit listens for it.
    final cubit = getIt<GlobalCubit>();
    addTearDown(cubit.close);
    await useAsMona();
    await getIt<SessionStore>().endSession();
    await pumpEventQueue();
    await expectNothingOfMona();
    await expectOmarStartsEmpty();
  });

  test('after deleting the account', () async {
    await useAsMona();
    await getIt<AccountRepository>().deleteAccount();
    await expectNothingOfMona();
    await expectOmarStartsEmpty();
  });

  test('when Omar signs in without Mona logging out', () async {
    await useAsMona();
    await expectOmarStartsEmpty();
  });

  test('a purchase still being checked at log out is not given to Omar',
      () async {
    final gate = Completer<void>();
    final repository = SubscriptionRepository(
      getIt<BillingService>(),
      FakeSubscriptionBackend(gate: gate),
      userData: getIt<LocalUserData>(),
      useLocal: true,
    );
    await signIn('+201000000001');
    final plan =
        repository.subscribe(PlanId.pro, BillingPeriod.monthly).drain<void>();
    final pack =
        repository.topUp(SubscriptionCatalogue.topUps.first).drain<void>();
    await pumpEventQueue();
    await getIt<AuthRepository>().logout();
    await signIn('+201000000002');
    gate.complete();
    await Future.wait([plan, pack]);

    expect(repository.activeSubscription, isNull);
    await repository
        .subscribe(PlanId.basic, BillingPeriod.monthly)
        .drain<void>();
    expect((await repository.loadUsage())?.extra, isNull);
  });
}
