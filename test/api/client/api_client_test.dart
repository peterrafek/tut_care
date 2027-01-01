import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/api/client/api_config.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/api_module.dart';
import 'package:tut_care/api/client/api_response.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/core/constans/const_key.dart';

import '../../helpers/fake_http.dart';

const _base = 'https://example.test/api/v1';

class Harness {
  Harness(FakeReply Function(RequestOptions) handler, {String base = _base})
      : server = FakeServer(handler),
        storage = FakeSecureStorage() {
    session = SessionStore(storage);
    dio = buildApiDio(session: session, baseUrl: base, adapter: server);
    http = ApiHttp(dio);
  }

  final FakeServer server;
  final FakeSecureStorage storage;
  late final SessionStore session;
  late final Dio dio;
  late final ApiHttp http;
  int sessionEnded = 0;

  Future<Result<ApiResponse<Object?>>> get(String path) =>
      http.get<Object?>(path, parse: (d) => d);
}

/// buildApiDio makes its own refresh Dio; give it the fake too.
Harness harness(FakeReply Function(RequestOptions) handler) {
  final h = Harness(handler);
  h.session.onSessionEnded.listen((_) => h.sessionEnded++);
  return h;
}

Map<String, Object?> tokens(String access, String refresh) => ok({
      'accessToken': access,
      'refreshToken': refresh,
      'expiresIn': 900,
      'isNewUser': false,
    });

