import 'package:http/http.dart' as http;

import '../../models/marine_conditions.dart';
import 'http_json.dart';

/// Gets sea conditions from the Open-Meteo Marine API.
class MarineService {
  MarineService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Builds the request address for the given coordinates.
  static Uri marineUri(double latitude, double longitude) {
    return Uri.https('marine-api.open-meteo.com', '/v1/marine', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'timezone': 'auto',
      'current':
          'wave_height,wave_period,wave_direction,sea_surface_temperature',
    });
  }

  /// Downloads the sea conditions and returns the decoded JSON response.
  Future<Map<String, dynamic>> fetchMarineJson(
    double latitude,
    double longitude,
  ) {
    return getJson(_client, marineUri(latitude, longitude));
  }

  /// Downloads and parses the sea conditions for the given coordinates.
  Future<MarineConditions> fetchMarine(
    double latitude,
    double longitude,
  ) async {
    final json = await fetchMarineJson(latitude, longitude);
    try {
      return MarineConditions.fromJson(json);
    } on TypeError {
      throw const WeatherException('Unexpected sea data.');
    }
  }
}
