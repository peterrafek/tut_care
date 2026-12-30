import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/api_module.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/app_config.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/l10n/app_language.dart';

import '../../helpers/fake_http.dart';

/// What the live server returned on the day of integration (public GET).
const _live = {
  'supportedLanguages': ['en', 'ar', 'es', 'fr', 'it', 'de'],
  'paymentMethods': ['cash'],
  'proPrice': 100,
  'termsVersion': '1.0.0',
  'minAppVersion': {'android': '1.0.0', 'ios': '1.0.0'},
  'updatedAt': '2026-11-20T10:44:17.980Z',
};

Future<(ConfigRepository, FakeServer, SharedPreferencesHelper)> _make(
  FakeReply Function(RequestOptions) handler, {
  Map<String, Object> saved = const {},
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = SharedPreferencesHelper(await SharedPreferences.getInstance());
  final server = FakeServer(handler);
  final dio = buildApiDio(
    session: SessionStore(FakeSecureStorage()),
    baseUrl: 'https://example.test/api/v1',
    adapter: server,
  );
  return (ConfigRepository(ApiHttp(dio), prefs), server, prefs);
}

void main() {
  group('AppConfig parsing', () {
    test('the live answer (no _id, termsContent or freeAiDailyLimit)', () {
      final config = AppConfig.fromJson(_live);
      expect(config.paymentMethods, ['cash']);
      expect(config.proPrice, 100);
      expect(config.supportedLanguages, hasLength(6));
      expect(config.freeAiDailyLimit, isNull);
      expect(config.termsVersion, '1.0.0');
      expect(config.minAppVersion['android'], '1.0.0');
    });

    test('an empty or odd body gives empty values, not a crash', () {
      for (final body in [null, 'x', 5, <String, Object?>{}, <Object?>[]]) {
        final config = AppConfig.fromJson(body);
        expect(config.paymentMethods, isEmpty);
        expect(config.proPrice, isNull);
        expect(config.minAppVersion, isEmpty);
      }
    });

    test('wrong types are skipped; prices are whole numbers', () {
      final config = AppConfig.fromJson({
        'paymentMethods': ['cash', 5, null],
        'proPrice': 79.6,
        'minAppVersion': {'android': 3, 'ios': '2.0.0'},
        'freeAiDailyLimit': '5',
      });
      expect(config.paymentMethods, ['cash']);
      expect(config.proPrice, 80);
      expect(config.minAppVersion, {'ios': '2.0.0'});
      expect(config.freeAiDailyLimit, isNull);
    });

    test('update is required only when the installed version is older', () {
      final config = AppConfig.fromJson({
        'minAppVersion': {'android': '1.10.0', 'ios': 'garbage'},
      });
      bool needs(String v, String p) =>
          config.isUpdateRequired(currentVersion: v, platform: p);
      expect(needs('1.9.0', 'android'), isTrue);
      expect(needs('1.10.0', 'android'), isFalse);
      expect(needs('1.9.0', 'ios'), isFalse); // unreadable minimum
      expect(needs('1.9.0', 'web'), isFalse); // no minimum for it
    });

    test('it survives a save and read', () {
      final again = AppConfig.fromJson(AppConfig.fromJson(_live).toJson());
      expect(again.proPrice, 100);
      expect(again.paymentMethods, ['cash']);
      expect(again.minAppVersion, {'android': '1.0.0', 'ios': '1.0.0'});
    });
  });

  group('languages offered', () {
    test('only languages in the server list AND shipped in the app', () {
      expect(
        AppLanguage.offered(['en', 'ar', 'es', 'fr', 'it', 'de']),
        [AppLanguage.arabic, AppLanguage.english],
      );
      expect(AppLanguage.offered(['en', 'de']), [AppLanguage.english]);
    });

    test('a server list without any shipped language falls back to English',
        () {
      expect(AppLanguage.offered(['de', 'fr']), [AppLanguage.english]);
    });

    test('no server list: the shipped ones, never more', () {
      expect(AppLanguage.offered(null), AppLanguage.shipped);
      expect(AppLanguage.offered(const []), AppLanguage.shipped);
    });
  });

  group('ConfigRepository', () {
    test('loads the live-shaped answer, saves it, and calls GET /config once',
        () async {
      final (repo, server, prefs) =
          await _make((_) => FakeReply.json(200, ok(_live)));
      final config = await repo.load();
      expect(config?.proPrice, 100);
      expect(repo.fromCache, isFalse);
      expect(server.count('/config'), 1);
      expect(server.requests.single.method, 'GET');
      expect(server.requests.single.headers['Authorization'], isNull);
      expect(prefs.getString(key: 'api_cached_config'), isNotEmpty);
    });

    test('offline: the last good config is used', () async {
      final (first, _, prefs) =
          await _make((_) => FakeReply.json(200, ok(_live)));
      await first.load();
      final saved = prefs.getString(key: 'api_cached_config');

      final (repo, _, _) = await _make(
        (_) => FakeReply.fail(connectionError()),
        saved: {'api_cached_config': saved},
      );
      final config = await repo.load();
      expect(config?.paymentMethods, ['cash']);
      expect(config?.proPrice, 100);
      expect(repo.fromCache, isTrue);
    });

    test('a server error does not overwrite the cache', () async {
      final (repo, _, prefs) = await _make(
        (_) => FakeReply.json(500, err('SERVER_ERROR', 'boom')),
        saved: {
          'api_cached_config': '{"paymentMethods":["cash"],"proPrice":100}',
        },
      );
      expect((await repo.load())?.proPrice, 100);
      expect(prefs.getString(key: 'api_cached_config'),
          '{"paymentMethods":["cash"],"proPrice":100}');
    });

    test('no network and no cache: null, nothing is invented', () async {
      final (repo, _, _) =
          await _make((_) => FakeReply.fail(connectionError()));
      expect(await repo.load(), isNull);
      expect(repo.current, isNull);
      // The language list is still the shipped ones.
      expect(repo.offeredLanguages, AppLanguage.shipped);
    });

    test('a slow server is given up on after the timeout', () async {
      final (repo, _, _) = await _make(
        (_) => FakeReply.json(
          200,
          ok(_live),
          delay: const Duration(milliseconds: 400),
        ),
      );
      final watch = Stopwatch()..start();
      final config = await repo.load(timeout: const Duration(milliseconds: 50));
      expect(config, isNull);
      expect(watch.elapsedMilliseconds, lessThan(300));
    });

    test('a damaged cache is ignored', () async {
      final (repo, _, _) = await _make(
        (_) => FakeReply.fail(connectionError()),
        saved: {'api_cached_config': '{not json'},
      );
      expect(repo.restoreCache(), isNull);
      expect(await repo.load(), isNull);
    });

    test('a 200 that is not the envelope is a failure, cache kept', () async {
      final (repo, _, _) = await _make(
        (_) => FakeReply.text(200, '<html>deploying</html>'),
        saved: {'api_cached_config': '{"proPrice":100}'},
      );
      expect((await repo.load())?.proPrice, 100);
    });
  });
}
