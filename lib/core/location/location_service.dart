/// Why the user's location can't be used.
enum LocationFailure {
  /// Location services (GPS) are switched off on the device.
  serviceDisabled,

  /// The permission was refused; it can be asked for again.
  permissionDenied,

  /// The permission was refused for good; only the settings can grant it.
  permissionDeniedForever,

  /// A position was found but no address exists for it.
  addressNotFound,

  /// Any other error (timeout, no signal, …).
  error,
}

/// The outcome of asking for the location permission.
enum LocationPermissionResult { granted, denied, deniedForever }

/// The user's position and its readable address.
class ResolvedLocation {
  const ResolvedLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.area,
  });

  final double latitude;
  final double longitude;

  /// Full readable address, e.g. "Mesaha St, Dokki, Giza".
  final String address;

  /// Short neighbourhood name, e.g. "Dokki, Giza".
  final String? area;
}

sealed class LocationResult {
  const LocationResult();
}

final class LocationSuccess extends LocationResult {
  const LocationSuccess(this.location);

  final ResolvedLocation location;
}

final class LocationFailed extends LocationResult {
  const LocationFailed(this.failure);

  final LocationFailure failure;
}

/// GPS, the location permission and reverse geocoding, behind an interface so
/// screens can be tested without a device. The real implementation is
/// `GeolocatorLocationService`.
abstract interface class LocationService {
  /// Checks the location permission and asks for it when it can be asked.
  /// This is the flow behind C08 · Location permission.
  Future<LocationPermissionResult> requestPermission();

  /// Gets the current position and its address in [languageCode]
  /// (`en` / `ar`), asking for the permission first when needed.
  Future<LocationResult> currentLocation({required String languageCode});

  /// Opens the app's system settings, where the permission can be granted.
  Future<void> openAppSettings();

  /// Opens the system's location (GPS) settings.
  Future<void> openLocationSettings();
}
