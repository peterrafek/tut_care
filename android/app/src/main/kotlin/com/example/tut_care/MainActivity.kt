package com.example.tut_care

import android.content.Context
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Whether the back camera has a torch (DeviceLiveCamera).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tut_care/torch")
            .setMethodCallHandler { call, result ->
                if (call.method == "isAvailable") {
                    result.success(backCameraHasTorch())
                } else {
                    result.notImplemented()
                }
            }
        // Whether the screen may turn off on its own (DeviceScreenAwake).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tut_care/screen")
            .setMethodCallHandler { call, result ->
                if (call.method == "keepOn") {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun backCameraHasTorch(): Boolean = try {
        val cameras = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        cameras.cameraIdList
            .map { cameras.getCameraCharacteristics(it) }
            .firstOrNull {
                it.get(CameraCharacteristics.LENS_FACING) == CameraCharacteristics.LENS_FACING_BACK
            }
            ?.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) ?: false
    } catch (e: CameraAccessException) {
        false
    }
}
