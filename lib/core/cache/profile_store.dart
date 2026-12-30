import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'shared_preferences_helper.dart';

/// The client's profile as edited on C · Edit profile, kept on the device
/// until the account API exists. Screens listen to it, so Profile updates
/// as soon as Edit profile saves.
///
/// A value that was never saved is null; screens then show the design's
/// sample in the current language.
@lazySingleton
class ProfileStore extends ChangeNotifier {
  ProfileStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  String? get name => _read(ConstKeys.profileName);
  String? get phone => _read(ConstKeys.profilePhone);
  String? get area => _read(ConstKeys.profileArea);

  /// The chosen photo (a small JPEG), or null for the initials.
  Uint8List? get photo {
    final encoded = _read(ConstKeys.profilePhoto);
    return encoded == null ? null : base64Decode(encoded);
  }

  Future<void> save({
    required String name,
    required String phone,
    required String area,
    Uint8List? photo,
  }) async {
    await _preferences.saveString(key: ConstKeys.profileName, value: name);
    await _preferences.saveString(key: ConstKeys.profilePhone, value: phone);
    await _preferences.saveString(key: ConstKeys.profileArea, value: area);
    if (photo != null) {
      await _preferences.saveString(
        key: ConstKeys.profilePhoto,
        value: base64Encode(photo),
      );
    }
    notifyListeners();
  }

  /// Name and phone as the server knows them (after sign-in or saving the
  /// name). The area and photo are left alone.
  Future<void> saveAccount({String? name, String? phone}) async {
    if (name != null && name.isNotEmpty) {
      await _preferences.saveString(key: ConstKeys.profileName, value: name);
    }
    if (phone != null && phone.isNotEmpty) {
      await _preferences.saveString(key: ConstKeys.profilePhone, value: phone);
    }
    notifyListeners();
  }

  /// Forgets everything saved about the signed-in person.
  Future<void> clear() async {
    for (final key in const [
      ConstKeys.profileName,
      ConstKeys.profilePhone,
      ConstKeys.profileArea,
      ConstKeys.profilePhoto,
    ]) {
      await _preferences.removeData(key: key);
    }
    notifyListeners();
  }

  String? _read(String key) {
    final value = _preferences.getString(key: key);
    return value.isEmpty ? null : value;
  }
}
