import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/subscription_repository.dart';
import 'package:tut_care/api/user/account_deletion.dart';
import 'package:tut_care/api/user/account_repository.dart';
import 'package:tut_care/core/billing/billing_service.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/cache/terms_consent_store.dart';
import 'package:tut_care/core/constans/const_key.dart';

import '../../helpers/auth_fixture.dart';
import '../../helpers/fake_http.dart';
import '../../helpers/fake_services.dart';

class _ThrowingDeletion implements AccountDeletion {
  @override
  Future<Result<void>> deleteAccount() async => throw StateError('broken');
}

/// Someone signed in, with a profile, consent, a plan and a cached photo.
class _Signed {
  _Signed(this.fixture, this.subscriptions, this.folder);

  final AuthFixture fixture;
  final SubscriptionRepository subscriptions;
  final Directory folder;

  File get photo => File('${folder.path}/photo.jpg');

  static Future<_Signed> create() async {
    final fixture = await AuthFixture.create(
      (_) => FakeReply.fail(connectionError()),
      saved: {
        ConstKeys.lastUserId: 'u1',
        ConstKeys.lastRole: 'seeker',
        ConstKeys.helpSuggestions: ['A ramp, please'],
        ConstKeys.isArLanguage: true,
        ConstKeys.uiScale: 1.5,
      },
    );
    await fixture.session.saveTokens(accessToken: 'A', refreshToken: 'R');
    await fixture.profile.saveAccount(phone: '+20100');
    await fixture.profile.save(name: 'Mona', area: 'Giza');
    await TermsConsentStore(fixture.preferences)
        .accept('1.0', DateTime.utc(2026, 12, 31));
    final subscriptions = SubscriptionRepository(
      FakeBillingService(
        onBuy: (id) => [
          BillingPurchased(PurchaseReceipt(productId: id, token: 't')),
        ],
      ),
      FakeSubscriptionBackend(),
      userData: fixture.userData,
      useLocal: true,
    );
    await subscriptions.subscribe(PlanId.plus, BillingPeriod.monthly).toList();
    final folder = await Directory.systemTemp.createTemp('account_test');
    addTearDown(() => folder.delete(recursive: true));
    final signed = _Signed(fixture, subscriptions, folder);
    await signed.photo.writeAsString('x');
    return signed;
  }

  AccountRepository repository(AccountDeletion deletion,
          {CachedFiles? files}) =>
      AccountRepository(
        deletion,
        fixture.session,
        fixture.userData,
        files ?? CachedFiles(folders: () async => [folder]),
      );

  Future<void> expectUntouched() async {
    expect(await fixture.session.accessToken, 'A');
    expect(await fixture.session.refreshToken, 'R');
    expect(fixture.profile.name, 'Mona');
    expect(TermsConsentStore(fixture.preferences).consent?.version, '1.0');
    expect(subscriptions.hasSubscription, isTrue);
    expect(photo.existsSync(), isTrue);
    expect(fixture.sessionEnded, 0);
  }
}

void main() {
  test('a confirmed deletion clears everything about the user', () async {
    final signed = await _Signed.create();
    final result =
        await signed.repository(FakeAccountDeletion()).deleteAccount();
    expect(result, isA<Success<void>>());

    final fixture = signed.fixture;
    expect(await fixture.session.hasSession, isFalse);
    expect(fixture.storage.values, isNot(contains(ConstKeys.accessToken)));
    expect(fixture.storage.values, isNot(contains(ConstKeys.refreshToken)));
    expect(fixture.profile.name, isNull);
    expect(fixture.profile.phone, isNull);
    expect(fixture.profile.area, isNull);
    expect(TermsConsentStore(fixture.preferences).consent, isNull);
    for (final key in [ConstKeys.lastUserId, ConstKeys.lastRole]) {
      expect(fixture.preferences.getString(key: key), isEmpty, reason: key);
    }
    expect(
      fixture.preferences.getStringList(key: ConstKeys.helpSuggestions),
      isEmpty,
    );
    expect(signed.subscriptions.activeSubscription, isNull);
    expect(signed.photo.existsSync(), isFalse);
    // The phone's own settings stay.
    expect(fixture.preferences.getBool(key: ConstKeys.isArLanguage), isTrue);
    expect(fixture.preferences.getDouble(key: ConstKeys.uiScale), 1.5);
    // Ending the session would open Welcome over "Your account is deleted".
    expect(fixture.sessionEnded, 0);
    // Nothing is sent, log out included.
    expect(fixture.server.requests, isEmpty);
  });

  for (final kind in [
    ApiErrorKind.network,
    ApiErrorKind.timeout,
    ApiErrorKind.server,
    ApiErrorKind.unauthorized,
    ApiErrorKind.malformed,
  ]) {
    test('$kind changes nothing on the phone', () async {
      final signed = await _Signed.create();
      final result = await signed
          .repository(FakeAccountDeletion()..failure = kind)
          .deleteAccount();
      expect((result as Failure).responseException.error?.kind, kind);
      await signed.expectUntouched();
    });
  }

  test('an unexpected error counts as a failure', () async {
    final signed = await _Signed.create();
    final result = await signed.repository(_ThrowingDeletion()).deleteAccount();
    expect(result, isA<Failure<void>>());
    await signed.expectUntouched();
  });

  test('without an endpoint it always fails and sends nothing', () async {
    final signed = await _Signed.create();
    final result = await signed
        .repository(const UnavailableAccountDeletion())
        .deleteAccount();
    expect(
      (result as Failure).responseException.error?.kind,
      ApiErrorKind.notConfigured,
    );
    expect(signed.fixture.server.requests, isEmpty);
    await signed.expectUntouched();
  });

  test('a clean-up step that fails stops nothing', () async {
    final signed = await _Signed.create();
    final result = await signed
        .repository(
          FakeAccountDeletion(),
          files: CachedFiles(folders: () async => throw StateError('no disk')),
        )
        .deleteAccount();
    expect(result, isA<Success<void>>());
    expect(await signed.fixture.session.hasSession, isFalse);
    expect(signed.fixture.profile.name, isNull);
    expect(signed.subscriptions.activeSubscription, isNull);
  });

  group('whether there is a subscription', () {
    SubscriptionRepository repository({required bool useLocal}) =>
        SubscriptionRepository(
          FakeBillingService(),
          FakeSubscriptionBackend(),
          useLocal: useLocal,
        );

    test('a release build cannot tell', () {
      expect(repository(useLocal: false).hasSubscription, isNull);
    });

    test('a debug build can', () {
      expect(repository(useLocal: true).hasSubscription, isFalse);
      expect(repository(useLocal: true).activeStoreProduct, isNull);
    });
  });
}
