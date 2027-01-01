import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../constans/const_key.dart';
import '../l10n/locale_keys.dart';
import 'shared_preferences_helper.dart';

/// The assistants of AI Settings, in the design's order.
enum AiAssistant {
  adel(LocaleKeys.aiSettingsAdel, LocaleKeys.aiSettingsAdelVoice),
  sherif(LocaleKeys.aiSettingsSherif, LocaleKeys.aiSettingsSherifVoice),
  hanan(
    LocaleKeys.aiSettingsHanan,
    LocaleKeys.aiSettingsHananVoice,
    female: true,
  ),
  mona(LocaleKeys.aiSettingsMona, LocaleKeys.aiSettingsMonaVoice, female: true);

  const AiAssistant(this.nameKey, this.voiceKey, {this.female = false});

  final String nameKey;
  final String voiceKey;

  /// Picks the Arabic verb form.
  final bool female;
}

/// The AI choices (assistant, speaking speed, answer length, read aloud),
/// kept on the device until they come from the account.
@lazySingleton
class AiSettingsStore extends ChangeNotifier {
  AiSettingsStore(this._preferences);

  final SharedPreferencesHelper _preferences;

  /// The design's 1.0× thumb sits a third of the way along: 0.5× to 2.0×.
  static const double minSpeed = 0.5;
  static const double maxSpeed = 2;
  static const double speedStep = 0.1;
  static const double defaultSpeed = 1;

  AiAssistant get assistant =>
      AiAssistant.values.asNameMap()[_preferences.getString(
        key: ConstKeys.aiAssistant,
      )] ??
      AiAssistant.adel;

  double get speed {
    final saved = _preferences.getDouble(key: ConstKeys.aiSpeakingSpeed);
    return saved == 0 ? defaultSpeed : saved.clamp(minSpeed, maxSpeed);
  }

  /// "1.0×".
  String get speedLabel => formatSpeed(speed);

  static String formatSpeed(double value) => '${value.toStringAsFixed(1)}×';

  bool get detailedAnswers =>
      !_preferences.getBool(key: ConstKeys.aiShortAnswers);

  bool get readAloud => !_preferences.getBool(key: ConstKeys.aiReadAloudOff);

  Future<void> setAssistant(AiAssistant value) async {
    await _preferences.saveString(
      key: ConstKeys.aiAssistant,
      value: value.name,
    );
    notifyListeners();
  }

  Future<void> setSpeed(double value) async {
    // Whole steps, so 1.2000000000000002 is saved as 1.2.
    final stepped = (value.clamp(minSpeed, maxSpeed) * 10).round() / 10;
    await _preferences.saveDouble(
      key: ConstKeys.aiSpeakingSpeed,
      value: stepped,
    );
    notifyListeners();
  }

  Future<void> setDetailedAnswers(bool value) async {
    await _preferences.saveBool(key: ConstKeys.aiShortAnswers, value: !value);
    notifyListeners();
  }

  Future<void> setReadAloud(bool value) async {
    await _preferences.saveBool(key: ConstKeys.aiReadAloudOff, value: !value);
    notifyListeners();
  }
}
