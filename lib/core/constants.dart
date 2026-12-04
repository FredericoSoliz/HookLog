import 'package:latlong2/latlong.dart';

/// App-wide constant values.
class AppConstants {
  AppConstants._();

  static const String appName = 'HookLog';
  static const String appVersion = '1.0.0';
  static const String packageId = 'io.github.fredericosoliz.hooklog';
}

/// Settings of the OpenStreetMap map.
class MapConstants {
  MapConstants._();

  static const String tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String attribution = 'OpenStreetMap contributors';

  static const LatLng defaultCenter = LatLng(41.15, -8.68);
  static const double defaultZoom = 11;
  static const double minZoom = 3;
  static const double maxZoom = 18;
  static const double userZoom = 14;
}
