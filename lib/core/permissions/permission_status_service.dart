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

/// Whether the app can use the camera, and if not, what is left to do.
enum CameraAccess {
  allowed,

  /// Not asked yet, or refused once: the phone can still show its dialog.
  canAsk,

  /// Refused, and the phone won't ask again: only its Settings can change it.
  refused;

  static CameraAccess of(ph.PermissionStatus status) => switch (status) {
        ph.PermissionStatus.granted ||
        ph.PermissionStatus.limited ||
        ph.PermissionStatus.provisional =>
          allowed,
        ph.PermissionStatus.denied => canAsk,
        ph.PermissionStatus.permanentlyDenied ||
        ph.PermissionStatus.restricted =>
          refused,
      };
}

/// Reads permission states, asks for the camera and opens the app's page in
/// phone Settings, behind an interface so screens can be tested without the
/// plugin.
abstract interface class PermissionStatusService {
  Future<AppPermissionState> status(AppPermission permission);

  /// Looks, without asking.
  Future<CameraAccess> cameraAccess();

  /// Shows the phone's own dialog, if it still can, and returns the answer.
  Future<CameraAccess> askForCamera();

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
  Future<CameraAccess> cameraAccess() async =>
      CameraAccess.of(await ph.Permission.camera.status);

  @override
  Future<CameraAccess> askForCamera() async =>
      CameraAccess.of(await ph.Permission.camera.request());

  @override
  Future<void> openSettings() => ph.openAppSettings();

  static bool _granted(ph.PermissionStatus s) =>
      s.isGranted || s.isLimited || s.isProvisional;

  static AppPermissionState _state(ph.PermissionStatus s) =>
      _granted(s) ? AppPermissionState.allowed : AppPermissionState.notAllowed;
}
