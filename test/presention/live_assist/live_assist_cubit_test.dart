import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/camera/live_camera.dart';
import 'package:tut_care/core/live_assist/live_assistant.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/presention/live_assist/views_model/live_assist_cubit.dart';
import 'package:tut_care/presention/live_assist/views_model/live_assist_intent.dart';
import 'package:tut_care/presention/live_assist/views_model/live_assist_state.dart';

import '../../helpers/fake_services.dart';

void main() {
  late FakeLiveCamera camera;
  late FakeScreenAwake screen;
  late FakePermissionStatusService permissions;
  late LiveAssistCubit cubit;

  LiveAssistCubit build([
    LiveAssistant assistant = const UnavailableLiveAssistant(),
  ]) =>
      LiveAssistCubit(camera, assistant, permissions, screen);

  setUp(() {
    camera = FakeLiveCamera();
    screen = FakeScreenAwake();
    permissions = FakePermissionStatusService();
    cubit = build();
  });

  tearDown(() => cubit.close());

  Future<void> send(LiveAssistIntent intent) => cubit.doIntent(intent: intent);

  group('Session', () {
    test('starting, then live', () async {
      camera.hold = Completer();
      final started = send(StartLiveIntent());
      expect(cubit.state.status, LiveStatus.starting);
      expect(cubit.state.cameraOpen, isFalse);
      camera.hold!.complete();
      await started;
      expect(cubit.state.status, LiveStatus.live);
      expect(cubit.state.cameraOpen, isTrue);
    });

    test('paused freezes the picture, resumed frees it', () async {
      await send(StartLiveIntent());
      await send(TogglePauseIntent());
      expect(cubit.state.status, LiveStatus.paused);
      expect(camera.isFrozen, isTrue);
      expect(camera.isOpen, isTrue);
      await send(TogglePauseIntent());
      expect(cubit.state.status, LiveStatus.live);
      expect(camera.isFrozen, isFalse);
    });

    test('resuming while it still freezes does not leave it frozen', () async {
      await send(StartLiveIntent());
      camera.holdPause = Completer();
      final pausing = send(TogglePauseIntent());
      await send(TogglePauseIntent());
      camera.holdPause!.complete();
      await pausing;
      expect(cubit.state.status, LiveStatus.live);
      expect(camera.isFrozen, isFalse);
    });

    test('Pause does nothing while starting', () async {
      camera.hold = Completer();
      final started = send(StartLiveIntent());
      await send(TogglePauseIntent());
      expect(cubit.state.status, LiveStatus.starting);
      camera.hold!.complete();
      await started;
    });

    test('ended closes the camera and the torch, once', () async {
      await send(StartLiveIntent());
      await send(ToggleTorchIntent());
      await send(EndLiveIntent());
      expect(cubit.state.status, LiveStatus.ended);
      expect(cubit.state.torchOn, isFalse);
      expect(camera.isOpen, isFalse);
      expect(camera.torchOn, isFalse);
      await send(EndLiveIntent());
      expect(camera.log.where((l) => l == 'stop'), hasLength(1));
    });

    test('ending while the camera opens closes it when it has', () async {
      camera.hold = Completer();
      final started = send(StartLiveIntent());
      final ended = send(EndLiveIntent());
      expect(cubit.state.status, LiveStatus.ended);
      camera.hold!.complete();
      await Future.wait([started, ended]);
      expect(camera.isOpen, isFalse);
      expect(cubit.state.status, LiveStatus.ended);
    });

    test('closing the screen closes the camera', () async {
      await send(StartLiveIntent());
      await cubit.close();
      expect(camera.isOpen, isFalse);
    });

    test('a refused camera is an error', () async {
      camera.failure = const CameraPermissionDenied();
      await send(StartLiveIntent());
      expect(cubit.state.status, LiveStatus.error);
      expect(cubit.state.error, LiveError.cameraDenied);
      expect(cubit.state.cameraOpen, isFalse);
      expect(camera.log, ['start']);
    });

    test('a camera that will not open is an error', () async {
      camera.failure = const CameraUnavailable('busy');
      await send(StartLiveIntent());
      expect(cubit.state.error, LiveError.cameraUnavailable);
    });

    test('refusing after leaving is not an error', () async {
      camera
        ..hold = Completer()
        ..failure = const CameraPermissionDenied();
      final started = send(StartLiveIntent());
      final ended = send(EndLiveIntent());
      camera.hold!.complete();
      await Future.wait([started, ended]);
      expect(cubit.state.status, LiveStatus.ended);
    });
  });

  group('Trying again', () {
    test('opens a camera that did not open', () async {
      camera.failure = const CameraUnavailable('busy');
      await send(StartLiveIntent());
      await send(RetryCameraIntent());
      expect(cubit.state.error, LiveError.cameraUnavailable);
      expect(camera.log, ['start', 'start']);
      camera.failure = null;
      await send(RetryCameraIntent());
      expect(cubit.state.status, LiveStatus.live);
      expect(cubit.state.error, isNull);
      expect(camera.isOpen, isTrue);
    });

    test('does nothing to a camera that works, or was refused', () async {
      await send(StartLiveIntent());
      await send(RetryCameraIntent());
      expect(camera.log, ['start']);
      await cubit.close();
      camera = FakeLiveCamera()..failure = const CameraPermissionDenied();
      cubit = build();
      await send(StartLiveIntent());
      await send(RetryCameraIntent());
      expect(camera.log, ['start']);
      expect(cubit.state.error, LiveError.cameraDenied);
    });
  });

  group('The screen stays on', () {
    test('while live, not while paused or after the end', () async {
      camera.hold = Completer();
      final started = send(StartLiveIntent());
      expect(screen.log, isEmpty, reason: 'still opening');
      camera.hold!.complete();
      await started;
      expect(screen.log, [true]);
      await send(ToggleTorchIntent());
      await send(AskIntent(languageCode: 'en'));
      expect(screen.log, [true]);
      await send(TogglePauseIntent());
      expect(screen.log, [true, false]);
      await send(TogglePauseIntent());
      expect(screen.log, [true, false, true]);
      await send(EndLiveIntent());
      expect(screen.log, [true, false, true, false]);
    });

    test('not in the background', () async {
      await send(StartLiveIntent());
      await send(AppHiddenIntent());
      expect(screen.isOn, isFalse);
      await send(AppShownIntent());
      expect(screen.isOn, isTrue);
    });

    test('not when paused before going to the background', () async {
      await send(StartLiveIntent());
      await send(TogglePauseIntent());
      await send(AppHiddenIntent());
      await send(AppShownIntent());
      expect(screen.isOn, isFalse);
    });

    test('not without a camera, or once the screen has closed', () async {
      camera.failure = const CameraUnavailable('busy');
      await send(StartLiveIntent());
      expect(screen.log, isEmpty);
      camera.failure = null;
      await send(RetryCameraIntent());
      expect(screen.isOn, isTrue);
      await cubit.close();
      expect(screen.isOn, isFalse);
    });
  });

  group('Torch', () {
    test('on, then off', () async {
      await send(StartLiveIntent());
      expect(cubit.state.hasTorch, isTrue);
      await send(ToggleTorchIntent());
      expect(cubit.state.torchOn, isTrue);
      expect(camera.torchOn, isTrue);
      await send(ToggleTorchIntent());
      expect(cubit.state.torchOn, isFalse);
      expect(camera.torchOn, isFalse);
    });

    test('without one, nothing is asked of it', () async {
      camera.hasTorch = false;
      await send(StartLiveIntent());
      await send(ToggleTorchIntent());
      expect(cubit.state.hasTorch, isFalse);
      expect(camera.log, ['start']);
    });

    test('stays off when it fails', () async {
      camera.torchFails = true;
      await send(StartLiveIntent());
      await send(ToggleTorchIntent());
      expect(cubit.state.torchOn, isFalse);
    });
  });

  group('Background', () {
    test('releases the camera and torch, and restores the camera', () async {
      await send(StartLiveIntent());
      await send(ToggleTorchIntent());
      await send(AppHiddenIntent());
      expect(camera.isOpen, isFalse);
      expect(camera.torchOn, isFalse);
      expect(cubit.state.cameraOpen, isFalse);
      expect(cubit.state.torchOn, isFalse);
      expect(cubit.state.status, LiveStatus.live);
      await send(AppShownIntent());
      expect(camera.isOpen, isTrue);
      expect(camera.torchOn, isFalse);
      expect(cubit.state.cameraOpen, isTrue);
    });

    test('a paused session comes back paused', () async {
      await send(StartLiveIntent());
      await send(TogglePauseIntent());
      await send(AppHiddenIntent());
      await send(AppShownIntent());
      expect(cubit.state.status, LiveStatus.paused);
      expect(camera.isOpen, isTrue);
      expect(camera.isFrozen, isTrue);
    });

    test('hidden while the camera opens: it does not stay open', () async {
      camera.hold = Completer();
      final started = send(StartLiveIntent());
      final hidden = send(AppHiddenIntent());
      camera.hold!.complete();
      await Future.wait([started, hidden]);
      expect(camera.isOpen, isFalse);
      expect(cubit.state.status, LiveStatus.starting);
      await send(AppShownIntent());
      expect(cubit.state.status, LiveStatus.live);
    });

    test('hidden and shown quickly ends with one open camera', () async {
      await send(StartLiveIntent());
      await Future.wait([send(AppHiddenIntent()), send(AppShownIntent())]);
      expect(camera.isOpen, isTrue);
      expect(cubit.state.cameraOpen, isTrue);
    });

    test('without the permission it never opens the camera', () async {
      permissions.camera = CameraAccess.canAsk;
      await send(StartLiveIntent());
      expect(cubit.state.error, LiveError.cameraDenied);
      expect(camera.log, isEmpty);
      expect(permissions.askCalls, 0);
    });

    test('the permission removed during a session: the message', () async {
      await send(StartLiveIntent());
      await send(AppHiddenIntent());
      permissions.camera = CameraAccess.refused;
      await send(AppShownIntent());
      expect(cubit.state.error, LiveError.cameraDenied);
      expect(camera.log, ['start', 'stop']);
      expect(permissions.askCalls, 0);
    });

    test('the permission dialog going away does not ask again', () async {
      camera.failure = const CameraPermissionDenied();
      await send(StartLiveIntent());
      await send(AppShownIntent());
      expect(camera.log, ['start']);
    });

    test('back from Settings: starts only when it was allowed there', () async {
      camera.failure = const CameraPermissionDenied();
      permissions.states[AppPermission.camera] = AppPermissionState.notAllowed;
      await send(StartLiveIntent());
      await send(OpenSettingsIntent());
      expect(permissions.openSettingsCalls, 1);
      await send(AppHiddenIntent());
      await send(AppShownIntent());
      expect(cubit.state.status, LiveStatus.error);
      expect(camera.log, isEmpty, reason: 'opening it would ask');

      permissions.states[AppPermission.camera] = AppPermissionState.allowed;
      camera.failure = null;
      await send(AppHiddenIntent());
      await send(AppShownIntent());
      expect(cubit.state.status, LiveStatus.live);
    });

    test('an ended session does not come back', () async {
      await send(StartLiveIntent());
      await send(EndLiveIntent());
      await send(AppHiddenIntent());
      await send(AppShownIntent());
      expect(camera.isOpen, isFalse);
    });
  });

  group('Ask', () {
    test('without an AI: says so each time', () async {
      await send(StartLiveIntent());
      await send(AskIntent(languageCode: 'en'));
      await send(AskIntent(languageCode: 'en'));
      expect(cubit.state.askRefusals, 2);
      expect(cubit.state.status, LiveStatus.live);
    });

    test('with an AI: passes the question on, in the app language', () async {
      final assistant = FakeLiveAssistant();
      await cubit.close();
      cubit = build(assistant);
      await send(AskIntent(languageCode: 'ar'));
      expect(assistant.asked, isEmpty, reason: 'not live yet');
      await send(StartLiveIntent());
      await send(AskIntent(languageCode: 'ar'));
      expect(assistant.asked, ['ar']);
      expect(cubit.state.askRefusals, 0);
    });
  });

  test('the assistant there is now has no AI and refuses to be asked', () {
    const assistant = UnavailableLiveAssistant();
    expect(assistant.isAvailable, isFalse);
    expect(() => assistant.ask(languageCode: 'en'), throwsUnsupportedError);
  });
}
