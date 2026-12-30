// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/auth/auth_models.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/core/router/launch_destination.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/auth/phone/views_model/phone_cubit.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/presention/auth/your_name/views_model/your_name_cubit.dart';

import '../../helpers/auth_fixture.dart';
import '../../helpers/fake_http.dart';

const _challenge = {'expiresIn': 300, 'resendAfter': 60};

FakeReply _configWith(String? terms) => FakeReply.json(
      200,
      ok({
        'paymentMethods': ['cash'],
        if (terms != null) 'termsVersion': terms,
      }),
    );

Map<String, Object?> _user({
  String role = 'seeker',
  String? name,
  String status = 'active',
  String? reason,
}) =>
    ok({
      'accessToken': 'A1',
      'refreshToken': 'R1',
      'user': {
        '_id': 'u1',
        'phone': '+201012345678',
        'role': role,
        'status': status,
        if (name != null) 'name': name,
        if (reason != null) 'statusReason': reason,
      },
    });

void main() {
  group('PhoneCubit', () {
    Future<(AuthFixture, PhoneCubit)> make(
      FakeReply Function(RequestOptions) handler,
    ) async {
      final f = await AuthFixture.create(handler);
      final cubit = PhoneCubit(f.auth, f.config);
      addTearDown(cubit.close);
      return (f, cubit);
    }

    SubmitPhoneIntent submit(String input, [String language = 'en']) =>
        SubmitPhoneIntent(input: input, language: language);

    test('sends the normalized number with the terms version of /config',
        () async {
      final (f, cubit) = await make(
        (o) => o.path == '/config'
            ? _configWith('2.5.0')
            : FakeReply.json(200, ok(_challenge)),
      );
      await cubit.doIntent(intent: submit('٠١٠ ١٢٣٤ ٥٦٧٨', 'ar'));
      expect(cubit.state.status, PhoneStatus.sent);
      expect(cubit.state.phone, '+201012345678');
      expect(cubit.state.challenge?.resendAfter, 60);
      expect(f.requests('/auth/otp/request').single.data, {
        'phone': '+201012345678',
        'language': 'ar',
        'role': 'seeker',
        'termsVersion': '2.5.0',
      });
    });

    test('with no terms version yet, the config is fetched first', () async {
      final (f, cubit) = await make(
        (o) => o.path == '/config'
            ? _configWith('1.0.0')
            : FakeReply.json(200, ok(_challenge)),
      );
      expect(f.config.current, isNull);
      await cubit.doIntent(intent: submit('01012345678'));
      expect(f.requests('/config'), hasLength(1));
      expect(
        f.requests('/auth/otp/request').single.data['termsVersion'],
        '1.0.0',
      );
    });

    test('config fails: error, no code is sent, and a retry works', () async {
      var configUp = false;
      final (f, cubit) = await make(
        (o) => o.path == '/config'
            ? (configUp
                ? _configWith('1.0.0')
                : FakeReply.fail(connectionError()))
            : FakeReply.json(200, ok(_challenge)),
      );
      await cubit.doIntent(intent: submit('01012345678'));
      expect(cubit.state.status, PhoneStatus.failed);
      expect(cubit.state.termsUnavailable, isTrue);
      expect(f.requests('/auth/otp/request'), isEmpty);

      configUp = true;
      await cubit.doIntent(intent: submit('01012345678'));
      expect(cubit.state.status, PhoneStatus.sent);
    });

    test('config without a termsVersion is also an error, never a guess',
        () async {
      final (f, cubit) = await make(
        (o) => o.path == '/config'
            ? _configWith(null)
            : FakeReply.json(200, ok(_challenge)),
      );
      await cubit.doIntent(intent: submit('01012345678'));
      expect(cubit.state.termsUnavailable, isTrue);
      expect(f.requests('/auth/otp/request'), isEmpty);
    });

    test('an empty or invalid number is not sent', () async {
      final (f, cubit) = await make((_) => _configWith('1.0.0'));
      await cubit.doIntent(intent: submit('  '));
      expect(cubit.state.fieldIssue, PhoneFieldIssue.empty);
      await cubit.doIntent(intent: submit('0101234'));
      expect(cubit.state.fieldIssue, PhoneFieldIssue.invalid);
      expect(f.server.requests, isEmpty);
    });

    test('pressing twice sends one code', () async {
      final (f, cubit) = await make(
        (o) => o.path == '/config'
            ? _configWith('1.0.0')
            : FakeReply.json(
                200,
                ok(_challenge),
                delay: const Duration(milliseconds: 50),
              ),
      );
      await Future.wait([
        cubit.doIntent(intent: submit('01012345678')),
        cubit.doIntent(intent: submit('01012345678')),
      ]);
      expect(f.requests('/auth/otp/request'), hasLength(1));
    });

    test('429 keeps the wait; offline is reported as network', () async {
      final (_, limited) = await make(
        (o) => o.path == '/config'
            ? _configWith('1.0.0')
            : FakeReply.json(
                429,
                err('RATE_LIMITED', 'x'),
                headers: {'retry-after': '30'},
              ),
      );
      await limited.doIntent(intent: submit('01012345678'));
      expect(limited.state.error?.kind, ApiErrorKind.rateLimited);
      expect(limited.state.error?.retryAfter, const Duration(seconds: 30));

      final (_, offline) = await make(
        (o) => o.path == '/config'
            ? _configWith('1.0.0')
            : FakeReply.fail(connectionError()),
      );
      await offline.doIntent(intent: submit('01012345678'));
      expect(offline.state.error?.kind, ApiErrorKind.network);
    });
  });

  group('VerificationCubit', () {
    late DateTime now;
    DateTime clock() => now;

    Future<(AuthFixture, VerificationCubit)> make(
      FakeReply Function(RequestOptions) handler, {
      Map<String, Object> saved = const {},
      OtpChallenge challenge = const OtpChallenge(
        expiresIn: 300,
        resendAfter: 60,
      ),
    }) async {
      now = DateTime(2026, 1, 1, 12);
      final f = await AuthFixture.create(handler, saved: saved);
      final cubit = VerificationCubit(
        args: VerificationArgs(
          phone: '+201012345678',
          challenge: challenge,
          sentAt: now,
          language: 'en',
        ),
        auth: f.auth,
        config: f.config,
        userData: f.userData,
        profile: f.profile,
        now: clock,
      );
      addTearDown(cubit.close);
      return (f, cubit);
    }

    group('timers come from the clock', () {
      test('resend and expiry moments are sentAt + the server seconds',
          () async {
        final (_, cubit) = await make((_) => FakeReply.json(200, _user()));
        expect(cubit.state.resendAt, now.add(const Duration(seconds: 60)));
        expect(cubit.state.expiresAt, now.add(const Duration(seconds: 300)));
      });

      test('no expiresIn: no expiry is invented; no resendAfter: resend now',
          () async {
        final (_, cubit) = await make(
          (_) => FakeReply.json(200, _user()),
          challenge: const OtpChallenge(),
        );
        expect(cubit.state.expiresAt, isNull);
        expect(cubit.state.resendAt, now);
      });

      test(
          'resend is refused before the moment and allowed after, even if '
          'the app was in the background in between', () async {
        final (f, cubit) = await make(
          (o) => o.path == '/config'
              ? _configWith('1.0.0')
              : FakeReply.json(200, ok(_challenge)),
        );
        now = now.add(const Duration(seconds: 59));
        await cubit.doIntent(intent: const ResendCodeIntent());
        expect(f.requests('/auth/otp/request'), isEmpty);

        // No ticks happened in between: only the clock moved.
        now = now.add(const Duration(seconds: 2));
        await cubit.doIntent(intent: const ResendCodeIntent());
        expect(f.requests('/auth/otp/request'), hasLength(1));
        expect(cubit.state.sentCount, 2);
        // The new code has its own moments.
        expect(cubit.state.resendAt, now.add(const Duration(seconds: 60)));
        expect(cubit.state.expiresAt, now.add(const Duration(seconds: 300)));
      });

      test('resend sends the seeker role and the config terms version',
          () async {
        final (f, cubit) = await make(
          (o) => o.path == '/config'
              ? _configWith('3.1.0')
              : FakeReply.json(200, ok(_challenge)),
        );
        now = now.add(const Duration(seconds: 61));
        await cubit.doIntent(intent: const ResendCodeIntent());
        final body = f.requests('/auth/otp/request').single.data;
        expect(body['role'], 'seeker');
        expect(body['termsVersion'], '3.1.0');
        expect(body['phone'], '+201012345678');
      });
    });

    group('verifying', () {
      test('fewer than 6 digits: asked to finish, nothing sent', () async {
        final (f, cubit) = await make((_) => FakeReply.json(200, _user()));
        await cubit.doIntent(intent: const VerifyCodeIntent('123'));
        expect(cubit.state.incomplete, isTrue);
        expect(f.requests('/auth/otp/verify'), isEmpty);
      });

      test('pressing Verify twice sends one request', () async {
        final (f, cubit) = await make(
          (_) => FakeReply.json(
            200,
            _user(name: 'Sara'),
            delay: const Duration(milliseconds: 50),
          ),
        );
        await Future.wait([
          cubit.doIntent(intent: const VerifyCodeIntent('123456')),
          cubit.doIntent(intent: const VerifyCodeIntent('123456')),
        ]);
        expect(f.requests('/auth/otp/verify'), hasLength(1));
      });

      for (final status in [400, 401, 422]) {
        test('a wrong or expired code ($status) keeps the screen, no sign-in',
            () async {
          final (f, cubit) = await make(
            (_) => FakeReply.json(status, err('INVALID_OTP', 'x')),
          );
          await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
          expect(cubit.state.status, VerificationStatus.failed);
          expect(cubit.state.error?.statusCode, status);
          expect(cubit.state.destination, isNull);
          expect(await f.session.hasSession, isFalse);
        });
      }

      test('after a failure the user can try again', () async {
        var attempts = 0;
        final (_, cubit) = await make(
          (_) => ++attempts == 1
              ? FakeReply.json(401, err('INVALID_OTP', 'x'))
              : FakeReply.json(200, _user(name: 'Sara')),
        );
        await cubit.doIntent(intent: const VerifyCodeIntent('111111'));
        await cubit.doIntent(intent: const VerifyCodeIntent('222222'));
        expect(cubit.state.status, VerificationStatus.signedIn);
      });

      test('429 locks sending until the Retry-After moment', () async {
        final (f, cubit) = await make(
          (_) => FakeReply.json(
            429,
            err('RATE_LIMITED', 'x'),
            headers: {'retry-after': '30'},
          ),
        );
        await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
        expect(cubit.state.error?.kind, ApiErrorKind.rateLimited);
        expect(cubit.state.lockedUntil, now.add(const Duration(seconds: 30)));

        now = now.add(const Duration(seconds: 10));
        await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
        expect(f.requests('/auth/otp/verify'), hasLength(1));

        now = now.add(const Duration(seconds: 21));
        await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
        expect(f.requests('/auth/otp/verify'), hasLength(2));
      });

      test('409 and 403 and offline are told apart', () async {
        for (final (reply, kind) in [
          (
            FakeReply.json(409, err('ROLE_CONFLICT', 'x')),
            ApiErrorKind.conflict
          ),
          (FakeReply.json(403, err('FORBIDDEN', 'x')), ApiErrorKind.forbidden),
          (FakeReply.fail(connectionError()), ApiErrorKind.network),
        ]) {
          final (_, cubit) = await make((_) => reply);
          await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
          expect(cubit.state.error?.kind, kind);
        }
      });
    });

    group('where sign-in leads: the returned user decides', () {
      Future<LaunchDestination> signIn(
        Map<String, Object?> body, {
        Map<String, Object> saved = const {},
      }) async {
        final (_, cubit) = await make(
          (_) => FakeReply.json(200, body),
          saved: saved,
        );
        await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
        expect(cubit.state.status, VerificationStatus.signedIn);
        return cubit.state.destination!;
      }

      test('a client with a name goes Home', () async {
        expect((await signIn(_user(name: 'Sara'))).route, RouteNames.home);
      });

      test('a client without a name goes to Your name, new or not', () async {
        expect((await signIn(_user())).route, RouteNames.yourName);
      });

      test('a blank name counts as none', () async {
        expect((await signIn(_user(name: '   '))).route, RouteNames.yourName);
      });

      test('skipped earlier on this device: Home', () async {
        final destination = await signIn(
          _user(),
          saved: {'api_name_skipped': true},
        );
        expect(destination.route, RouteNames.home);
      });

      test('an assistant account is not opened as a client', () async {
        final destination = await signIn(_user(role: 'assistant', name: 'A'));
        expect(destination.route, RouteNames.accountUnavailable);
        expect(
          (destination.arguments! as AccountUnavailableArgs).issue,
          AccountIssue.unsupportedRole,
        );
      });

      test('a suspended account shows its reason', () async {
        final destination = await signIn(
          _user(name: 'S', status: 'suspended', reason: 'Fraud report'),
        );
        final args = destination.arguments! as AccountUnavailableArgs;
        expect(args.issue, AccountIssue.suspended);
        expect(args.reason, 'Fraud report');
      });

      test('the role is remembered for offline launches', () async {
        final (f, cubit) = await make(
          (_) => FakeReply.json(200, _user(name: 'Sara')),
        );
        await cubit.doIntent(intent: const VerifyCodeIntent('123456'));
        expect(f.preferences.getString(key: 'api_last_role'), 'seeker');
      });
    });
  });

  group('YourNameCubit', () {
    Future<(AuthFixture, YourNameCubit)> make(
      FakeReply Function(RequestOptions) handler,
    ) async {
      final f = await AuthFixture.create(handler);
      await f.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      final cubit = YourNameCubit(f.users, f.profile, f.userData);
      addTearDown(cubit.close);
      return (f, cubit);
    }

    test('saves the trimmed name with PATCH /users/me', () async {
      final (f, cubit) = await make(
        (_) => FakeReply.json(200, ok({'name': 'Sara Ali'})),
      );
      await cubit.doIntent(intent: const SaveNameIntent('  Sara Ali '));
      expect(cubit.state.status, YourNameStatus.done);
      final sent = f.requests('/users/me').single;
      expect(sent.method, 'PATCH');
      expect(sent.data, {'name': 'Sara Ali'});
      expect(sent.headers['Authorization'], 'Bearer A1');
      expect(f.profile.name, 'Sara Ali');
    });

    test('a failed save is not treated as saved', () async {
      final (f, cubit) = await make((_) => FakeReply.fail(connectionError()));
      await cubit.doIntent(intent: const SaveNameIntent('Sara'));
      expect(cubit.state.status, YourNameStatus.failed);
      expect(f.profile.name, isNull);
      expect(f.userData.nameSkipped, isFalse);
    });

    test('empty name or Skip goes on and is remembered on this device',
        () async {
      final (f, cubit) = await make((_) => FakeReply.json(200, ok({})));
      await cubit.doIntent(intent: const SaveNameIntent('   '));
      expect(cubit.state.status, YourNameStatus.done);
      expect(f.requests('/users/me'), isEmpty);
      expect(f.userData.nameSkipped, isTrue);
    });

    test('pressing twice saves once', () async {
      final (f, cubit) = await make(
        (_) => FakeReply.json(
          200,
          ok({}),
          delay: const Duration(milliseconds: 50),
        ),
      );
      await Future.wait([
        cubit.doIntent(intent: const SaveNameIntent('Sara')),
        cubit.doIntent(intent: const SaveNameIntent('Sara')),
      ]);
      expect(f.requests('/users/me'), hasLength(1));
    });
  });
}
