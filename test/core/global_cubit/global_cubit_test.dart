// ignore_for_file: use_null_aware_elements
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/core/global_cubit/global_intent.dart';
import 'package:tut_care/core/router/route_names.dart';

import 'package:tut_care/core/global_cubit/global_state.dart';
import 'package:tut_care/core/router/launch_destination.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/global_fixture.dart';

const _config = {
  'supportedLanguages': ['en', 'ar'],
  'paymentMethods': ['cash'],
  'proPrice': 100,
  'minAppVersion': {'android': '1.0.0', 'ios': '1.0.0'},
};

/// A signed-in client who already gave a name and a role this device knows.
const _known = <String, Object>{
  'api_last_role': 'seeker',
  'profileName': 'Sara',
};

Map<String, Object?> _me(
  String role, {
  String status = 'active',
  String? name = 'Sara',
  String? reason,
}) =>
    ok({
      '_id': 'u1',
      'phone': '+201000000000',
      'role': role,
      'status': status,
      if (name != null) 'name': name,
      if (reason != null) 'statusReason': reason,
    });

typedef Handler = FakeReply Function(RequestOptions options);

/// `/config` answers [config]; the rest goes to [rest].
Handler _server({FakeReply? config, required Handler rest}) => (o) {
      if (o.path == '/config') {
        return config ?? FakeReply.json(200, ok(_config));
      }
      return rest(o);
    };