void main() {
  group('base URL', () {
    test('trailing slashes and spaces are removed', () {
      expect(ApiConfig.normalizeBaseUrl(' https://h/api/v1/ '),
          'https://h/api/v1');
      expect(
          ApiConfig.normalizeBaseUrl('https://h/api/v1//'), 'https://h/api/v1');
    });

    for (final base in [_base, '$_base/']) {
      test('"$base" + /config keeps /api/v1 and has no double slash', () async {
        final h = Harness(
          (_) => FakeReply.json(200, ok({})),
          base: base,
        );
        await h.get('/config');
        final uri = h.server.requests.single.uri.toString();
        expect(uri, 'https://example.test/api/v1/config');
      });
    }

    test('query values are sent and nulls are left out', () async {
      final h = Harness((_) => FakeReply.json(200, ok([])));
      await h.http.get<Object?>(
        '/requests/mine',
        query: {'page': 2, 'limit': 10, 'status': null},
        parse: (d) => d,
      );
      expect(h.server.requests.single.uri.query, 'page=2&limit=10');
    });
  });

  group('success envelope', () {
    test('data and meta are read', () async {
      final h = Harness(
        (_) => FakeReply.json(
          200,
          ok([1, 2],
              meta: {'page': 1, 'limit': 2, 'total': 5, 'totalPages': 3}),
        ),
      );
      final result = await h.get('/x');
      final response = (result as Success<ApiResponse<Object?>>).data;
      expect(response.data, [1, 2]);
      expect(response.meta?.total, 5);
      expect(response.meta?.hasMore, isTrue);
    });

    test('an answer with only a message is accepted', () async {
      final h = Harness(
        (_) => FakeReply.json(200, {'success': true, 'message': 'Logged out'}),
      );
      final result = await h.get('/auth/logout');
      expect(
          (result as Success<ApiResponse<Object?>>).data.message, 'Logged out');
    });

    test('a body that is not the envelope is "malformed"', () async {
      final h = Harness((_) => FakeReply.text(200, '<html>oops</html>'));
      final result = await h.get('/x');
      expect(
        (result as Failure).responseException.error?.kind,
        ApiErrorKind.malformed,
      );
    });

    test('a parse that throws is "malformed", not a crash', () async {
      final h = Harness((_) => FakeReply.json(200, ok({'a': 1})));
      final result = await h.http.get<String>(
        '/x',
        parse: (d) => (d as Map)['missing'] as String,
      );
      expect(
        (result as Failure).responseException.error?.kind,
        ApiErrorKind.malformed,
      );
    });

    test('null fields in data are fine when the model allows them', () async {
      // Live GET /config has no _id, termsContent or freeAiDailyLimit.
      final h = Harness(
        (_) => FakeReply.json(
            200,
            ok({
              'paymentMethods': ['cash']
            })),
      );
      final result = await h.http.get<String?>(
        '/config',
        parse: (d) => (d as Map)['_id'] as String?,
      );
      expect((result as Success).data.data, isNull);
    });
  });

  group('error envelope', () {
    Future<ApiError> errorFor(FakeReply reply) async {
      final h = Harness((_) => reply);
      final result = await h.get('/x');
      return (result as Failure).responseException.error!;
    }

    test('422 lists the fields', () async {
      final e = await errorFor(
        FakeReply.json(
          422,
          err('VALIDATION_ERROR', 'Invalid', details: [
            {'field': 'phone', 'message': 'Must be E.164'},
            {'field': 'code', 'message': 'Required'},
          ]),
        ),
      );
      expect(e.kind, ApiErrorKind.validation);
      expect(e.code, 'VALIDATION_ERROR');
      expect(e.messageForField('phone'), 'Must be E.164');
      expect(e.messageForField('code'), 'Required');
      expect(e.messageForField('other'), isNull);
    });

    test('429 reads Retry-After in seconds', () async {
      final e = await errorFor(
        FakeReply.json(429, err('RATE_LIMITED', 'Slow down'),
            headers: {'retry-after': '42'}),
      );
      expect(e.kind, ApiErrorKind.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 42));
    });

    test('Retry-After as an HTTP date', () {
      final now = DateTime.utc(2026, 1, 1, 10, 0, 0);
      expect(
        ApiError.parseRetryAfter('Thu, 01 Jan 2026 10:01:00 GMT', now: now),
        const Duration(minutes: 1),
      );
      expect(ApiError.parseRetryAfter('garbage'), isNull);
      expect(ApiError.parseRetryAfter(null), isNull);
      expect(ApiError.parseRetryAfter('-5'), Duration.zero);
    });

    test('403 and 409 keep their code', () async {
      final forbidden = await errorFor(
        FakeReply.json(403, err('PHONE_VERIFICATION_REQUIRED', 'Verify')),
      );
      expect(forbidden.kind, ApiErrorKind.forbidden);
      expect(
          forbidden.hasCode(ApiErrorCodes.phoneVerificationRequired), isTrue);
      final conflict = await errorFor(
        FakeReply.json(409, err('PROOF_REQUIRED', 'Upload proof')),
      );
      expect(conflict.kind, ApiErrorKind.conflict);
      expect(conflict.hasCode(ApiErrorCodes.proofRequired), isTrue);
    });

    test('404 and 5xx', () async {
      expect(
        (await errorFor(FakeReply.json(404, err('NOT_FOUND', 'No')))).kind,
        ApiErrorKind.notFound,
      );
      expect(
        (await errorFor(FakeReply.text(502, '<html>Bad gateway</html>'))).kind,
        ApiErrorKind.server,
      );
    });

    test('a 4xx that is not the envelope is "malformed"', () async {
      expect(
        (await errorFor(FakeReply.text(400, 'nope'))).kind,
        ApiErrorKind.malformed,
      );
    });
  });

  group('network failures', () {
    test('no connection', () async {
      final h = Harness((_) => FakeReply.fail(connectionError()));
      final e = ((await h.get('/x')) as Failure).responseException.error!;
      expect(e.kind, ApiErrorKind.network);
    });

    test('timeout', () async {
      final h = Harness(
        (_) => FakeReply.fail(
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.receiveTimeout,
          ),
        ),
      );
      final e = ((await h.get('/x')) as Failure).responseException.error!;
      expect(e.kind, ApiErrorKind.timeout);
    });

    test('a missing base URL is reported, nothing is sent', () async {
      final h = Harness((_) => FakeReply.json(200, ok({})), base: '');
      final e = ((await h.get('/x')) as Failure).responseException.error!;
      expect(e.kind, ApiErrorKind.notConfigured);
      expect(h.server.requests, isEmpty);
    });
  });

  group('token', () {
    test('Bearer is sent when there is a token', () async {
      final h = Harness((_) => FakeReply.json(200, ok({})));
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      await h.get('/users/me');
      expect(h.server.requests.single.headers['Authorization'], 'Bearer A1');
    });

    test('nothing is sent without a token, or for sign-in calls', () async {
      final h = Harness((_) => FakeReply.json(200, ok({})));
      await h.get('/config');
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      await h.http.post<Object?>(
        '/auth/otp/request',
        body: {'phone': '+201000000000'},
        parse: (d) => d,
        authenticated: false,
      );
      for (final r in h.server.requests) {
        expect(r.headers.containsKey('Authorization'), isFalse);
      }
    });
  });

  group('refresh', () {
    test('TOKEN_EXPIRED: refresh once, save, retry with the new token',
        () async {
      late Harness h;
      var savedBeforeRetry = false;
      h = harness((o) {
        if (o.path == '/auth/refresh') {
          expect((o.data as Map)['refreshToken'], 'R1');
          return FakeReply.json(200, tokens('A2', 'R2'));
        }
        if (o.headers['Authorization'] == 'Bearer A1') {
          return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
        }
        // The retry: the rotated refresh token is already on disk.
        savedBeforeRetry = h.storage.values[ConstKeys.refreshToken] == 'R2' &&
            h.storage.values[ConstKeys.accessToken] == 'A2';
        return FakeReply.json(200, ok({'name': 'Ana'}));
      });
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');

      final result = await h.get('/users/me');

      expect(result, isA<Success>());
      expect(h.server.count('/auth/refresh'), 1);
      expect(h.server.count('/users/me'), 2);
      expect(savedBeforeRetry, isTrue);
      expect(await h.session.refreshToken, 'R2');
      expect(h.sessionEnded, 0);
    });

    test('concurrent 401s share one refresh call', () async {
      final h = harness((o) {
        if (o.path == '/auth/refresh') {
          return FakeReply.json(
            200,
            tokens('A2', 'R2'),
            delay: const Duration(milliseconds: 50),
          );
        }
        if (o.headers['Authorization'] == 'Bearer A1') {
          return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
        }
        return FakeReply.json(200, ok({}));
      });
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');

      final results = await Future.wait([
        h.get('/users/me'),
        h.get('/notifications'),
        h.get('/requests/mine'),
        h.get('/subscriptions/me'),
      ]);

      expect(results.every((r) => r is Success), isTrue);
      expect(h.server.count('/auth/refresh'), 1);
      expect(await h.session.refreshToken, 'R2');
    });

    test('a request that failed with an old token reuses the new one',
        () async {
      // Request B finishes with 401 after A already refreshed.
      final h = harness((o) {
        if (o.path == '/auth/refresh') {
          return FakeReply.json(200, tokens('A2', 'R2'));
        }
        if (o.headers['Authorization'] == 'Bearer A1') {
          return FakeReply.json(
            401,
            err('TOKEN_EXPIRED', 'Expired'),
            delay: Duration(milliseconds: o.path == '/slow' ? 120 : 0),
          );
        }
        return FakeReply.json(200, ok({}));
      });
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      final fast = h.get('/fast');
      final slow = h.get('/slow');
      expect(await fast, isA<Success>());
      expect(await slow, isA<Success>());
      expect(h.server.count('/auth/refresh'), 1);
    });

    for (final status in [401, 403, 422]) {
      test('refresh refused ($status): session cleared, sign-in requested',
          () async {
        final h = harness((o) {
          if (o.path == '/auth/refresh') {
            return FakeReply.json(status, err('INVALID_REFRESH_TOKEN', 'No'));
          }
          return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
        });
        await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');

        final result = await h.get('/users/me');
        await Future<void>.delayed(Duration.zero);

        expect(
          (result as Failure).responseException.error?.kind,
          ApiErrorKind.unauthorized,
        );
        expect(await h.session.refreshToken, isNull);
        expect(await h.session.accessToken, isNull);
        expect(h.sessionEnded, 1);
      });
    }

    test('no network during refresh does NOT sign the user out', () async {
      final h = harness((o) {
        if (o.path == '/auth/refresh') return FakeReply.fail(connectionError());
        return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
      });
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');

      final result = await h.get('/users/me');
      await Future<void>.delayed(Duration.zero);

      expect(
        (result as Failure).responseException.error?.kind,
        ApiErrorKind.network,
      );
      expect(await h.session.refreshToken, 'R1');
      expect(h.sessionEnded, 0);
    });

    test('a server error or rate limit on refresh keeps the session', () async {
      for (final status in [500, 429]) {
        final h = harness((o) {
          if (o.path == '/auth/refresh') {
            return FakeReply.json(status, err('X', 'later'));
          }
          return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
        });
        await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
        await h.get('/users/me');
        expect(await h.session.refreshToken, 'R1', reason: '$status');
        expect(h.sessionEnded, 0);
      }
    });

    test('a retry that is expired again is not refreshed a second time',
        () async {
      final h = harness((o) {
        if (o.path == '/auth/refresh') {
          return FakeReply.json(200, tokens('A2', 'R2'));
        }
        return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
      });
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      final result = await h.get('/users/me');
      expect(result, isA<Failure>());
      expect(h.server.count('/auth/refresh'), 1);
      expect(h.server.count('/users/me'), 2);
    });

    test('a token the server does not accept at all ends the session',
        () async {
      final h = harness(
        (_) =>
            FakeReply.json(401, err('UNAUTHORIZED', 'Authentication required')),
      );
      await h.session.saveTokens(accessToken: 'bad', refreshToken: 'R1');
      await h.get('/users/me');
      await Future<void>.delayed(Duration.zero);
      expect(h.server.count('/auth/refresh'), 0);
      expect(await h.session.refreshToken, isNull);
      expect(h.sessionEnded, 1);
    });

    group('refresh answers that must NOT end the session', () {
      final cases = <String, FakeReply>{
        '404 from a proxy (html)': FakeReply.text(404, '<html>Not found</html>'),
        '408 json envelope': FakeReply.json(408, err('TIMEOUT', 'Timeout')),
        '502 html': FakeReply.text(502, '<html>Bad gateway</html>'),
        '403 non-JSON': FakeReply.text(403, 'Forbidden'),
        '401 JSON without our envelope': FakeReply.json(401, {'msg': 'no'}),
        '422 html': FakeReply.text(422, '<html>x</html>'),
      };
      cases.forEach((name, reply) {
        test(name, () async {
          final h = harness((o) {
            if (o.path == '/auth/refresh') return reply;
            return FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'));
          });
          await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
          final result = await h.get('/users/me');
          await Future<void>.delayed(Duration.zero);
          expect(result, isA<Failure>());
          expect(await h.session.refreshToken, 'R1');
          expect(await h.session.accessToken, 'A1');
          expect(h.sessionEnded, 0);
        });
      });
    });

    test('UNAUTHORIZED for a token that was replaced meanwhile retries with '
        'the current one and keeps the new session', () async {
      final h = harness((o) {
        if (o.headers['Authorization'] == 'Bearer OLD') {
          return FakeReply.json(
            401,
            err('UNAUTHORIZED', 'Authentication required'),
            delay: const Duration(milliseconds: 80),
          );
        }
        return FakeReply.json(200, ok({'who': 'new'}));
      });
      await h.session.saveTokens(accessToken: 'OLD', refreshToken: 'R-old');
      final late = h.get('/users/me');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // A new login lands while the old request is still in flight.
      await h.session.saveTokens(accessToken: 'NEW', refreshToken: 'R-new');

      final result = await late;
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Success>());
      expect(h.server.count('/users/me'), 2);
      expect(await h.session.accessToken, 'NEW');
      expect(await h.session.refreshToken, 'R-new');
      expect(h.sessionEnded, 0);
    });

    test('a replaced token that is also refused ends the session once',
        () async {
      final h = harness(
        (_) => FakeReply.json(
          401,
          err('UNAUTHORIZED', 'Authentication required'),
          delay: const Duration(milliseconds: 60),
        ),
      );
      await h.session.saveTokens(accessToken: 'OLD', refreshToken: 'R');
      final late = h.get('/users/me');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await h.session.saveTokens(accessToken: 'NEW', refreshToken: 'R2');
      await late;
      await Future<void>.delayed(Duration.zero);
      // The retry carried the _retried flag, so it is answered without a
      // second retry; the interceptor sees current == sent and ends it.
      expect(h.server.count('/users/me'), 2);
      expect(h.sessionEnded, 1);
    });

    test('401 without a token (signed out) changes nothing', () async {
      final h = harness(
        (_) =>
            FakeReply.json(401, err('UNAUTHORIZED', 'Authentication required')),
      );
      final result = await h.get('/users/me');
      expect(result, isA<Failure>());
      expect(h.sessionEnded, 0);
    });

    test('a wrong OTP (public call) never touches the session', () async {
      final h = harness(
        (_) => FakeReply.json(401, err('INVALID_OTP', 'Wrong code')),
      );
      await h.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
      final result = await h.http.post<Object?>(
        '/auth/otp/verify',
        body: {'code': '000000'},
        parse: (d) => d,
        authenticated: false,
      );
      expect(result, isA<Failure>());
      expect(await h.session.refreshToken, 'R1');
      expect(h.sessionEnded, 0);
    });
  });

  group('payments and bookings are never repeated', () {
    test('a failed POST /payments/initiate is sent once', () async {
      final h = harness((_) => FakeReply.fail(connectionError()));
      await h.http.post<Object?>(
        '/payments/initiate',
        body: {'requestId': 'r', 'method': 'cash'},
        parse: (d) => d,
      );
      expect(h.server.count('/payments/initiate'), 1);
    });
  });

  group('session store', () {
    test('device id is a UUID v4, made once and kept', () async {
      final storage = FakeSecureStorage();
      final first = await SessionStore(storage).deviceId;
      final second = await SessionStore(storage).deviceId;
      expect(first, second);
      expect(
        first,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        )),
      );
    });

    test('clear keeps the device id', () async {
      final storage = FakeSecureStorage();
      final session = SessionStore(storage);
      final id = await session.deviceId;
      await session.saveTokens(accessToken: 'a', refreshToken: 'r');
      await session.clear();
      expect(await session.refreshToken, isNull);
      expect(await SessionStore(storage).deviceId, id);
    });

    test('tokens survive a restart', () async {
      final storage = FakeSecureStorage();
      await SessionStore(storage)
          .saveTokens(accessToken: 'a', refreshToken: 'r');
      final again = SessionStore(storage);
      expect(await again.accessToken, 'a');
      expect(await again.hasSession, isTrue);
    });
  });
}
