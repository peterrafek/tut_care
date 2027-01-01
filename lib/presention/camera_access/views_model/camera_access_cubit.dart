import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/permissions/permission_status_service.dart';
import 'camera_access_intent.dart';
import 'camera_access_state.dart';

/// Getting the camera permission, before a screen that needs the camera: with
/// the phone's dialog, or in the phone's Settings once it was refused.
@injectable
class CameraAccessCubit extends Cubit<CameraAccessState> {
  CameraAccessCubit(this._permissions) : super(const CameraAccessState());

  final PermissionStatusService _permissions;

  Future<void> doIntent({required CameraAccessIntent intent}) async {
    switch (intent) {
      case AskForCameraIntent():
        // The phone takes one request at a time.
        if (state.asking) return;
        emit(const CameraAccessState(asking: true));
        _answered(await _permissions.askForCamera());
      case OpenSettingsIntent():
        await _permissions.openSettings();
      case AppShownIntent():
        _answered(await _permissions.cameraAccess());
    }
  }

  void _answered(CameraAccess access) {
    if (!isClosed) emit(CameraAccessState(access: access));
  }
}
