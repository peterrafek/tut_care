import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

import 'location_service.dart';

/// [LocationService] backed by `geolocator` (permission and GPS) and
/// `geocoding` (reverse geocoding).
@LazySingleton(as: LocationService)
class GeolocatorLocationService implements LocationService {
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<LocationPermissionResult> requestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.deniedForever =>
        LocationPermissionResult.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationPermissionResult.denied,
      _ => LocationPermissionResult.granted,
    };
  }

  @override
  Future<LocationResult> currentLocation({required String languageCode}) async {
    final permission = await requestPermission();
    switch (permission) {
      case LocationPermissionResult.denied:
        return const LocationFailed(LocationFailure.permissionDenied);
      case LocationPermissionResult.deniedForever:
        return const LocationFailed(LocationFailure.permissionDeniedForever);
      case LocationPermissionResult.granted:
        break;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationFailed(LocationFailure.serviceDisabled);
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _timeout,
        ),
      );
    } catch (_) {
      return const LocationFailed(LocationFailure.error);
    }

    final List<geocoding.Placemark> placemarks;
    try {
      await geocoding.setLocaleIdentifier(languageCode);
      placemarks = await geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
    } catch (_) {
      return const LocationFailed(LocationFailure.addressNotFound);
    }
    if (placemarks.isEmpty) {
      return const LocationFailed(LocationFailure.addressNotFound);
    }

    final placemark = placemarks.first;
    final address = _join([
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
    ]);
    if (address.isEmpty) {
      return const LocationFailed(LocationFailure.addressNotFound);
    }
    final area = _join([
      placemark.subLocality ?? placemark.locality,
      placemark.administrativeArea,
    ]);
    return LocationSuccess(
      ResolvedLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        area: area.isEmpty ? null : area,
      ),
    );
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  /// Joins the non-empty parts with ", ", dropping repeats
  /// (a city is often also its own administrative area).
  static String _join(List<String?> parts) {
    final seen = <String>{};
    return parts
        .map((part) => part?.trim() ?? '')
        .where((part) => part.isNotEmpty && seen.add(part))
        .join(', ');
  }
}
