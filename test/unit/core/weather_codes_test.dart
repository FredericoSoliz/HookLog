import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/weather_codes.dart';

void main() {
  test('describes clear and cloudy skies', () {
    expect(describeWeatherCode(0).label, 'Clear sky');
    expect(describeWeatherCode(0).icon, Icons.wb_sunny);
    expect(describeWeatherCode(3).label, 'Overcast');
  });

  test('groups codes of the same kind', () {
    for (final code in [61, 63, 65]) {
      expect(describeWeatherCode(code).label, 'Rain');
    }
    expect(describeWeatherCode(81).label, 'Rain showers');
    expect(describeWeatherCode(99).icon, Icons.thunderstorm);
  });

  test('shows a moon instead of the sun at night', () {
    expect(describeWeatherCode(0, isDay: false).icon, Icons.nightlight);
    expect(describeWeatherCode(0, isDay: false).label, 'Clear sky');
    expect(describeWeatherCode(2, isDay: false).icon, Icons.nights_stay);
    expect(describeWeatherCode(3, isDay: false).icon, Icons.cloud);
  });

  test('falls back to unknown for codes outside the WMO table', () {
    expect(describeWeatherCode(42).label, 'Unknown');
  });
}
