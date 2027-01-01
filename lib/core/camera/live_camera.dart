import 'package:flutter/widgets.dart';

/// The person did not let the app use the camera.
class CameraPermissionDenied implements Exception {
  const CameraPermissionDenied();
}

/// There is no usable back camera, or it could not be opened.
class CameraUnavailable implements Exception {
  const CameraUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'CameraUnavailable: $reason';
}

/// A live view of the back camera, behind an interface so screens can be
/// tested without one.
abstract interface class LiveCamera {
  /// Opens the back camera and returns whether it has a torch. The phone asks
  /// for the camera permission if the app doesn't have it, so check that first.
  ///
  /// Throws [CameraPermissionDenied] or [CameraUnavailable]; the camera is
  /// then closed.
  Future<bool> start();

  /// Freezes the picture, and lets it move again.
  Future<void> pause();
  Future<void> resume();

  /// Returns whether the torch is now as asked.
  Future<bool> setTorch({required bool on});

  /// Closes the camera and turns the torch off. Safe to call at any time.
  Future<void> stop();

  /// The picture, filling its box: cropped, never stretched. Only between
  /// [start] and [stop].
  Widget buildPreview();
}

/// Fills its box with [child], which is [size] large: scaled evenly until it
/// covers the box, with what sticks out cut off.
class CoverPreview extends StatelessWidget {
  const CoverPreview({super.key, required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      );
}
