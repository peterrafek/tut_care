import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version and platform, for the minimum-version check.
@lazySingleton
class AppInfo {
  /// The platform key used in `minAppVersion`.
  String get platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  /// The installed app's ID, e.g. `com.example.app`. Known once [version] was
  /// read, which every launch does first.
  String? get appId => _appId;
  String? _appId;

  /// E.g. `1.0.0`, or null when it cannot be read (then nobody is blocked).
  Future<String?> version() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _appId = info.packageName;
      return info.version;
    } on Object {
      return null;
    }
  }
}
