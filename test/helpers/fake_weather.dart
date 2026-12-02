import 'dart:convert';

import 'package:hooklog/data/repositories/weather_cache.dart';
import 'package:hooklog/data/services/marine_service.dart';
import 'package:hooklog/data/services/weather_service.dart';
import 'package:hooklog/providers/weather_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'weather_fixtures.dart';

/// Shared switch that makes the fake weather services fail or answer.
class FakeNetwork {
  bool online = false;
  bool seaAvailable = true;
}

/// Weather service that answers with the sample forecast when online.
class FakeWeatherService extends WeatherService {
  FakeWeatherService(this.network);

  final FakeNetwork network;

  @override
  Future<Map<String, dynamic>> fetchForecastJson(
    double latitude,
    double longitude,
  ) async {
    if (!network.online) {
      throw const WeatherException('No internet connection.');
    }
    return jsonDecode(forecastJson) as Map<String, dynamic>;
  }
}

/// Marine service that answers with the sample sea data when online.
class FakeMarineService extends MarineService {
  FakeMarineService(this.network);

  final FakeNetwork network;

  @override
  Future<Map<String, dynamic>> fetchMarineJson(
    double latitude,
    double longitude,
  ) async {
    if (!network.online) {
      throw const WeatherException('No internet connection.');
    }
    final json = network.seaAvailable ? marineJson : inlandMarineJson;
    return jsonDecode(json) as Map<String, dynamic>;
  }
}

/// Creates a weather provider backed by the fake services and an empty cache.
Future<WeatherProvider> createFakeWeatherProvider(FakeNetwork network) async {
  return WeatherProvider(
    weatherService: FakeWeatherService(network),
    marineService: FakeMarineService(network),
    cache: WeatherCache(await SharedPreferences.getInstance()),
  );
}
