import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/camera/live_camera.dart';
import '../../../../core/permissions/permission_status_service.dart';
import 'services_card_intent.dart';
import 'services_card_picker.dart';
import 'services_card_state.dart';

/// Upload your Services Card: getting a photo of the card from the gallery
/// or the camera.
@injectable
class ServicesCardCubit extends Cubit<ServicesCardState> {
  ServicesCardCubit(this._picker, this._permissions)
      : super(const ServicesCardState());

  final ServicesCardPicker _picker;
  final PermissionStatusService _permissions;

  Future<void> doIntent({required ServicesCardIntent intent}) async {
    switch (intent) {
      case UploadCardIntent():
        await _pick(_picker.upload);
      case ScanCardIntent():
        await _pick(_picker.scan);
      case OpenSettingsIntent():
        await _permissions.openSettings();
    }
  }

  Future<void> _pick(Future<Uint8List?> Function() pick) async {
    if (state.picking) return;
    emit(state.copyWith(picking: true));
    try {
      final card = await pick();
      if (isClosed) return;
      // Cancelling keeps the card chosen before, if any.
      emit(state.copyWith(card: card, picking: false));
    } on CameraPermissionDenied {
      if (isClosed) return;
      emit(
        state.copyWith(
          picking: false,
          cameraDenials: state.cameraDenials + 1,
        ),
      );
    }
  }
}
