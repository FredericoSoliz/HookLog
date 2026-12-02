import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error thrown when weather or sea data cannot be obtained.
class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sends a GET request and returns the JSON body, or throws a WeatherException.
Future<Map<String, dynamic>> getJson(
  http.Client client,
  Uri uri, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final http.Response response;
  try {
    response = await client.get(uri).timeout(timeout);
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
