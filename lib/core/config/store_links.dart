/// Where the app is updated from.
///
/// On Android the store page follows from the app ID, so it is there as soon
/// as the final ID replaces the `com.example` one. An App Store page has its
/// own number instead: pass `--dart-define=IOS_STORE_URL=…` to the build
/// (`ANDROID_STORE_URL` does the same for Android). Without a page the update
/// screen shows its message and no Update button.
abstract final class StoreLinks {
  static const String android = String.fromEnvironment('ANDROID_STORE_URL');
  static const String ios = String.fromEnvironment('IOS_STORE_URL');

  /// The store page of the app [appId] on [platform] (`android` or `ios`),
  /// or null while there is none.
  static Uri? forApp({required String platform, required String? appId}) {
    final given = _webAddress(platform == 'ios' ? ios : android);
    if (given != null || platform == 'ios') return given;
    if (appId == null || appId.isEmpty || appId.startsWith(_placeholder)) {
      return null;
    }
    return Uri.https('play.google.com', '/store/apps/details', {'id': appId});
  }

  /// How the app ID starts until the final one is chosen.
  static const String _placeholder = 'com.example.';

  static Uri? _webAddress(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      return null;
    }
    return uri.host.isEmpty ? null : uri;
  }
}
