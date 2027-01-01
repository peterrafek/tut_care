sealed class CameraAccessIntent {}

/// "Allow camera": shows the phone's own dialog.
class AskForCameraIntent extends CameraAccessIntent {}

/// "Open phone settings".
class OpenSettingsIntent extends CameraAccessIntent {}

/// The app is back on screen, perhaps from Settings.
class AppShownIntent extends CameraAccessIntent {}
