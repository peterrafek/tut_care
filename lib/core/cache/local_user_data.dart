import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'profile_store.dart';
import 'shared_preferences_helper.dart';

/// Everything this device keeps about the signed-in person. It is emptied
/// when the session ends, so someone else signing in on the same phone never
/// sees the previous person's name, requests or suggestions.
///
/// Kept on purpose: the device id (SessionStore), the app language, and the
/// accessibility, appearance, AI and notification settings, which belong to
/// the device and its owner's preferences.
@lazySingleton
class LocalUserData {
  LocalUserData(this._preferences, this._profile);

  final SharedPreferencesHelper _preferences;
  final ProfileStore _profile;

  static const List<String> _keys = [
    ConstKeys.lastRole,
    ConstKeys.lastUserId,
    ConstKeys.nameSkipped,
    ConstKeys.firstRequestSent,
    ConstKeys.helpSuggestions,
    ConstKeys.completed,
    ConstKeys.canceled,
    ConstKeys.termsAcceptedVersion,
    ConstKeys.termsAcceptedAt,
  ];

  Future<void> clear() async {
    for (final key in _keys) {
      await _preferences.removeData(key: key);
    }
    await _profile.clear();
  }

  /// Call after a successful sign-in: if the stored data belongs to another
  /// account (the session ended without a clean-up, e.g. the app was killed),
  /// it is removed first. Then [userId] is remembered.
  Future<void> adoptUser(String userId) async {
    final previous = _preferences.getString(key: ConstKeys.lastUserId);
    if (previous.isNotEmpty && previous != userId) await clear();
    await _preferences.saveString(key: ConstKeys.lastUserId, value: userId);
  }

  /// The role of the signed-in account, so the app can open offline.
  Future<void> rememberRole(String role) =>
      _preferences.saveString(key: ConstKeys.lastRole, value: role);

  bool get nameSkipped => _preferences.getBool(key: ConstKeys.nameSkipped);

  Future<void> markNameSkipped() =>
      _preferences.saveBool(key: ConstKeys.nameSkipped, value: true);
}
