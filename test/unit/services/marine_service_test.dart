import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/http_json.dart';
import 'package:hooklog/data/services/marine_service.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../helpers/weather_fixtures.dart';
import 'weather_service_test.mocks.dart';

void main() {
  late MockClient client;
  late MarineService service;

  setUp(() {
    client = MockClient();
    service = MarineService(client: client);
  });

  test('asks the Marine API for the given coordinates', () {
    final uri = MarineService.marineUri(41.05, -8.65);
    expect(uri.host, 'marine-api.open-meteo.com');
    expect(uri.path, '/v1/marine');
    expect(uri.queryParameters['latitude'], '41.05');
    expect(uri.queryParameters['current'], contains('sea_surface_temperature'));
  });

  test('returns sea conditions when the server answers 200', () async {
    when(client.get(any))
        .thenAnswer((_) async => http.Response(marineJson, 200));

    final sea = await service.fetchMarine(41.05, -8.65);

    expect(sea.waveHeightM, 1.68);
    verify(client.get(MarineService.marineUri(41.05, -8.65))).called(1);
  });

  test('returns empty conditions for an inland point', () async {
    when(client.get(any))
        .thenAnswer((_) async => http.Response(inlandMarineJson, 200));

    final sea = await service.fetchMarine(41.15, -8.0);

    expect(sea.isAvailable, isFalse);
  });

  test('throws when the server does not answer 200', () {
    when(client.get(any)).thenAnswer((_) async => http.Response('', 400));

    expect(service.fetchMarine(41.05, -8.65), throwsA(isA<WeatherException>()));
  });

  test('throws when there is no connection', () {
    when(client.get(any)).thenThrow(http.ClientException('offline'));

    expect(service.fetchMarine(41.05, -8.65), throwsA(isA<WeatherException>()));
  });

  test('throws when fields are missing', () {
    when(client.get(any)).thenAnswer((_) async => http.Response('{}', 200));

    expect(service.fetchMarine(41.05, -8.65), throwsA(isA<WeatherException>()));
  });
}
