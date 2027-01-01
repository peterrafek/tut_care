import '../../core/version/app_version.dart';

/// `GET /config`, read leniently: the live server leaves out `_id`,
/// `termsContent` and `freeAiDailyLimit`, so everything that can be missing
/// is nullable or empty. Nothing here is invented: a value the server did not
/// send stays null.
class AppConfig {
  const AppConfig({
    this.supportedLanguages = const [],
    this.paymentMethods = const [],
    this.proPrice,
    this.termsVersion,
    this.minAppVersion = const {},
    this.freeAiDailyLimit,
  });

  /// Language codes the server supports (the app may ship fewer).
  final List<String> supportedLanguages;

  /// Payment methods the server accepts, e.g. `cash`.
  final List<String> paymentMethods;

  /// Pro price in whole EGP, or null when not sent.
  final int? proPrice;
  final String? termsVersion;

  /// Minimum app version per platform (`android`, `ios`).
  final Map<String, String> minAppVersion;

  /// Null when the server does not send it: show no number then, and rely on
  /// the 429 `AI_LIMIT_REACHED` answer.
  final int? freeAiDailyLimit;

  factory AppConfig.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    List<String> strings(Object? value) => value is List
        ? [
            for (final v in value)
              if (v is String) v
          ]
        : const [];
    int? whole(Object? value) => value is num ? value.round() : null;
    final min = map['minAppVersion'];
    return AppConfig(
      supportedLanguages: strings(map['supportedLanguages']),
      paymentMethods: strings(map['paymentMethods']),
      proPrice: whole(map['proPrice']),
      termsVersion:
          map['termsVersion'] is String ? map['termsVersion'] as String : null,
      minAppVersion: min is Map
          ? {
              for (final e in min.entries)
                if (e.key is String && e.value is String)
                  e.key as String: e.value as String,
            }
          : const {},
      freeAiDailyLimit: whole(map['freeAiDailyLimit']),
    );
  }

  Map<String, Object?> toJson() => {
        'supportedLanguages': supportedLanguages,
        'paymentMethods': paymentMethods,
        if (proPrice != null) 'proPrice': proPrice,
        if (termsVersion != null) 'termsVersion': termsVersion,
        'minAppVersion': minAppVersion,
        if (freeAiDailyLimit != null) 'freeAiDailyLimit': freeAiDailyLimit,
      };

  /// True when [currentVersion] is older than the minimum for [platform].
  /// A missing or unreadable version never counts as "too old".
  bool isUpdateRequired({
    required String? currentVersion,
    required String platform,
  }) =>
      AppVersion.isBelowMinimum(
        current: currentVersion,
        minimum: minAppVersion[platform],
      );
}
