import 'package:http/http.dart' as http;

import '../../models/weather_forecast.dart';
import 'http_json.dart';

export 'http_json.dart' show WeatherException;

/// Gets weather forecasts from the Open-Meteo API.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Builds the request address for the given coordinates.
  static Uri forecastUri(double latitude, double longitude) {
    return Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'timezone': 'auto',
      'forecast_days': '7',
      'current':
          'temperature_2m,apparent_temperature,weather_code,wind_speed_10m,'
          'wind_direction_10m,wind_gusts_10m,surface_pressure,precipitation,'
          'is_day',
      'hourly':
          'temperature_2m,weather_code,wind_speed_10m,'
          'precipitation_probability,is_day',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,'
          'precipitation_probability_max',
    });
  }

  /// Downloads the forecast and returns the decoded JSON response.
  Future<Map<String, dynamic>> fetchForecastJson(
    double latitude,
    double longitude,
  ) {
    return getJson(_client, forecastUri(latitude, longitude));
  }

  /// Downloads and parses the forecast for the given coordinates.
  Future<WeatherForecast> fetchForecast(
    double latitude,
    double longitude,
  ) async {
    final json = await fetchForecastJson(latitude, longitude);
    try {
      return WeatherForecast.fromJson(json);
    } on TypeError {
      throw const WeatherException('Unexpected weather data.');
    }
  }
}
