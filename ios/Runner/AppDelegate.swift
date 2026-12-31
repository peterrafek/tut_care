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

    // Whether the back camera has a torch (DeviceLiveCamera).
    let torch = FlutterMethodChannel(
      name: "tut_care/torch",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    torch.setMethodCallHandler { call, result in
      guard call.method == "isAvailable" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let camera = AVCaptureDevice.default(
        .builtInWideAngleCamera, for: .video, position: .back)
      result(camera?.hasTorch ?? false)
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
