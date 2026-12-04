import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/weather_service.dart';
import 'package:hooklog/models/weather_forecast.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/weather_fixtures.dart';
import 'weather_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient client;
  late WeatherService service;

  setUp(() {
    client = MockClient();
    service = WeatherService(client: client);
  });

  group('forecastUri', () {
    test('asks Open-Meteo for the given coordinates', () {
      final uri = WeatherService.forecastUri(41.05, -8.65);
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters['latitude'], '41.05');
      expect(uri.queryParameters['longitude'], '-8.65');
      expect(uri.queryParameters['current'], contains('wind_speed_10m'));
      expect(uri.queryParameters['daily'], contains('sunrise'));
      expect(uri.queryParameters['hourly'], contains('is_day'));
    });
  });

  group('fetchForecast', () {
    test('returns a forecast when the server answers 200', () async {
      when(client.get(any))
          .thenAnswer((_) async => http.Response(forecastJson, 200));

      final forecast = await service.fetchForecast(41.05, -8.65);

      expect(forecast, isA<WeatherForecast>());
      expect(forecast.current.temperatureC, 11.9);
      verify(client.get(WeatherService.forecastUri(41.05, -8.65))).called(1);
    });

    test('throws when the server does not answer 200', () {
      when(client.get(any))
          .thenAnswer((_) async => http.Response('error', 500));

      expect(
        service.fetchForecast(41.05, -8.65),
        throwsA(isA<WeatherException>()),
      );
    });

    test('throws when there is no connection', () {
      when(client.get(any)).thenThrow(http.ClientException('offline'));

      expect(
        service.fetchForecast(41.05, -8.65),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.message,
            'message',
            'No internet connection.',
          ),
        ),
      );
    });

    test('throws when the server takes too long', () {
      when(client.get(any)).thenThrow(TimeoutException('slow'));

      expect(
        service.fetchForecast(41.05, -8.65),
        throwsA(isA<WeatherException>()),
      );
    });

    test('throws when the response is not valid JSON', () {
      when(client.get(any))
          .thenAnswer((_) async => http.Response('<html>', 200));

      expect(
        service.fetchForecast(41.05, -8.65),
        throwsA(isA<WeatherException>()),
      );
    });

    test('throws when fields are missing', () {
      when(client.get(any))
          .thenAnswer((_) async => http.Response('{"current": {}}', 200));

      expect(
        service.fetchForecast(41.05, -8.65),
        throwsA(isA<WeatherException>()),
      );
    });
  });
}
