import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/weather_report.dart';

import '../../helpers/weather_fixtures.dart';

/// Decodes a fixture string into a JSON map.
Map<String, dynamic> decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  final fetchedAt = DateTime.utc(2026, 12, 2, 10);

  test('builds a snapshot with weather and sea data', () {
    final report = WeatherReport.fromJson(
      forecastJson: decode(forecastJson),
      marineJson: decode(marineJson),
      fetchedAt: fetchedAt,
    );

    final snapshot = report.toSnapshot();
    expect(snapshot.temperatureC, 11.9);
    expect(snapshot.windSpeedKmh, 3.6);
    expect(snapshot.pressureHpa, 1020.2);
    expect(snapshot.waveHeightM, 1.68);
    expect(snapshot.waterTemperatureC, 15.1);
  });

  test('leaves sea values empty without marine data', () {
    final report = WeatherReport.fromJson(
      forecastJson: decode(forecastJson),
      fetchedAt: fetchedAt,
    );

    expect(report.marine, isNull);
    expect(report.toSnapshot().waveHeightM, isNull);
  });

  test('knows when it is older than a given age', () {
    final report = WeatherReport.fromJson(
      forecastJson: decode(forecastJson),
      fetchedAt: fetchedAt,
    );
    const maxAge = Duration(minutes: 30);

    expect(
      report.isOlderThan(maxAge, fetchedAt.add(const Duration(minutes: 10))),
      isFalse,
    );
    expect(
      report.isOlderThan(maxAge, fetchedAt.add(const Duration(hours: 1))),
      isTrue,
    );
  });
}
