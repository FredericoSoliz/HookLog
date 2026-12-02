import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/repositories/weather_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/weather_fixtures.dart';

/// Creates a cache backed by in-memory preferences with [values].
Future<WeatherCache> createCache([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return WeatherCache(await SharedPreferences.getInstance());
}

void main() {
  final fetchedAt = DateTime.utc(2026, 12, 2, 10);

  test('returns null when nothing is saved', () async {
    final cache = await createCache();
    expect(cache.read(41.05, -8.65), isNull);
  });

  test('reads back what was written', () async {
    final cache = await createCache();
    await cache.write(
      41.05,
      -8.65,
      forecastJson: jsonDecode(forecastJson) as Map<String, dynamic>,
      marineJson: jsonDecode(marineJson) as Map<String, dynamic>,
      fetchedAt: fetchedAt,
    );

    final report = cache.read(41.05, -8.65)!;
    expect(report.fetchedAt, fetchedAt);
    expect(report.forecast.current.temperatureC, 11.9);
    expect(report.marine?.waveHeightM, 1.68);
  });

  test('shares the entry between points less than 1 km apart', () {
    expect(
      WeatherCache.keyFor(41.051, -8.652),
      WeatherCache.keyFor(41.049, -8.648),
    );
    expect(
      WeatherCache.keyFor(41.05, -8.65),
      isNot(WeatherCache.keyFor(41.07, -8.65)),
    );
  });

  test('ignores a damaged entry', () async {
    final cache = await createCache({
      WeatherCache.keyFor(41.05, -8.65): 'not json',
    });
    expect(cache.read(41.05, -8.65), isNull);
  });
}
