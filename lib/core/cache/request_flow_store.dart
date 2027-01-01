import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'shared_preferences_helper.dart';

/// Remembers, across app restarts, whether the user has already sent a
/// request. The first one goes through C08 · Location permission; the next
/// ones skip it.
@lazySingleton
class RequestFlowStore {
  RequestFlowStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  bool get isFirstRequest =>
      !_preferences.getBool(key: ConstKeys.firstRequestSent);

  Future<void> markRequestSent() =>
      _preferences.saveBool(key: ConstKeys.firstRequestSent, value: true);
}
