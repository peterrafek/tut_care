import 'package:flutter/foundation.dart';

/// The switch for the pretend store: its payment sheet, its card form and
/// [DebugBillingService].
///
/// They stand in for Google Play's own screens on a debug build, so the whole
/// flow can be tried on an emulator. They must never open in a release build:
/// each of them checks [isAvailable] first.
abstract final class DemoStore {
  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  static bool get isAvailable => !kReleaseMode && !simulateRelease;

  /// Throws in a release build.
  static void ensureAvailable() {
    if (!isAvailable) {
      throw UnsupportedError('The pretend store is for debug builds only.');
    }
  }
}
