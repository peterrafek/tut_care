import 'app_preferences.dart';

sealed class AppPreferencesIntent {}

/// Settings → Appearance.
class ChangeThemePreferenceIntent extends AppPreferencesIntent {
  ChangeThemePreferenceIntent({required this.preference});
  final AppThemePreference preference;
}

/// Size Control "+" (make everything bigger).
class IncreaseUiScaleIntent extends AppPreferencesIntent {}

/// Size Control "−" (make everything smaller).
class DecreaseUiScaleIntent extends AppPreferencesIntent {}

/// Size Control "Reset" (back to 100%).
class ResetUiScaleIntent extends AppPreferencesIntent {}

/// Settings → Accessibility → Text size slider.
class ChangeUiScaleIntent extends AppPreferencesIntent {
  ChangeUiScaleIntent({required this.scale});
  final double scale;
}

class ChangeFollowSystemTextSizeIntent extends AppPreferencesIntent {
  ChangeFollowSystemTextSizeIntent({required this.value});
  final bool value;
}

class ChangeHighContrastIntent extends AppPreferencesIntent {
  ChangeHighContrastIntent({required this.value});
  final bool value;
}

class ChangeBoldTextIntent extends AppPreferencesIntent {
  ChangeBoldTextIntent({required this.value});
  final bool value;
}

class ChangeReduceMotionIntent extends AppPreferencesIntent {
  ChangeReduceMotionIntent({required this.value});
  final bool value;
}

/// Feedback → "Read screens aloud".
class ChangeReadScreensAloudIntent extends AppPreferencesIntent {
  ChangeReadScreensAloudIntent({required this.value});
  final bool value;
}

/// Feedback → "Processing sound".
class ChangeProcessingSoundIntent extends AppPreferencesIntent {
  ChangeProcessingSoundIntent({required this.value});
  final bool value;
}

/// Feedback → "Vibration feedback".
class ChangeVibrationFeedbackIntent extends AppPreferencesIntent {
  ChangeVibrationFeedbackIntent({required this.value});
  final bool value;
}
