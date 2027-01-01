import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_repository.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/api_module.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/api/user/user_repository.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';

import 'fake_http.dart';

/// The sign-in services wired to a fake server (never the real API).
class AuthFixture {
  AuthFixture._(
    this.server,
    this.storage,
    this.session,
    this.preferences,
    this.profile,
    this.userData,
    this.config,
    this.auth,
    this.users,
  );

  final FakeServer server;
  final FakeSecureStorage storage;
  final SessionStore session;
  final SharedPreferencesHelper preferences;
  final ProfileStore profile;
  final LocalUserData userData;
  final ConfigRepository config;
  final AuthRepository auth;
  final UserRepository users;

  int sessionEnded = 0;

  static Future<AuthFixture> create(
    FakeReply Function(RequestOptions options) handler, {
    Map<String, Object> saved = const {},
    CachedFiles? files,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    final preferences = SharedPreferencesHelper(
      await SharedPreferences.getInstance(),
    );
    final server = FakeServer(handler);
    final storage = FakeSecureStorage();
    final session = SessionStore(storage);
    final api = ApiHttp(
      buildApiDio(
        session: session,
        baseUrl: 'https://example.test/api/v1',
        adapter: server,
      ),
    );
    final profile = ProfileStore(preferences);
    final userData = LocalUserData(preferences, profile, files);
    final fixture = AuthFixture._(
      server,
      storage,
      session,
      preferences,
      profile,
      userData,
      ConfigRepository(api, preferences),
      AuthRepository(api, session, userData, profile),
      UserRepository(api),
    );
    final sub = session.onSessionEnded.listen((_) => fixture.sessionEnded++);
    addTearDown(sub.cancel);
    return fixture;
  }

  /// Requests the server saw for [path].
  List<RequestOptions> requests(String path) =>
      server.requests.where((r) => r.path == path).toList();
}
