import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Whether the back camera has a torch (DeviceLiveCamera), and the torch
    // without the camera (DeviceTorch).
    let torch = FlutterMethodChannel(
      name: "tut_care/torch",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    torch.setMethodCallHandler { call, result in
      let camera = AVCaptureDevice.default(
        .builtInWideAngleCamera, for: .video, position: .back)
      switch call.method {
      case "isAvailable":
        result(camera?.hasTorch ?? false)
      case "set":
        guard let camera = camera, camera.hasTorch,
          (try? camera.lockForConfiguration()) != nil
        else {
          result(false)
          return
        }
        camera.torchMode = call.arguments as? Bool == true ? .on : .off
        camera.unlockForConfiguration()
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // Whether the screen may turn off on its own (DeviceScreenAwake).
    let screen = FlutterMethodChannel(
      name: "tut_care/screen",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    screen.setMethodCallHandler { call, result in
      guard call.method == "keepOn" else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    }
  }
}
