/// Where the app is updated from. Fill these in when the app is published,
/// or pass `--dart-define=ANDROID_STORE_URL=…` / `IOS_STORE_URL=…` to a
/// build. While one is empty the update screen shows its message without an
/// Update button.
abstract final class StoreLinks {
  static const String android = String.fromEnvironment('ANDROID_STORE_URL');
  static const String ios = String.fromEnvironment('IOS_STORE_URL');

  /// The store page for [platform] (`android` or `ios`), or null when it is
  /// not set or not a web address.
  static Uri? forPlatform(String platform) {
    final text = platform == 'ios' ? ios : android;
    final uri = Uri.tryParse(text.trim());
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      return null;
    }
    return uri.host.isEmpty ? null : uri;
  }
}
