import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:injectable/injectable.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/api/user/current_user.dart';
import 'package:tut_care/api/user/user_repository.dart';
import 'package:tut_care/core/app_info/app_info.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/router/launch_destination.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'global_intent.dart';
import 'global_state.dart';

@injectable
class GlobalCubit extends Cubit<GlobalState> {
  GlobalCubit(
    this._session,
    this._sharedPreferencesHelper,
    this._config,
    this._users,
    this._appInfo,
    this._userData,
    this._profile,
  ) : super(GlobalInitial()) {
    // When the session ends, whatever was kept about that person goes too.
    _sessionEnded = _session.onSessionEnded.listen((_) {
      _userData.clear();
    });
  }

  final SessionStore _session;
  final SharedPreferencesHelper _sharedPreferencesHelper;
  final ConfigRepository _config;
  final UserRepository _users;
  final AppInfo _appInfo;
  final LocalUserData _userData;
  final ProfileStore _profile;
  late final StreamSubscription<void> _sessionEnded;

  /// The longest `GET /users/me` is waited for in total.
  @visibleForTesting
  static Duration sessionCheckTimeout = const Duration(seconds: 6);

  /// With a session and a known client role, Home opens after this long at
  /// most; the check then finishes in the background.
  @visibleForTesting
  static Duration fastOpenTimeout = const Duration(seconds: 2);

  String? redirectedScreen;
  Object? redirectedArguments;
  late bool isArLanguage;
  late int languageSelectedIndex;

  /// True when `minAppVersion` is above the installed version: the app shows
  /// the update screen and nothing else.
  bool updateRequired = false;

  Future<void> doIntent({required GlobalIntent intent}) async {
    switch (intent) {
      case GlobalInitializationIntent():
        await _onInit();
      case ChangeLanguageIntent():
        await _changedLanguageIndex(index: intent.index);
    }
  }

  Future<void> _onInit() async {
    _getSelectedLanguage();
    // The pre-API build kept a token under another key: remove it.
    await _session.purgeLegacyToken();
    // Cached config first (local, instant); the network refresh runs on its
    // own and never holds the launch back.
    _config.restoreCache();
    await _checkMinimumVersion();
    unawaited(_refreshConfig());
    final destination = updateRequired
        ? LaunchDestination.updateRequired
        : await _restoreSession();
    redirectedScreen = destination.route;
    redirectedArguments = destination.arguments;
    FlutterNativeSplash.remove();
    emit(LoadedRedirectedScreen());
  }

  /// "Try again" on the offline screen: the launch check, run again with the
  /// full wait. Returns where to go; the offline screen if still unreachable.
  Future<LaunchDestination> retryLaunch() async {
    await _config.load();
    await _checkMinimumVersion();
    if (updateRequired) return LaunchDestination.updateRequired;
    return _restoreSession(allowFastOpen: false);
  }

  void _getSelectedLanguage() {
    isArLanguage = _sharedPreferencesHelper.getBool(
      key: ConstKeys.isArLanguage,
    );
    languageSelectedIndex = isArLanguage ? 1 : 0;
  }

  Future<void> _refreshConfig() async {
    final wasRequired = updateRequired;
    await _config.load();
    if (isClosed) return;
    await _checkMinimumVersion();
    if (isClosed) return;
    emit(ConfigLoadedState());
    if (updateRequired && !wasRequired) {
      emit(LateRedirectState(LaunchDestination.updateRequired));
    }
  }

  Future<void> _checkMinimumVersion() async {
    final config = _config.current;
    if (config == null) return;
    updateRequired = config.isUpdateRequired(
      currentVersion: await _appInfo.version(),
      platform: _appInfo.platform,
    );
  }

  /// Decides where a launch goes. A stored session is checked with
  /// `GET /users/me`; only a clear refusal from the server sends the user to
  /// Welcome. No network, a timeout or a server error keep the session.
  Future<LaunchDestination> _restoreSession({
    bool allowFastOpen = true,
  }) async {
    if (!await _session.hasSession) return LaunchDestination.welcome;

    final check = _checkSession();
    final knownClient = _lastKnownRole() == UserRole.seeker;
    if (!allowFastOpen || !knownClient) return check;

    try {
      return await check.timeout(fastOpenTimeout);
    } on TimeoutException {
      // Open from what we know; the check goes on and corrects us if the
      // server says something else.
      final opened = _fromLastKnownRole();
      unawaited(
        check.then((destination) {
          final refused = destination == LaunchDestination.welcome;
          // A refused session is already sent to Welcome by the session
          // listener.
          if (!refused && destination != opened && !isClosed) {
            emit(LateRedirectState(destination));
          }
        }),
      );
      return opened;
    }
  }

  Future<LaunchDestination> _checkSession() async {
    final cancel = CancelToken();
    final Result<dynamic> result;
    try {
      result =
          await _users.me(cancelToken: cancel).timeout(sessionCheckTimeout);
    } on TimeoutException {
      cancel.cancel('session check timeout');
      return _fromLastKnownRole();
    }

    switch (result) {
      case Success(:final data):
        final user = data.data as CurrentUser;
        await _remember(user);
        return LaunchDestination.forUser(user, hasLocalName: _hasLocalName);
      case Failure(:final responseException):
        // The refresh or a refused token already cleared the session.
        if (!await _session.hasSession) return LaunchDestination.welcome;
        if (responseException.error?.kind == ApiErrorKind.forbidden) {
          return LaunchDestination.unavailable(AccountIssue.unknown);
        }
        return _fromLastKnownRole();
    }
  }

  Future<void> _remember(CurrentUser user) async {
    await _sharedPreferencesHelper.saveString(
      key: ConstKeys.lastRole,
      value: user.role.wire,
    );
    await _sharedPreferencesHelper.saveString(
      key: ConstKeys.lastUserId,
      value: user.id,
    );
    if (user.name != null) {
      await _profile.saveAccount(name: user.name, phone: user.phone);
    }
  }

  bool get _hasLocalName => _profile.name != null || _userData.nameSkipped;

  UserRole? _lastKnownRole() {
    final known = _sharedPreferencesHelper.getString(key: ConstKeys.lastRole);
    return known.isEmpty ? null : UserRole.parse(known);
  }

  /// What the app can say without the server: the last role it saw.
  LaunchDestination _fromLastKnownRole() {
    final role = _lastKnownRole();
    if (role == null) return LaunchDestination.offline;
    if (role != UserRole.seeker) {
      return LaunchDestination.unavailable(AccountIssue.unsupportedRole);
    }
    return _hasLocalName
        ? LaunchDestination.home
        : const LaunchDestination(RouteNames.yourName);
  }

  Future<void> _changedLanguageIndex({required int index}) async {
    if (languageSelectedIndex != index && index == 0) {
      languageSelectedIndex = index;
      await _sharedPreferencesHelper.saveBool(
        key: ConstKeys.isArLanguage,
        value: false,
      );
      isArLanguage = false;
      emit(ChangeLanguageIndexState());
    } else if (languageSelectedIndex != index && index == 1) {
      languageSelectedIndex = index;
      await _sharedPreferencesHelper.saveBool(
        key: ConstKeys.isArLanguage,
        value: true,
      );
      isArLanguage = true;
      emit(ChangeLanguageIndexState());
    }
  }

  @override
  Future<void> close() async {
    await _sessionEnded.cancel();
    return super.close();
  }
}
