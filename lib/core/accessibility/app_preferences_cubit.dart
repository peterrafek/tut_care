import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../cache/shared_preferences_helper.dart';
import '../constans/const_key.dart';
import 'app_preferences.dart';
import 'app_preferences_intent.dart';

/// App-wide appearance & accessibility preferences.
///
/// One instance for the whole app (provided in `main.dart`), so the Size
/// Control on Home and Settings → Accessibility always show the same value.
@lazySingleton
class AppPreferencesCubit extends Cubit<AppPreferences> {
  AppPreferencesCubit(this._sharedPreferencesHelper)
    : super(_load(_sharedPreferencesHelper));

  final SharedPreferencesHelper _sharedPreferencesHelper;

  Future<void> doIntent({required AppPreferencesIntent intent}) async {
    switch (intent) {
      case ChangeThemePreferenceIntent():
        await _update(state.copyWith(themePreference: intent.preference));
      case IncreaseUiScaleIntent():
        await _setUiScale(state.uiScale + AppPreferences.uiScaleStep);
      case DecreaseUiScaleIntent():
        await _setUiScale(state.uiScale - AppPreferences.uiScaleStep);
      case ResetUiScaleIntent():
        await _setUiScale(AppPreferences.defaultUiScale);
      case ChangeUiScaleIntent():
        await _setUiScale(intent.scale);
      case ChangeFollowSystemTextSizeIntent():
        await _update(state.copyWith(followSystemTextSize: intent.value));
      case ChangeHighContrastIntent():
        await _update(state.copyWith(highContrast: intent.value));
      case ChangeBoldTextIntent():
        await _update(state.copyWith(boldText: intent.value));
      case ChangeReduceMotionIntent():
        await _update(state.copyWith(reduceMotion: intent.value));
      case ChangeReadScreensAloudIntent():
        await _update(state.copyWith(readScreensAloud: intent.value));
      case ChangeProcessingSoundIntent():
        await _update(state.copyWith(processingSound: intent.value));
      case ChangeVibrationFeedbackIntent():
        await _update(state.copyWith(vibrationFeedback: intent.value));
    }
  }

  Future<void> _setUiScale(double value) async {
    // Round to one decimal so repeated ±10% steps never drift (1.2999…).
    final rounded = (value * 10).round() / 10;
    final clamped = rounded.clamp(
      AppPreferences.minUiScale,
      AppPreferences.maxUiScale,
    );
    await _update(state.copyWith(uiScale: clamped));
  }

  Future<void> _update(AppPreferences next) async {
    if (next == state) return;
    emit(next);
    await _save(next);
  }

  Future<void> _save(AppPreferences p) async {
    final helper = _sharedPreferencesHelper;
    await helper.saveString(
      key: ConstKeys.themePreference,
      value: p.themePreference.name,
    );
    await helper.saveDouble(key: ConstKeys.uiScale, value: p.uiScale);
    await helper.saveBool(
      key: ConstKeys.ignoreSystemTextSize,
      value: !p.followSystemTextSize,
    );
    await helper.saveBool(key: ConstKeys.highContrast, value: p.highContrast);
    await helper.saveBool(key: ConstKeys.boldText, value: p.boldText);
    await helper.saveBool(key: ConstKeys.reduceMotion, value: p.reduceMotion);
    await helper.saveBool(
      key: ConstKeys.readScreensAloudOff,
      value: !p.readScreensAloud,
    );
    await helper.saveBool(
      key: ConstKeys.processingSoundOff,
      value: !p.processingSound,
    );
    await helper.saveBool(
      key: ConstKeys.vibrationFeedbackOff,
      value: !p.vibrationFeedback,
    );
  }

  static AppPreferences _load(SharedPreferencesHelper helper) {
    final storedTheme = helper.getString(key: ConstKeys.themePreference);
    final storedScale = helper.getDouble(key: ConstKeys.uiScale);
    return AppPreferences(
      themePreference: AppThemePreference.values.firstWhere(
        (value) => value.name == storedTheme,
        orElse: () => AppThemePreference.system,
      ),
      // 0.0 means "never saved".
      uiScale: storedScale == 0
          ? AppPreferences.defaultUiScale
          : storedScale.clamp(
              AppPreferences.minUiScale,
              AppPreferences.maxUiScale,
            ),
      // Stored inverted so the default (key missing → false) means "follow".
      followSystemTextSize: !helper.getBool(
        key: ConstKeys.ignoreSystemTextSize,
      ),
      highContrast: helper.getBool(key: ConstKeys.highContrast),
      boldText: helper.getBool(key: ConstKeys.boldText),
      reduceMotion: helper.getBool(key: ConstKeys.reduceMotion),
      readScreensAloud: !helper.getBool(key: ConstKeys.readScreensAloudOff),
      processingSound: !helper.getBool(key: ConstKeys.processingSoundOff),
      vibrationFeedback: !helper.getBool(key: ConstKeys.vibrationFeedbackOff),
    );
  }
}
