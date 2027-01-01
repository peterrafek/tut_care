import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'cached_files.dart';
import 'profile_store.dart';
import 'shared_preferences_helper.dart';

/// Everything this device keeps about the signed-in person: saved values,
/// temporary files, and what is in memory (see [onClear]). It is emptied when the session ends, so someone else
/// signing in on the same phone never sees the previous person's name, plan,
/// requests or suggestions.
///
/// Kept on purpose: the device id (SessionStore), the app language, and the
/// accessibility, appearance, AI and notification settings, which belong to
/// the device and its owner's preferences.
@lazySingleton
class LocalUserData {
  LocalUserData(this._preferences, this._profile, [this._files]);

  final SharedPreferencesHelper _preferences;
  final ProfileStore _profile;

  /// Tests without files leave it out.
  final CachedFiles? _files;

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

  final List<void Function()> _memory = [];

  /// For a service that keeps something about the signed-in person in memory:
  /// [forget] drops it whenever the data on the device is cleared (log out, an
  /// ended session, a deleted account, or another person signing in).
  void onClear(void Function() forget) => _memory.add(forget);

  Future<void> clear() async {
    // First, and without waiting: nobody may see it from here on.
    for (final forget in _memory) {
      forget();
    }
    for (final key in _keys) {
      await _preferences.removeData(key: key);
    }
    await _profile.clear();
    try {
      await _files?.clear();
    } on Object catch (e) {
      // Signing out must not depend on the disk.
      debugPrint('Temporary files were not deleted: ${e.runtimeType}');
    }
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