Future<(GlobalFixture, SharedPreferencesHelper)> _make(
  Handler handler, {
  bool signedIn = true,
  Map<String, Object> saved = const {},
  FakeAppInfo? appInfo,
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = SharedPreferencesHelper(await SharedPreferences.getInstance());
  final fixture = GlobalFixture(prefs, handler: handler, appInfo: appInfo);
  if (signedIn) {
    await fixture.session.saveTokens(accessToken: 'A1', refreshToken: 'R1');
  }
  addTearDown(fixture.cubit.close);
  return (fixture, prefs);
}

Future<String?> _launch(GlobalFixture f) async {
  await f.cubit.doIntent(intent: GlobalInitializationIntent());
  return f.cubit.redirectedScreen;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('where a launch goes', () {
    test('no session: Welcome, and /users/me is not called', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker'))),
        signedIn: false,
      );
      expect(await _launch(f), RouteNames.welcome);
      expect(f.server.count('/users/me'), 0);
    });

    test('a client (seeker) opens Home and the role is remembered', () async {
      final (f, prefs) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker'))),
      );
      expect(await _launch(f), RouteNames.home);
      expect(prefs.getString(key: 'api_last_role'), 'seeker');
      expect(
          f.server.requests
              .firstWhere((r) => r.path == '/users/me')
              .headers['Authorization'],
          'Bearer A1');
    });

    for (final role in ['assistant', 'admin', 'something_new']) {
      test('role "$role" gets the unavailable message, not Home', () async {
        final (f, _) = await _make(
          _server(rest: (_) => FakeReply.json(200, _me(role))),
        );
        expect(await _launch(f), RouteNames.accountUnavailable);
        expect(await f.session.hasSession, isTrue);
      });
    }

    for (final status in ['suspended', 'deleted']) {
      test('a $status account gets the unavailable message', () async {
        final (f, _) = await _make(
          _server(
              rest: (_) => FakeReply.json(200, _me('seeker', status: status))),
        );
        expect(await _launch(f), RouteNames.accountUnavailable);
      });
    }

    test('403 on /users/me: unavailable message, session kept', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(403, err('FORBIDDEN', 'No'))),
      );
      expect(await _launch(f), RouteNames.accountUnavailable);
      expect(await f.session.hasSession, isTrue);
    });

    test('a 200 without _id or role is malformed: session kept', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, ok({'phone': 'x'}))),
        saved: _known,
      );
      expect(await _launch(f), RouteNames.home);
      expect(await f.session.hasSession, isTrue);
    });
  });

  group('offline and server errors keep the session', () {
    final failures = <String, FakeReply>{
      'no connection': FakeReply.fail(connectionError()),
      '500': FakeReply.json(500, err('SERVER_ERROR', 'boom')),
      '503 html': FakeReply.text(503, '<html>down</html>'),
      '429': FakeReply.json(429, err('RATE_LIMITED', 'slow'),
          headers: {'retry-after': '5'}),
    };
    failures.forEach((name, reply) {
      test('$name with a known client: Home, not Welcome', () async {
        final (f, _) = await _make(
          _server(rest: (_) => reply),
          saved: _known,
        );
        expect(await _launch(f), RouteNames.home);
        expect(await f.session.hasSession, isTrue);
        expect(await f.session.refreshToken, 'R1');
      });
    });

    test('offline with a remembered assistant: unavailable message', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.fail(connectionError())),
        saved: {'api_last_role': 'assistant'},
      );
      expect(await _launch(f), RouteNames.accountUnavailable);
    });

    test('offline and the role was never seen: the offline screen', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.fail(connectionError())),
      );
      expect(await _launch(f), RouteNames.offline);
      expect(await f.session.hasSession, isTrue);
    });

    test('a slow /users/me is given up on, the session kept', () async {
      final previous = GlobalCubit.sessionCheckTimeout;
      GlobalCubit.sessionCheckTimeout = const Duration(milliseconds: 50);
      addTearDown(() => GlobalCubit.sessionCheckTimeout = previous);
      final (f, _) = await _make(
        _server(
          rest: (_) => FakeReply.json(
            200,
            _me('seeker'),
            delay: const Duration(milliseconds: 400),
          ),
        ),
        saved: _known,
      );
      expect(await _launch(f), RouteNames.home);
      expect(await f.session.hasSession, isTrue);
    });
  });

  group('the server refuses the session', () {
    test('401 UNAUTHORIZED: signed out, Welcome, role forgotten', () async {
      final (f, prefs) = await _make(
        _server(
          rest: (_) => FakeReply.json(
              401, err('UNAUTHORIZED', 'Authentication required')),
        ),
        saved: _known,
      );
      expect(await _launch(f), RouteNames.welcome);
      expect(await f.session.hasSession, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString(key: 'api_last_role'), isEmpty);
    });

    test('expired token: refreshed once, then Home', () async {
      final (f, _) = await _make(
        _server(
          rest: (o) {
            if (o.path == '/auth/refresh') {
              return FakeReply.json(
                  200,
                  ok({
                    'accessToken': 'A2',
                    'refreshToken': 'R2',
                    'expiresIn': 900,
                    'isNewUser': false,
                  }));
            }
            return o.headers['Authorization'] == 'Bearer A1'
                ? FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired'))
                : FakeReply.json(200, _me('seeker'));
          },
        ),
      );
      expect(await _launch(f), RouteNames.home);
      expect(f.server.count('/auth/refresh'), 1);
      expect(await f.session.refreshToken, 'R2');
    });

    test('refresh refused: Welcome', () async {
      final (f, _) = await _make(
        _server(
          rest: (o) => o.path == '/auth/refresh'
              ? FakeReply.json(401, err('INVALID_REFRESH_TOKEN', 'No'))
              : FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired')),
        ),
      );
      expect(await _launch(f), RouteNames.welcome);
      expect(await f.session.hasSession, isFalse);
    });

    test('expired token and no network on refresh: stays signed in', () async {
      final (f, _) = await _make(
        _server(
          rest: (o) => o.path == '/auth/refresh'
              ? FakeReply.fail(connectionError())
              : FakeReply.json(401, err('TOKEN_EXPIRED', 'Expired')),
        ),
        saved: _known,
      );
      expect(await _launch(f), RouteNames.home);
      expect(await f.session.refreshToken, 'R1');
    });
  });

  group('the old token key', () {
    test('its stored value is deleted on launch', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker'))),
        signedIn: false,
      );
      f.storage.values['token_key'] = 'old-token';
      await _launch(f);
      expect(f.storage.values.containsKey('token_key'), isFalse);
    });
  });

  group('config at launch never blocks it', () {
    test('a slow /config does not delay the redirect', () async {
      // Long enough that a busy computer can't be mistaken for waiting for it.
      const delay = Duration(seconds: 3);
      final (f, _) = await _make(
        _server(
          config: FakeReply.json(200, ok(_config), delay: delay),
          rest: (_) => FakeReply.json(200, _me('seeker')),
        ),
      );
      final watch = Stopwatch()..start();
      expect(await _launch(f), RouteNames.home);
      expect(watch.elapsed, lessThan(delay));
      expect(f.config.current, isNull); // not arrived yet, not invented
      // When it does arrive it is used.
      await f.cubit.stream
          .firstWhere((s) => s.runtimeType.toString() == 'ConfigLoadedState')
          .timeout(delay * 3);
      expect(f.config.current?.proPrice, 100);
    });

    test('the cached config is available at once, offline', () async {
      final (f, _) = await _make(
        _server(
          config: FakeReply.fail(connectionError()),
          rest: (_) => FakeReply.json(200, _me('seeker')),
        ),
        saved: {
          'api_cached_config': '{"paymentMethods":["cash"],"proPrice":100}'
        },
      );
      expect(await _launch(f), RouteNames.home);
      expect(f.config.current?.proPrice, 100);
    });

    test('no config at all: launch works, nothing invented', () async {
      final (f, _) = await _make(
        _server(
          config: FakeReply.fail(connectionError()),
          rest: (_) => FakeReply.json(200, _me('seeker')),
        ),
      );
      expect(await _launch(f), RouteNames.home);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(f.config.current, isNull);
      expect(f.cubit.updateRequired, isFalse);
    });
  });

  group('minimum app version', () {
    test('an older app is flagged (1.9.0 < 1.10.0)', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker'))),
        appInfo: FakeAppInfo('1.9.0'),
        saved: {'api_cached_config': '{"minAppVersion":{"android":"1.10.0"}}'},
      );
      await _launch(f);
      expect(f.cubit.updateRequired, isTrue);
      // A hard block: the update screen, and no session check behind it.
      expect(f.cubit.redirectedScreen, RouteNames.updateRequired);
      expect(f.server.count('/users/me'), 0);
    });

    test('a newer app, or an unreadable version, is not flagged', () async {
      for (final version in ['1.10.0', '2.0.0', 'garbage']) {
        final (f, _) = await _make(
          _server(rest: (_) => FakeReply.json(200, _me('seeker'))),
          appInfo: FakeAppInfo(version),
          saved: {
            'api_cached_config': '{"minAppVersion":{"android":"1.10.0"}}'
          },
        );
        await _launch(f);
        expect(f.cubit.updateRequired, isFalse, reason: version);
      }
    });

    test('the fresh config can raise the flag after launch', () async {
      final (f, _) = await _make(
        _server(
          config: FakeReply.json(
              200,
              ok({
                'minAppVersion': {'android': '1.10.0'},
              })),
          rest: (_) => FakeReply.json(200, _me('seeker')),
        ),
        appInfo: FakeAppInfo('1.9.0'),
      );
      await _launch(f);
      for (var i = 0; i < 50 && !f.cubit.updateRequired; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(f.cubit.updateRequired, isTrue);
    });
  });

  group('who is asked for a name', () {
    test('no name on the server or this device: Your name', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker', name: null))),
      );
      expect(await _launch(f), RouteNames.yourName);
    });

    test('an empty name counts as no name', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker', name: '  '))),
      );
      expect(await _launch(f), RouteNames.yourName);
    });

    test('the server has the name: Home, and it is kept for Profile', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker', name: 'Nour'))),
      );
      expect(await _launch(f), RouteNames.home);
      expect(f.profile.name, 'Nour');
    });

    test('skipped on this device: not asked again', () async {
      final (f, _) = await _make(
        _server(rest: (_) => FakeReply.json(200, _me('seeker', name: null))),
        saved: {'api_name_skipped': true},
      );
      expect(await _launch(f), RouteNames.home);
    });
  });

  group('why an account cannot be used', () {
    Future<AccountUnavailableArgs> argsFor(FakeReply reply) async {
      final (f, _) = await _make(_server(rest: (_) => reply));
      await _launch(f);
      expect(f.cubit.redirectedScreen, RouteNames.accountUnavailable);
      return f.cubit.redirectedArguments! as AccountUnavailableArgs;
    }

    test('suspended, with the reason the server gives', () async {
      final args = await argsFor(
        FakeReply.json(
          200,
          _me('seeker', status: 'suspended', reason: 'Repeated no-shows'),
        ),
      );
      expect(args.issue, AccountIssue.suspended);
      expect(args.reason, 'Repeated no-shows');
    });

    test('suspended without a reason', () async {
      final args = await argsFor(
        FakeReply.json(200, _me('seeker', status: 'suspended')),
      );
      expect(args.issue, AccountIssue.suspended);
      expect(args.reason, isNull);
    });

    test('an assistant account: unsupported role', () async {
      final args = await argsFor(FakeReply.json(200, _me('assistant')));
      expect(args.issue, AccountIssue.unsupportedRole);
    });

    test('403 without a cause: generic', () async {
      final args = await argsFor(FakeReply.json(403, err('FORBIDDEN', 'No')));
      expect(args.issue, AccountIssue.unknown);
    });
  });

  group('fast open', () {
    test('a slow check does not hold a known client back', () async {
      final previous = GlobalCubit.fastOpenTimeout;
      GlobalCubit.fastOpenTimeout = const Duration(milliseconds: 40);
      addTearDown(() => GlobalCubit.fastOpenTimeout = previous);
      final (f, _) = await _make(
        _server(
          rest: (_) => FakeReply.json(
            200,
            _me('seeker'),
            delay: const Duration(milliseconds: 300),
          ),
        ),
        saved: _known,
      );
      final watch = Stopwatch()..start();
      expect(await _launch(f), RouteNames.home);
      expect(watch.elapsedMilliseconds, lessThan(250));
    });

    test('then the check corrects the app if the role differs', () async {
      final previous = GlobalCubit.fastOpenTimeout;
      GlobalCubit.fastOpenTimeout = const Duration(milliseconds: 40);
      addTearDown(() => GlobalCubit.fastOpenTimeout = previous);
      final (f, _) = await _make(
        _server(
          rest: (_) => FakeReply.json(
            200,
            _me('seeker', status: 'suspended'),
            delay: const Duration(milliseconds: 200),
          ),
        ),
        saved: _known,
      );
      final late = f.cubit.stream.firstWhere((s) => s is LateRedirectState);
      expect(await _launch(f), RouteNames.home);
      final state = await late.timeout(const Duration(seconds: 3));
      expect(
        (state as LateRedirectState).destination.route,
        RouteNames.accountUnavailable,
      );
    });

    test('a refused session after fast open ends in Welcome', () async {
      final previous = GlobalCubit.fastOpenTimeout;
      GlobalCubit.fastOpenTimeout = const Duration(milliseconds: 40);
      addTearDown(() => GlobalCubit.fastOpenTimeout = previous);
      final (f, _) = await _make(
        _server(
          rest: (_) => FakeReply.json(
            401,
            err('UNAUTHORIZED', 'Authentication required'),
            delay: const Duration(milliseconds: 200),
          ),
        ),
        saved: _known,
      );
      var ended = 0;
      f.session.onSessionEnded.listen((_) => ended++);
      expect(await _launch(f), RouteNames.home);
      for (var i = 0; i < 50 && ended == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(ended, 1); // the session listener opens Welcome
      expect(await f.session.hasSession, isFalse);
    });

    test('an unknown role waits for the check (no fast open)', () async {
      final (f, _) = await _make(
        _server(
          rest: (_) => FakeReply.json(
            200,
            _me('seeker'),
            delay: const Duration(milliseconds: 150),
          ),
        ),
      );
      expect(await _launch(f), RouteNames.home);
      expect(f.server.count('/users/me'), 1);
    });
  });

  group('retry from the offline screen', () {
    test('goes on when the phone is back online', () async {
      var online = false;
      final (f, _) = await _make(
        _server(
          config: FakeReply.fail(connectionError()),
          rest: (_) => online
              ? FakeReply.json(200, _me('seeker'))
              : FakeReply.fail(connectionError()),
        ),
      );
      expect(await _launch(f), RouteNames.offline);
      expect((await f.cubit.retryLaunch()).route, RouteNames.offline);
      online = true;
      expect((await f.cubit.retryLaunch()).route, RouteNames.home);
    });
  });

  group('update required', () {
    test('is flagged when a fresh config arrives after launch', () async {
      final (f, _) = await _make(
        _server(
          config: FakeReply.json(
              200,
              ok({
                'minAppVersion': {'android': '1.10.0'},
              })),
          rest: (_) => FakeReply.json(200, _me('seeker')),
        ),
        appInfo: FakeAppInfo('1.9.0'),
      );
      final late = f.cubit.stream.firstWhere((s) => s is LateRedirectState);
      await _launch(f);
      final state = await late.timeout(const Duration(seconds: 3));
      expect(
        (state as LateRedirectState).destination.route,
        RouteNames.updateRequired,
      );
    });
  });
}
