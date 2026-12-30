import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

/// The permissions Privacy & permissions lists.
enum AppPermission { location, camera, microphone, notifications }

/// How a permission is set on the phone, as the screen names it.
enum AppPermissionState {
  /// Location only while the app is in use.
  whileUsing,
  allowed,
  notAllowed,
}

/// Reads permission states and opens the app's page in phone Settings,
/// behind an interface so screens can be tested without the plugin.
abstract interface class PermissionStatusService {
  Future<AppPermissionState> status(AppPermission permission);

  /// Opens the app's page in the phone's Settings, where permissions are
  /// changed.
  Future<void> openSettings();
}

@LazySingleton(as: PermissionStatusService)
class DevicePermissionStatusService implements PermissionStatusService {
  @override
  Future<AppPermissionState> status(AppPermission permission) async {
    switch (permission) {
      case AppPermission.location:
        if (!_granted(await ph.Permission.location.status)) {
          return AppPermissionState.notAllowed;
        }
        return _granted(await ph.Permission.locationAlways.status)
            ? AppPermissionState.allowed
            : AppPermissionState.whileUsing;
      case AppPermission.camera:
        return _state(await ph.Permission.camera.status);
      case AppPermission.microphone:
        return _state(await ph.Permission.microphone.status);
      case AppPermission.notifications:
        return _state(await ph.Permission.notification.status);
    }
  }

  @override
  Future<void> openSettings() => ph.openAppSettings();

  static bool _granted(ph.PermissionStatus s) =>
      s.isGranted || s.isLimited || s.isProvisional;

  static AppPermissionState _state(ph.PermissionStatus s) =>
      _granted(s) ? AppPermissionState.allowed : AppPermissionState.notAllowed;
}
