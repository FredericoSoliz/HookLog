import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Why the current location could not be obtained.
enum LocationFailure {
  serviceDisabled('Location is turned off on this device.'),
  denied('Location permission was denied.'),
  deniedForever(
    'Location permission is blocked. Enable it in the app settings.',
  ),
  unavailable('Could not find your location. Try again.');

  const LocationFailure(this.message);

  final String message;
}

/// Error thrown when the current location cannot be obtained.
class LocationException implements Exception {
  const LocationException(this.failure);

  final LocationFailure failure;

  @override
  String toString() => failure.message;
}

/// Gives access to the device location.
abstract class LocationService {
  /// Returns the current position, asking for permission if needed.
  Future<LatLng> getCurrentPosition();

  /// Opens the system settings page of the app.
  Future<void> openAppSettings();
}

/// Location service backed by the geolocator package.
class GeolocatorLocationService implements LocationService {
  static const Duration _timeout = Duration(seconds: 10);

  /// Checks the location service and permission, then reads the position.
  @override
  Future<LatLng> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationFailure.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(LocationFailure.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationFailure.deniedForever);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _timeout,
          forceLocationManager: true,
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } on TimeoutException {
      return _lastKnownPosition();
    } on LocationServiceDisabledException {
      throw const LocationException(LocationFailure.serviceDisabled);
    }
  }

  /// Returns the last position the device knows, or throws if there is none.
  Future<LatLng> _lastKnownPosition() async {
    final position = await Geolocator.getLastKnownPosition(
      forceAndroidLocationManager: true,
    );
    if (position == null) {
      throw const LocationException(LocationFailure.unavailable);
    }
    return LatLng(position.latitude, position.longitude);
  }

  /// Opens the app settings so the user can allow location access.
  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}
