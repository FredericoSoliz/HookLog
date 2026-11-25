import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/weather_forecast.dart';

/// Error thrown when the weather forecast cannot be obtained.
class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Gets weather forecasts from the Open-Meteo API.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _host = 'api.open-meteo.com';
  static const String _path = '/v1/forecast';
  static const Duration timeout = Duration(seconds: 10);

  /// Builds the request address for the given coordinates.
  static Uri forecastUri(double latitude, double longitude) {
    return Uri.https(_host, _path, {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'timezone': 'auto',
      'forecast_days': '7',
      'current':
          'temperature_2m,apparent_temperature,weather_code,wind_speed_10m,'
          'wind_direction_10m,wind_gusts_10m,surface_pressure,precipitation',
      'hourly': 'temperature_2m,weather_code,wind_speed_10m,precipitation_probability',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,'
          'precipitation_probability_max',
    });
  }

  /// Downloads the forecast and returns the decoded JSON response.
  Future<Map<String, dynamic>> fetchForecastJson(
    double latitude,
    double longitude,
  ) async {
    final http.Response response;
    try {
      response = await _client
          .get(forecastUri(latitude, longitude))
          .timeout(timeout);
    } on TimeoutException {
      throw const WeatherException('The weather service took too long.');
    } on http.ClientException {
      throw const WeatherException('No internet connection.');
    }

    if (response.statusCode != 200) {
      throw WeatherException(
        'The weather service failed (${response.statusCode}).',
      );
    }
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const WeatherException('Unexpected weather data.');
    }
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
