sealed class ServicesCardIntent {}

/// "+ Services Card": choose a photo of the card from the gallery.
class UploadCardIntent extends ServicesCardIntent {}

/// "Or scan services Card": take a photo of the card with the camera.
class ScanCardIntent extends ServicesCardIntent {}

/// "Settings" on the camera permission message.
class OpenSettingsIntent extends ServicesCardIntent {}
