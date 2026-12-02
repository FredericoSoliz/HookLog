import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/weather_report.dart';

/// Keeps the last weather report of each location in shared_preferences.
class WeatherCache {
  WeatherCache(this._prefs);

  final SharedPreferences _prefs;

  /// Builds the storage key, grouping points closer than about 1 km.
  static String keyFor(double latitude, double longitude) {
    return 'weather_cache_${latitude.toStringAsFixed(2)}_'
        '${longitude.toStringAsFixed(2)}';
  }

  /// Returns the saved report for the location, or null if none is usable.
  WeatherReport? read(double latitude, double longitude) {
    final text = _prefs.getString(keyFor(latitude, longitude));
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return WeatherReport.fromJson(
        forecastJson: json['forecast'] as Map<String, dynamic>,
        marineJson: json['marine'] as Map<String, dynamic>?,
        fetchedAt: DateTime.parse(json['fetched_at'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  /// Saves the raw responses of the location together with the fetch time.
  Future<void> write(
    double latitude,
    double longitude, {
    required Map<String, dynamic> forecastJson,
    Map<String, dynamic>? marineJson,
    required DateTime fetchedAt,
  }) async {
    await _prefs.setString(
      keyFor(latitude, longitude),
      jsonEncode({
        'fetched_at': fetchedAt.toUtc().toIso8601String(),
        'forecast': forecastJson,
        'marine': marineJson,
      }),
    );
  }
}
