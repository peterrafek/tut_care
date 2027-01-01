/// Where the API lives. The URL is never written in Dart: it comes from
/// `--dart-define=API_BASE_URL=https://host/api/v1`.
abstract final class ApiConfig {
  static const String _fromEnvironment = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// True when the app was started with an API_BASE_URL.
  static bool get isConfigured => _fromEnvironment.trim().isNotEmpty;

  static String get baseUrl => normalizeBaseUrl(_fromEnvironment);

  /// Trims spaces and trailing slashes. Every request path starts with `/`,
  /// so `https://host/api/v1` + `/config` is `https://host/api/v1/config`:
  /// nothing is lost and no `//` appears.
  static String normalizeBaseUrl(String value) {
    var url = value.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
