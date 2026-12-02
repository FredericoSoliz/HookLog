import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/repositories/weather_cache.dart';
import 'package:hooklog/data/services/marine_service.dart';
import 'package:hooklog/data/services/past_weather_service.dart';
import 'package:hooklog/models/weather_snapshot.dart';
import 'package:hooklog/data/services/weather_service.dart';
import 'package:hooklog/providers/weather_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/weather_fixtures.dart';
import 'weather_provider_test.mocks.dart';

const double lat = 41.05;
const double lon = -8.65;

/// Decodes a fixture string into a JSON map.
Map<String, dynamic> decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

@GenerateMocks([WeatherService, MarineService, PastWeatherService])
void main() {
  late MockWeatherService weather;
  late MockMarineService marine;
  late MockPastWeatherService past;
  late WeatherCache cache;
  late DateTime now;
  late WeatherProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = WeatherCache(await SharedPreferences.getInstance());
    weather = MockWeatherService();
    marine = MockMarineService();
    past = MockPastWeatherService();
    now = DateTime.utc(2026, 12, 2, 10);
    provider = WeatherProvider(
      weatherService: weather,
      marineService: marine,
      cache: cache,
      pastWeatherService: past,
      now: () => now,
    );
  });

  /// Makes both services answer with the sample responses.
  void online() {
    when(weather.fetchForecastJson(any, any))
        .thenAnswer((_) async => decode(forecastJson));
    when(marine.fetchMarineJson(any, any))
        .thenAnswer((_) async => decode(marineJson));
  }

  /// Makes both services fail as if there was no connection.
  void offline() {
    when(weather.fetchForecastJson(any, any))
        .thenThrow(const WeatherException('No internet connection.'));
    when(marine.fetchMarineJson(any, any))
        .thenThrow(const WeatherException('No internet connection.'));
  }

  /// Saves a report in the cache fetched [age] ago.
  Future<void> seedCache(Duration age) {
    return cache.write(
      lat,
      lon,
      forecastJson: decode(forecastJson),
      marineJson: decode(marineJson),
      fetchedAt: now.subtract(age),
    );
  }

  test('starts with an empty state', () {
    final state = provider.stateFor(lat, lon);
    expect(state.report, isNull);
    expect(state.isLoading, isFalse);
  });

  test('downloads the report and saves it in the cache', () async {
    online();

    await provider.load(lat, lon);

    final state = provider.stateFor(lat, lon);
    expect(state.report?.forecast.current.temperatureC, 11.9);
    expect(state.report?.marine?.waveHeightM, 1.68);
    expect(state.errorMessage, isNull);
    expect(cache.read(lat, lon)?.fetchedAt, now);
  });

  test('is loading while the services have not answered', () async {
    final completer = Completer<Map<String, dynamic>>();
    when(weather.fetchForecastJson(any, any))
        .thenAnswer((_) => completer.future);
    when(marine.fetchMarineJson(any, any))
        .thenAnswer((_) async => decode(marineJson));

    final loading = provider.load(lat, lon);
    expect(provider.stateFor(lat, lon).isLoading, isTrue);

    completer.complete(decode(forecastJson));
    await loading;
    expect(provider.stateFor(lat, lon).isLoading, isFalse);
  });

  test('uses a fresh cache without calling the services', () async {
    await seedCache(const Duration(minutes: 10));

    await provider.load(lat, lon);

    expect(provider.stateFor(lat, lon).report, isNotNull);
    verifyNever(weather.fetchForecastJson(any, any));
  });

  test('refreshes a cache older than 30 minutes', () async {
    await seedCache(const Duration(hours: 2));
    online();

    await provider.load(lat, lon);

    verify(weather.fetchForecastJson(lat, lon)).called(1);
    expect(provider.stateFor(lat, lon).report?.fetchedAt, now);
  });

  test('refreshes even a fresh cache when forced', () async {
    await seedCache(const Duration(minutes: 5));
    online();

    await provider.load(lat, lon, force: true);

    verify(weather.fetchForecastJson(lat, lon)).called(1);
  });

  test('keeps the cached report and shows an error when offline', () async {
    await seedCache(const Duration(hours: 3));
    offline();

    await provider.load(lat, lon);

    final state = provider.stateFor(lat, lon);
    expect(state.report, isNotNull);
    expect(state.report?.fetchedAt, now.subtract(const Duration(hours: 3)));
    expect(state.errorMessage, 'No internet connection.');
  });

  test(
    'shows an error without a report when offline and nothing cached',
    () async {
      offline();

      await provider.load(lat, lon);

      final state = provider.stateFor(lat, lon);
      expect(state.report, isNull);
      expect(state.errorMessage, isNotNull);
    },
  );

  test('still shows the weather if only the sea data fails', () async {
    when(weather.fetchForecastJson(any, any))
        .thenAnswer((_) async => decode(forecastJson));
    when(marine.fetchMarineJson(any, any))
        .thenThrow(const WeatherException('The weather service failed (400).'));

    await provider.load(lat, lon);

    final state = provider.stateFor(lat, lon);
    expect(state.report, isNotNull);
    expect(state.report?.marine, isNull);
    expect(state.errorMessage, isNull);
  });

  test('gives a snapshot only once the weather is known', () async {
    expect(provider.snapshotFor(lat, lon), isNull);
    online();

    await provider.load(lat, lon);

    expect(provider.snapshotFor(lat, lon)?.temperatureC, 11.9);
  });

  group('snapshotAt', () {
    const pastSnapshot = WeatherSnapshot(
      temperatureC: 16,
      windSpeedKmh: 13.1,
      windDirectionDeg: 172,
      weatherCode: 3,
      pressureHpa: 1020.1,
    );

    test('uses the current weather for a catch from the last hour', () async {
      online();

      final snapshot = await provider.snapshotAt(
        lat,
        lon,
        now.subtract(const Duration(minutes: 20)),
      );

      expect(snapshot?.temperatureC, 11.9);
      verifyNever(past.fetchSnapshot(any, any, any, now: anyNamed('now')));
    });

    test('gives nothing for a recent catch when offline', () async {
      offline();

      expect(await provider.snapshotAt(lat, lon, now), isNull);
    });

    test('asks for the past weather of an older catch', () async {
      final caughtAt = now.subtract(const Duration(days: 3));
      when(past.fetchSnapshot(lat, lon, caughtAt, now: anyNamed('now')))
          .thenAnswer((_) async => pastSnapshot);

      final snapshot = await provider.snapshotAt(lat, lon, caughtAt);

      expect(snapshot?.temperatureC, 16);
      verifyNever(weather.fetchForecastJson(any, any));
    });

    test('gives nothing when the past weather fails', () async {
      when(past.fetchSnapshot(any, any, any, now: anyNamed('now')))
          .thenThrow(const WeatherException('No internet connection.'));

      final snapshot = await provider.snapshotAt(
        lat,
        lon,
        now.subtract(const Duration(days: 3)),
      );

      expect(snapshot, isNull);
    });

    test('gives nothing for a catch older than 92 days', () async {
      final snapshot = await provider.snapshotAt(
        lat,
        lon,
        now.subtract(const Duration(days: 93)),
      );

      expect(snapshot, isNull);
      verifyNever(past.fetchSnapshot(any, any, any, now: anyNamed('now')));
    });
  });
}
