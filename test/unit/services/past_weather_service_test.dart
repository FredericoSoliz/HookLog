import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/http_json.dart';
import 'package:hooklog/data/services/past_weather_service.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../helpers/weather_fixtures.dart';
import 'weather_service_test.mocks.dart';

/// Decodes a fixture string into a JSON map.
Map<String, dynamic> decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  final now = DateTime.utc(2026, 12, 2, 12);
  final caughtAt = DateTime.utc(2026, 11, 28, 10, 40);

  group('pastDaysFor', () {
    test('counts the days back to the catch, including today', () {
      expect(PastWeatherService.pastDaysFor(caughtAt, now), 5);
      expect(
        PastWeatherService.pastDaysFor(
          now.subtract(const Duration(hours: 2)),
          now,
        ),
        1,
      );
    });

    test('never goes beyond the oldest day Open-Meteo returns', () {
      expect(
        PastWeatherService.pastDaysFor(
          now.subtract(const Duration(days: 200)),
          now,
        ),
        PastWeatherService.maxPastDays,
      );
    });
  });

  group('addresses', () {
    test('ask for hourly weather of past days in GMT', () {
      final uri = PastWeatherService.forecastUri(41.05, -8.65, 5);
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.queryParameters['past_days'], '5');
      expect(uri.queryParameters['hourly'], contains('surface_pressure'));
      expect(uri.queryParameters.containsKey('timezone'), isFalse);
    });

    test('ask for hourly sea data of past days', () {
      final uri = PastWeatherService.marineUri(41.05, -8.65, 5);
      expect(uri.host, 'marine-api.open-meteo.com');
      expect(uri.queryParameters['past_days'], '5');
      expect(uri.queryParameters['hourly'], contains('wave_height'));
    });
  });

  group('snapshotFromHourly', () {
    test('takes the values of the closest hour', () {
      final snapshot = snapshotFromHourly(
        forecastJson: decode(pastForecastJson),
        marineJson: decode(pastMarineJson),
        time: caughtAt,
      );

      expect(snapshot.temperatureC, 16.3);
      expect(snapshot.windDirectionDeg, 177);
      expect(snapshot.waveHeightM, 2.44);
      expect(snapshot.waterTemperatureC, 15.7);
    });

    test('leaves the sea empty without sea data', () {
      final snapshot = snapshotFromHourly(
        forecastJson: decode(pastForecastJson),
        time: caughtAt,
      );

      expect(snapshot.waveHeightM, isNull);
      expect(snapshot.pressureHpa, 1020.7);
    });

    test('throws when no hour is close to the catch', () {
      expect(
        () => snapshotFromHourly(
          forecastJson: decode(pastForecastJson),
          time: DateTime.utc(2026, 11, 20),
        ),
        throwsA(isA<WeatherException>()),
      );
    });

    test('throws when fields are missing', () {
      expect(
        () => snapshotFromHourly(forecastJson: {}, time: caughtAt),
        throwsA(isA<WeatherException>()),
      );
    });
  });

  group('fetchSnapshot', () {
    late MockClient client;
    late PastWeatherService service;

    setUp(() {
      client = MockClient();
      service = PastWeatherService(client: client);
    });

    test('downloads weather and sea data of the catch hour', () async {
      when(client.get(PastWeatherService.forecastUri(41.05, -8.65, 5)))
          .thenAnswer((_) async => http.Response(pastForecastJson, 200));
      when(client.get(PastWeatherService.marineUri(41.05, -8.65, 5)))
          .thenAnswer((_) async => http.Response(pastMarineJson, 200));

      final snapshot = await service.fetchSnapshot(
        41.05,
        -8.65,
        caughtAt,
        now: now,
      );

      expect(snapshot.temperatureC, 16.3);
      expect(snapshot.waveHeightM, 2.44);
    });

    test('still returns the weather when the sea data fails', () async {
      when(client.get(PastWeatherService.forecastUri(41.05, -8.65, 5)))
          .thenAnswer((_) async => http.Response(pastForecastJson, 200));
      when(client.get(PastWeatherService.marineUri(41.05, -8.65, 5)))
          .thenAnswer((_) async => http.Response('', 500));

      final snapshot = await service.fetchSnapshot(
        41.05,
        -8.65,
        caughtAt,
        now: now,
      );

      expect(snapshot.temperatureC, 16.3);
      expect(snapshot.waveHeightM, isNull);
    });

    test('throws when there is no connection', () {
      when(client.get(any)).thenThrow(http.ClientException('offline'));

      expect(
        service.fetchSnapshot(41.05, -8.65, caughtAt, now: now),
        throwsA(isA<WeatherException>()),
      );
    });
  });
}
