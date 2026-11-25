import 'package:latlong2/latlong.dart';

const Distance _distance = Distance();

/// Returns the distance in metres between two points on the map.
double distanceInMeters(LatLng from, LatLng to) => _distance.distance(from, to);

/// Formats a distance as metres below 1 km and as kilometres above.
String formatDistance(double meters) {
  if (meters.round() < 1000) return '${meters.round()} m';
  final kilometers = meters / 1000;
  if (kilometers < 10) return '${kilometers.toStringAsFixed(1)} km';
  return '${kilometers.round()} km';
}
