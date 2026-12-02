import 'package:http/http.dart' as http;

import '../../models/weather_snapshot.dart';
import 'http_json.dart';

/// Gets the weather and sea conditions of a past hour from Open-Meteo.
class PastWeatherService {
  PastWeatherService({http.Client? client}) : _client = client ?? http.Client();

  /// Oldest day, counted back from today, that Open-Meteo can return.
  static const int maxPastDays = 92;

  final http.Client _client;

  /// Number of past days to ask for so that [time] is included.
  static int pastDaysFor(DateTime time, DateTime now) {
    final days = now.toUtc().difference(time.toUtc()).inHours ~/ 24 + 1;
    return days.clamp(1, maxPastDays);
  }

  /// Builds the request address for the hourly weather of past days.
  static Uri forecastUri(double latitude, double longitude, int pastDays) {
    return Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'past_days': '$pastDays',
      'forecast_days': '1',
      'hourly':
          'temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,'
          'surface_pressure',
    });
  }

  /// Builds the request address for the hourly sea data of past days.
  static Uri marineUri(double latitude, double longitude, int pastDays) {
    return Uri.https('marine-api.open-meteo.com', '/v1/marine', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'past_days': '$pastDays',
      'forecast_days': '1',
      'hourly': 'wave_height,sea_surface_temperature',
    });
  }

  /// Downloads the conditions of the hour closest to [time].
  Future<WeatherSnapshot> fetchSnapshot(
    double latitude,
    double longitude,
    DateTime time, {
    DateTime? now,
  }) async {
    final days = pastDaysFor(time, now ?? DateTime.now());
    final forecastJson = await getJson(
      _client,
      forecastUri(latitude, longitude, days),
    );
    Map<String, dynamic>? marineJson;
    try {
      marineJson = await getJson(_client, marineUri(latitude, longitude, days));
    } on WeatherException {
      marineJson = null;
    }
    return snapshotFromHourly(
      forecastJson: forecastJson,
      marineJson: marineJson,
      time: time,
    );
  }
}

/// Builds a snapshot from hourly responses for the hour closest to [time].
WeatherSnapshot snapshotFromHourly({
  required Map<String, dynamic> forecastJson,
  Map<String, dynamic>? marineJson,
  required DateTime time,
}) {
  try {
    final hours = forecastJson['hourly'] as Map<String, dynamic>;
    final index = _closestHour(hours['time'] as List, time);
    if (index == null) {
      throw const WeatherException('No weather data for that time.');
    }
    final sea = marineJson?['hourly'] as Map<String, dynamic>?;
    final seaIndex = sea == null
        ? null
        : _closestHour(sea['time'] as List, time);
    return WeatherSnapshot(
      temperatureC: (hours['temperature_2m'][index] as num).toDouble(),
      windSpeedKmh: (hours['wind_speed_10m'][index] as num).toDouble(),
      windDirectionDeg: (hours['wind_direction_10m'][index] as num).toInt(),
      weatherCode: (hours['weather_code'][index] as num).toInt(),
      pressureHpa: (hours['surface_pressure'][index] as num).toDouble(),
      waveHeightM: seaIndex == null
          ? null
          : (sea!['wave_height'][seaIndex] as num?)?.toDouble(),
      waterTemperatureC: seaIndex == null
          ? null
          : (sea!['sea_surface_temperature'][seaIndex] as num?)?.toDouble(),
    );
  } on TypeError {
    throw const WeatherException('Unexpected weather data.');
  }
}

/// Returns the index of the GMT hour closest to [time], or null if too far.
int? _closestHour(List<dynamic> times, DateTime time) {
  final target = time.toUtc();
  int? best;
  var bestGap = const Duration(hours: 1);
  for (var i = 0; i < times.length; i++) {
    final hour = DateTime.parse('${times[i]}Z');
    final gap = hour.difference(target).abs();
    if (gap <= bestGap) {
      best = i;
      bestGap = gap;
    }
  }
  return best;
}
