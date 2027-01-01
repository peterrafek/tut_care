import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/camera_access/views_model/camera_access_cubit.dart';
import 'package:tut_care/presention/camera_access/views_model/camera_access_intent.dart';
import 'package:tut_care/presention/camera_access/views_model/camera_access_state.dart';

import '../../helpers/fake_services.dart';

void main() {
  group('The decision', () {
    test("what the phone's answer means", () {
      for (final (status, access) in const [
        (PermissionStatus.granted, CameraAccess.allowed),
        (PermissionStatus.limited, CameraAccess.allowed),
        (PermissionStatus.provisional, CameraAccess.allowed),
        // Never asked, or refused once: the phone can still ask.
        (PermissionStatus.denied, CameraAccess.canAsk),
        (PermissionStatus.permanentlyDenied, CameraAccess.refused),
        // Not allowed to change it, e.g. by parental controls.
        (PermissionStatus.restricted, CameraAccess.refused),
      ]) {
        expect(CameraAccess.of(status), access, reason: status.name);
      }
    });

    test('which screen opens', () {
      expect(liveAssistRoute(CameraAccess.allowed), RouteNames.liveAssist);
      expect(liveAssistRoute(CameraAccess.canAsk), RouteNames.cameraPermission);
      expect(liveAssistRoute(CameraAccess.refused), RouteNames.cameraOff);
    });
  });

  group('The cubit', () {
    late FakePermissionStatusService permissions;
    late CameraAccessCubit cubit;

    setUp(() {
      permissions = FakePermissionStatusService()..camera = CameraAccess.canAsk;
      cubit = CameraAccessCubit(permissions);
    });
    tearDown(() => cubit.close());

    Future<void> send(CameraAccessIntent i) => cubit.doIntent(intent: i);

    test('asks nothing by itself', () {
      expect(cubit.state, const CameraAccessState());
      expect(permissions.askCalls, 0);
    });

    for (final answer in CameraAccess.values) {
      test('passes on the answer: ${answer.name}', () async {
        permissions.answer = answer;
        await send(AskForCameraIntent());
        expect(cubit.state, CameraAccessState(access: answer));
      });
    }

    test('asks once while the dialog is open', () async {
      permissions.hold = Completer<void>();
      final first = send(AskForCameraIntent());
      expect(cubit.state.asking, isTrue);
      await send(AskForCameraIntent());
      permissions.hold!.complete();
      await first;
      expect(permissions.askCalls, 1);
      expect(cubit.state.asking, isFalse);
    });

    test('back from Settings: looks, without asking', () async {
      await send(OpenSettingsIntent());
      expect(permissions.openSettingsCalls, 1);
      permissions.camera = CameraAccess.allowed;
      await send(AppShownIntent());
      expect(cubit.state.access, CameraAccess.allowed);
      expect(permissions.askCalls, 0);
    });

    test('an answer after leaving is dropped', () async {
      permissions.hold = Completer<void>();
      final asked = send(AskForCameraIntent());
      await cubit.close();
      permissions.hold!.complete();
      await asked;
      expect(cubit.state.access, isNull);
    });
  });
}
