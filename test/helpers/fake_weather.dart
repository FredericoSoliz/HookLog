import 'dart:convert';

import 'package:hooklog/data/repositories/weather_cache.dart';
import 'package:hooklog/data/services/marine_service.dart';
import 'package:hooklog/data/services/past_weather_service.dart';
import 'package:hooklog/data/services/weather_service.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/models/weather_snapshot.dart';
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

/// Past weather service that answers with the sample past hour when online.
class FakePastWeatherService extends PastWeatherService {
  FakePastWeatherService(this.network);

  final FakeNetwork network;
  final List<DateTime> requestedTimes = [];

  @override
  Future<WeatherSnapshot> fetchSnapshot(
    double latitude,
    double longitude,
    DateTime time, {
    DateTime? now,
  }) async {
    requestedTimes.add(time);
    if (!network.online) {
      throw const WeatherException('No internet connection.');
    }
    return snapshotFromHourly(
      forecastJson: jsonDecode(pastForecastJson) as Map<String, dynamic>,
      marineJson: jsonDecode(pastMarineJson) as Map<String, dynamic>,
      time: DateTime.utc(2026, 11, 28, 11),
    );
  }
}

/// Creates a weather provider backed by the fake services and an empty cache.
Future<WeatherProvider> createFakeWeatherProvider(FakeNetwork network) async {
  return WeatherProvider(
    weatherService: FakeWeatherService(network),
    marineService: FakeMarineService(network),
    cache: WeatherCache(await SharedPreferences.getInstance()),
    pastWeatherService: FakePastWeatherService(network),
  );
}

/// Spot on the coast used by the weather tests.
final Spot aguda = Spot(
  id: 1,
  name: 'Aguda Beach',
  type: SpotType.beach,
  latitude: 41.15,
  longitude: -8.68,
  createdAt: DateTime.utc(2026, 11, 16),
);

/// Builds a cache entry for the spot fetched [age] ago.
Map<String, Object> cachedWeather(Duration age) {
  return {
    WeatherCache.keyFor(aguda.latitude, aguda.longitude): jsonEncode({
      'fetched_at': DateTime.now().subtract(age).toUtc().toIso8601String(),
      'forecast': jsonDecode(forecastJson),
      'marine': jsonDecode(marineJson),
    }),
  };
}
