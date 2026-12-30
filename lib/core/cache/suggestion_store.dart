import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import 'shared_preferences_helper.dart';

/// Suggestions sent from Help & support, kept on the device (oldest first)
/// until they can go to a support API.
@lazySingleton
class SuggestionStore {
  SuggestionStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  List<String> get all =>
      _preferences.getStringList(key: ConstKeys.helpSuggestions);

  /// Keeps [text] without surrounding spaces; blank text is ignored.
  Future<void> add(String text) async {
    final value = text.trim();
    if (value.isEmpty) return;
    await _preferences.saveStringList(
      key: ConstKeys.helpSuggestions,
      value: [...all, value],
    );
  }
}
