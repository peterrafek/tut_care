// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/auth/auth_repository.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';

import '../../helpers/auth_fixture.dart';
import '../../helpers/fake_http.dart';

Map<String, Object?> _signIn({
  String id = 'u1',
  String role = 'seeker',
  String? name,
  String status = 'active',
}) =>
    ok({
      'accessToken': 'A1',
      'refreshToken': 'R1',
      'expiresIn': 900,
      'isNewUser': name == null,
      'user': {
        '_id': id,
        'phone': '+201012345678',
        'role': role,
        'status': status,
        if (name != null) 'name': name,
      },
    });

void main() {
  group('POST /auth/otp/request', () {
    test('sends phone, language, role seeker and the given termsVersion',
        () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, ok({'expiresIn': 300, 'resendAfter': 60})),
      );
      final result = await f.auth.requestOtp(
        phone: '+201012345678',
        language: 'ar',
        termsVersion: '1.0.0',
      );
      expect(result, isA<Success>());
      final sent = f.requests('/auth/otp/request').single;
      expect(sent.method, 'POST');
      expect(sent.data, {
        'phone': '+201012345678',
        'language': 'ar',
        'role': 'seeker',
        'termsVersion': '1.0.0',
      });
      // A public call: no token.
      expect(sent.headers['Authorization'], isNull);
      final challenge = (result as Success).data.data;
      expect(challenge.expiresIn, 300);
      expect(challenge.resendAfter, 60);
    });

    test(
        'it always asks for the seeker role: there is no way to ask for '
        'an assistant code', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, ok({'expiresIn': 300, 'resendAfter': 60})),
      );
      await f.auth.requestOtp(
        phone: '+201012345678',
        language: 'en',
        termsVersion: '1.0.0',
      );
      expect(f.requests('/auth/otp/request').single.data['role'], 'seeker');
    });

    test('429 carries the wait from Retry-After', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(
          429,
          err('RATE_LIMITED', 'Too many'),
          headers: {'retry-after': '42'},
        ),
      );
      final result = await f.auth.requestOtp(
        phone: '+201012345678',
        language: 'en',
        termsVersion: '1.0.0',
      );
      final error = (result as Failure).responseException.error!;
      expect(error.kind, ApiErrorKind.rateLimited);
      expect(error.retryAfter, const Duration(seconds: 42));
    });

    test('missing expiresIn / resendAfter stay null, nothing is invented',
        () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, ok(<String, Object?>{})),
      );
      final result = await f.auth.requestOtp(
        phone: '+201012345678',
        language: 'en',
        termsVersion: '1.0.0',
      );
      final challenge = (result as Success).data.data;
      expect(challenge.expiresIn, isNull);
      expect(challenge.resendAfter, isNull);
    });
  });

  group('POST /auth/otp/verify', () {
    test('sends phone, ASCII code, the persisted device id and no fcmToken',
        () async {
      final f = await AuthFixture.create((_) => FakeReply.json(200, _signIn()));
      await f.auth.verifyOtp(phone: '+201012345678', code: '١٢٣٤٥٦');
      final sent = f.requests('/auth/otp/verify').single;
      final body = sent.data as Map;
      expect(body['phone'], '+201012345678');
      expect(body['code'], '123456');
      expect(body['deviceId'], await f.session.deviceId);
      expect(body.containsKey('role'), isFalse);
      expect(body.containsKey('fcmToken'), isFalse);
      expect(sent.headers['Authorization'], isNull);
    });

    test('on success: tokens saved, name and phone kept for Profile', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, _signIn(name: 'Sara')),
      );
      final result = await f.auth.verifyOtp(
        phone: '+201012345678',
        code: '123456',
      );
      expect(result, isA<Success>());
      expect(await f.session.accessToken, 'A1');
      expect(await f.session.refreshToken, 'R1');
      expect(f.profile.name, 'Sara');
      expect(f.profile.phone, '+201012345678');
    });

    test('on failure nothing is saved', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(401, err('INVALID_OTP', 'Wrong')),
      );
      final result = await f.auth.verifyOtp(
        phone: '+201012345678',
        code: '000000',
      );
      expect(result, isA<Failure>());
      expect(await f.session.hasSession, isFalse);
      expect(f.profile.name, isNull);
    });

    test('409: the number belongs to another role', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(409, err('ROLE_CONFLICT', 'Other role')),
      );
      final result = await f.auth.verifyOtp(
        phone: '+201012345678',
        code: '123456',
      );
      expect(
        (result as Failure).responseException.error!.kind,
        ApiErrorKind.conflict,
      );
      expect(await f.session.hasSession, isFalse);
    });

    test('another person signing in does not see the previous name', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, _signIn(id: 'new-user')),
        saved: {
          'api_last_user_id': 'old-user',
          'profileName': 'Previous Person',
          'profileArea': 'Maadi',
          'firstRequestSent': true,
        },
      );
      expect(f.profile.name, 'Previous Person');
      await f.auth.verifyOtp(phone: '+201012345678', code: '123456');
      expect(f.profile.name, isNull);
      expect(f.profile.area, isNull);
      expect(f.preferences.getBool(key: 'firstRequestSent'), isFalse);
      expect(f.preferences.getString(key: 'api_last_user_id'), 'new-user');
    });

    test('the same person signing in again keeps their data', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(200, _signIn(id: 'u1')),
        saved: {'api_last_user_id': 'u1', 'profileArea': 'Maadi'},
      );
      await f.auth.verifyOtp(phone: '+201012345678', code: '123456');
      expect(f.profile.area, 'Maadi');
    });

    test('an answer without tokens is malformed, not a sign-in', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(
            200,
            ok({
              'user': {'_id': 'u1', 'role': 'seeker'}
            })),
      );
      final result = await f.auth.verifyOtp(
        phone: '+201012345678',
        code: '123456',
      );
      expect(
        (result as Failure).responseException.error!.kind,
        ApiErrorKind.malformed,
      );
      expect(await f.session.hasSession, isFalse);
    });
  });

  group('GET /config/terms', () {
    test('asks in the given language, without a token', () async {
      final f = await AuthFixture.create(
        (_) => FakeReply.json(
          200,
          ok({'termsVersion': '1.0.0', 'content': 'Terms…'}),
        ),
      );
      await f.session.saveTokens(accessToken: 'A', refreshToken: 'R');
      final result = await f.auth.terms('ar');
      expect((result as Success).data.data.content, 'Terms…');
      final sent = f.requests('/config/terms').single;
      expect(sent.queryParameters, {'lang': 'ar'});
      expect(sent.headers['Authorization'], isNull);
    });
  });

  group('logout', () {
    Future<AuthFixture> signedIn(
        FakeReply Function(RequestOptions) handler) async {
      final f = await AuthFixture.create(
        handler,
        saved: {
          'api_last_user_id': 'u1',
          'api_last_role': 'seeker',
          'profileName': 'Sara',
          'profilePhone': '+201012345678',
          'firstRequestSent': true,
          'helpSuggestions': ['a suggestion'],
          // Kept: language and settings.
          'isArLanguage': true,
          'highContrast': true,
          'themePreference': 'dark',
        },
      );
      await f.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      return f;
    }

    void expectCleared(AuthFixture f) {
      expect(f.profile.name, isNull);
      expect(f.profile.phone, isNull);
      expect(f.preferences.getString(key: 'api_last_role'), isEmpty);
      expect(f.preferences.getString(key: 'api_last_user_id'), isEmpty);
      expect(f.preferences.getBool(key: 'firstRequestSent'), isFalse);
      expect(f.preferences.getStringList(key: 'helpSuggestions'), isEmpty);
    }

    Future<void> expectKept(AuthFixture f, String deviceId) async {
      expect(await f.session.deviceId, deviceId);
      expect(f.preferences.getBool(key: 'isArLanguage'), isTrue);
      expect(f.preferences.getBool(key: 'highContrast'), isTrue);
      expect(f.preferences.getString(key: 'themePreference'), 'dark');
    }

    test('calls POST /auth/logout with the token, then clears everything',
        () async {
      final f = await signedIn(
          (_) => FakeReply.json(200, {'success': true, 'message': 'ok'}));
      final deviceId = await f.session.deviceId;
      await f.auth.logout();
      final sent = f.requests('/auth/logout').single;
      expect(sent.method, 'POST');
      expect(sent.headers['Authorization'], 'Bearer A1');
      expect(await f.session.hasSession, isFalse);
      expectCleared(f);
      await expectKept(f, deviceId);
      await Future<void>.delayed(Duration.zero);
      expect(f.sessionEnded, greaterThanOrEqualTo(1));
    });

    test('still signs out here when there is no network', () async {
      final f = await signedIn((_) => FakeReply.fail(connectionError()));
      final deviceId = await f.session.deviceId;
      await f.auth.logout();
      expect(await f.session.hasSession, isFalse);
      expect(await f.session.accessToken, isNull);
      expectCleared(f);
      await expectKept(f, deviceId);
    });

    test('still signs out here when the server errors', () async {
      final f = await signedIn(
        (_) => FakeReply.json(500, err('SERVER_ERROR', 'boom')),
      );
      await f.auth.logout();
      expect(await f.session.hasSession, isFalse);
      expectCleared(f);
    });

    test('still signs out here when the token is already refused', () async {
      final f = await signedIn(
        (_) => FakeReply.json(401, err('UNAUTHORIZED', 'No')),
      );
      await f.auth.logout();
      expect(await f.session.hasSession, isFalse);
      expectCleared(f);
    });

    test('still signs out here when the server is too slow', () async {
      final previous = AuthRepository.logoutTimeout;
      AuthRepository.logoutTimeout = const Duration(milliseconds: 50);
      addTearDown(() => AuthRepository.logoutTimeout = previous);
      final f = await signedIn(
        (_) => FakeReply.json(
          200,
          {'success': true},
          delay: const Duration(milliseconds: 400),
        ),
      );
      final watch = Stopwatch()..start();
      await f.auth.logout();
      expect(watch.elapsedMilliseconds, lessThan(300));
      expect(await f.session.hasSession, isFalse);
      expectCleared(f);
    });

    test('the next person who signs in on this phone starts empty', () async {
      final f = await signedIn(
        (o) => o.path == '/auth/otp/verify'
            ? FakeReply.json(200, _signIn(id: 'u2'))
            : FakeReply.json(200, {'success': true}),
      );
      await f.auth.logout();
      await f.auth.verifyOtp(phone: '+201099999999', code: '123456');
      expect(f.profile.name, isNull);
      expect(f.preferences.getBool(key: 'firstRequestSent'), isFalse);
    });
  });
}
