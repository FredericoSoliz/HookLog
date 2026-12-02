import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/marine_conditions.dart';

import '../../helpers/weather_fixtures.dart';

/// Parses a fixture string into marine conditions.
MarineConditions parse(String json) {
  return MarineConditions.fromJson(jsonDecode(json) as Map<String, dynamic>);
}

void main() {
  test('reads waves and sea temperature at the coast', () {
    final sea = parse(marineJson);
    expect(sea.time, DateTime(2026, 12, 2, 10));
    expect(sea.waveHeightM, 1.68);
    expect(sea.wavePeriodS, 10.55);
    expect(sea.waveDirectionDeg, 291);
    expect(sea.seaTemperatureC, 15.1);
    expect(sea.isAvailable, isTrue);
  });

  test('has no sea data inland', () {
    final inland = parse(inlandMarineJson);
    expect(inland.waveHeightM, isNull);
    expect(inland.seaTemperatureC, isNull);
    expect(inland.isAvailable, isFalse);
  });
}
