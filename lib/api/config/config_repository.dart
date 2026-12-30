import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/cache/shared_preferences_helper.dart';
import '../../core/constans/const_key.dart';
import '../../core/l10n/app_language.dart';
import '../client/api_http.dart';
import '../client/api_result.dart';
import 'app_config.dart';

/// Loads `GET /config` and keeps the last good answer on the device.
///
/// It never blocks the app: [load] is bounded by a short timeout, and when
/// the call fails (offline, timeout, server error) the cached copy is used.
/// With no cache either, [current] stays null: there are no default prices or
/// payment methods.
@lazySingleton
class ConfigRepository {
  ConfigRepository(this._http, this._preferences);

  final ApiHttp _http;
  final SharedPreferencesHelper _preferences;

  AppConfig? _current;

  /// The newest config known: fresh, else cached, else null.
  AppConfig? get current => _current;

  /// True when [current] came from the device and not from this launch.
  bool fromCache = false;

  /// Reads the saved config, if any. Local and fast.
  AppConfig? restoreCache() {
    final saved = _preferences.getString(key: ConstKeys.cachedConfig);
    if (saved.isEmpty) return null;
    try {
      final config = AppConfig.fromJson(jsonDecode(saved));
      _current ??= config;
      fromCache = true;
      return config;
    } on Object {
      return null; // A damaged cache is ignored, not an error.
    }
  }

  /// Fetches the config. Returns the fresh one, else the cached one, else
  /// null. Never throws.
  Future<AppConfig?> load({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final cancel = CancelToken();
    try {
      final result = await _http
          .get<AppConfig>(
            '/config',
            parse: AppConfig.fromJson,
            authenticated: false,
            cancelToken: cancel,
          )
          .timeout(timeout);
      switch (result) {
        case Success(:final data):
          _current = data.data;
          fromCache = false;
          await _preferences.saveString(
            key: ConstKeys.cachedConfig,
            value: jsonEncode(data.data.toJson()),
          );
        case Failure():
          restoreCache();
      }
    } on TimeoutException {
      cancel.cancel('config timeout');
      restoreCache();
    }
    return _current;
  }

  /// Languages to offer: in the server's list AND fully shipped in the app.
  List<AppLanguage> get offeredLanguages =>
      AppLanguage.offered(_current?.supportedLanguages);
}
