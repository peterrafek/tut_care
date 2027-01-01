abstract final class ConstKeys {
  // API session (secure storage)
  static const String accessToken = "api_access_token";
  static const String refreshToken = "api_refresh_token";
  static const String deviceId = "api_device_id";
  // Last good GET /config (not secret) and the signed-in account's role, so
  // the app can open offline. The role is dropped when the session ends.
  static const String cachedConfig = "api_cached_config";
  static const String lastRole = "api_last_role";
  // Who the local data belongs to, and whether they skipped "Your name".
  static const String lastUserId = "api_last_user_id";
  static const String nameSkipped = "api_name_skipped";
  // Which version of the terms the person accepted, and when (UTC)
  static const String termsAcceptedVersion = "termsAcceptedVersion";
  static const String termsAcceptedAt = "termsAcceptedAt";
  static const String isArLanguage = "isArLanguage";
  static const String email = "email";
  static const String password = "password";
  static const String completed = "completed";
  static const String canceled = "canceled";
  static const String firstRequestSent = "firstRequestSent";

  // App preferences (appearance & accessibility)
  static const String themePreference = "themePreference";
  static const String uiScale = "uiScale";
  static const String ignoreSystemTextSize = "ignoreSystemTextSize";
  static const String highContrast = "highContrast";
  static const String boldText = "boldText";
  static const String reduceMotion = "reduceMotion";
  // Feedback (stored inverted, so a missing key means "on")
  static const String readScreensAloudOff = "readScreensAloudOff";
  static const String processingSoundOff = "processingSoundOff";
  static const String vibrationFeedbackOff = "vibrationFeedbackOff";

  // Client profile, kept on the device until the account API exists
  static const String profileName = "profileName";
  static const String profilePhone = "profilePhone";
  static const String profileArea = "profileArea";
  static const String profilePhoto = "profilePhoto";

  // Notification settings ("…Off" keys are stored inverted: missing = on)
  static const String notifyOffersOff = "notifyOffersOff";
  static const String notifyBookingUpdatesOff = "notifyBookingUpdatesOff";
  static const String notifyRemindersOff = "notifyRemindersOff";
  static const String notifyNews = "notifyNews";
  static const String notifySoundOff = "notifySoundOff";
  static const String notifyVibrationOff = "notifyVibrationOff";

  // Suggestions sent from Help & support, kept until a support API exists
  static const String helpSuggestions = "helpSuggestions";

  // AI Settings ("…Off" and "…Short" are stored inverted: missing = default)
  static const String aiAssistant = "aiAssistant";
  static const String aiSpeakingSpeed = "aiSpeakingSpeed";
  static const String aiShortAnswers = "aiShortAnswers";
  static const String aiReadAloudOff = "aiReadAloudOff";
}
