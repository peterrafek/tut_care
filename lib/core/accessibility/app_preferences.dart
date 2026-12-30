import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Settings → Appearance options ("Same as phone", "Light", "Dark").
enum AppThemePreference { system, light, dark }

/// User preferences that change how every screen looks and behaves.
///
/// Maps to Figma: Size Control (C10 Home / Live), S03 Accessibility and
/// S05 Appearance. They're saved locally now; syncing them to the account
/// comes later with the backend.
@immutable
class AppPreferences extends Equatable {
  const AppPreferences({
    this.themePreference = AppThemePreference.system,
    this.uiScale = defaultUiScale,
    this.followSystemTextSize = true,
    this.highContrast = false,
    this.boldText = false,
    this.reduceMotion = false,
    this.readScreensAloud = true,
    this.processingSound = true,
    this.vibrationFeedback = true,
  });

  /// Size Control: − / + by 10% between 80% and 200%; Reset = 100%.
  static const double minUiScale = 0.8;
  static const double maxUiScale = 2.0;
  static const double uiScaleStep = 0.1;
  static const double defaultUiScale = 1.0;

  final AppThemePreference themePreference;

  /// "Text & button size" — 1.0 = 100%.
  final double uiScale;

  /// S03 "Use phone's text size — Follows system setting".
  final bool followSystemTextSize;

  /// S03 "High contrast — Stronger colours and borders".
  final bool highContrast;

  /// S03 "Bold text".
  final bool boldText;

  /// S03 "Reduce motion — No animations".
  final bool reduceMotion;

  /// S03 Feedback "Read screens aloud — Voice guidance".
  final bool readScreensAloud;

  /// S03 Feedback "Processing sound — Plays while AI is working".
  final bool processingSound;

  /// S03 Feedback "Vibration feedback".
  final bool vibrationFeedback;

  ThemeMode get themeMode => switch (themePreference) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };

  /// Whole percent shown in the Size Control, e.g. 130.
  int get uiScalePercent => (uiScale * 100).round();

  bool get canIncreaseUiScale => uiScale < maxUiScale - 0.001;
  bool get canDecreaseUiScale => uiScale > minUiScale + 0.001;

  /// "Reset" is hidden at 100%.
  bool get isDefaultUiScale => (uiScale - defaultUiScale).abs() < 0.001;

  AppPreferences copyWith({
    AppThemePreference? themePreference,
    double? uiScale,
    bool? followSystemTextSize,
    bool? highContrast,
    bool? boldText,
    bool? reduceMotion,
    bool? readScreensAloud,
    bool? processingSound,
    bool? vibrationFeedback,
  }) {
    return AppPreferences(
      themePreference: themePreference ?? this.themePreference,
      uiScale: uiScale ?? this.uiScale,
      followSystemTextSize: followSystemTextSize ?? this.followSystemTextSize,
      highContrast: highContrast ?? this.highContrast,
      boldText: boldText ?? this.boldText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      readScreensAloud: readScreensAloud ?? this.readScreensAloud,
      processingSound: processingSound ?? this.processingSound,
      vibrationFeedback: vibrationFeedback ?? this.vibrationFeedback,
    );
  }

  @override
  List<Object?> get props => [
    themePreference,
    uiScale,
    followSystemTextSize,
    highContrast,
    boldText,
    reduceMotion,
    readScreensAloud,
    processingSound,
    vibrationFeedback,
  ];
}
