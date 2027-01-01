import 'package:dio/dio.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/api_module.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/api/user/user_repository.dart';
import 'package:tut_care/core/app_info/app_info.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';

import 'fake_http.dart';

/// An [AppInfo] with a fixed version.
class FakeAppInfo extends AppInfo {
  FakeAppInfo([this.fixedVersion = '1.0.0', this.fixedPlatform = 'android']);

  final String? fixedVersion;
  final String fixedPlatform;

  @override
  String get platform => fixedPlatform;

  @override
  Future<String?> version() async => fixedVersion;
}

/// A [GlobalCubit] wired to the fake server only (never the real API).
class GlobalFixture {
  GlobalFixture(
    SharedPreferencesHelper preferences, {
    FakeReply Function(RequestOptions options)? handler,
    AppInfo? appInfo,
  })  : server = FakeServer(
          handler ?? (_) => FakeReply.fail(connectionError()),
        ),
        storage = FakeSecureStorage() {
    session = SessionStore(storage);
    final dio = buildApiDio(
      session: session,
      baseUrl: 'https://example.test/api/v1',
      adapter: server,
    );
    final http = ApiHttp(dio);
    profile = ProfileStore(preferences);
    userData = LocalUserData(preferences, profile);
    config = ConfigRepository(http, preferences);
    cubit = GlobalCubit(
      session,
      preferences,
      config,
      UserRepository(http),
      appInfo ?? FakeAppInfo(),
      userData,
      profile,
    );
  }

  final FakeServer server;
  final FakeSecureStorage storage;
  late final SessionStore session;
  late final ConfigRepository config;
  late final ProfileStore profile;
  late final LocalUserData userData;
  late final GlobalCubit cubit;
}
