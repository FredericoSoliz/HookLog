import 'package:flutter/material.dart';

/// Readable description and icon of a weather code.
class WeatherCondition {
  const WeatherCondition(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Translates a WMO weather code into a label and icon, with a moon at night.
WeatherCondition describeWeatherCode(int code, {bool isDay = true}) {
  return switch (code) {
    0 when !isDay => const WeatherCondition('Clear sky', Icons.nightlight),
    1 when !isDay => const WeatherCondition('Mainly clear', Icons.nightlight),
    2 when !isDay => const WeatherCondition('Partly cloudy', Icons.nights_stay),
    0 => const WeatherCondition('Clear sky', Icons.wb_sunny),
    1 => const WeatherCondition('Mainly clear', Icons.wb_sunny),
    2 => const WeatherCondition('Partly cloudy', Icons.wb_cloudy),
    3 => const WeatherCondition('Overcast', Icons.cloud),
    45 || 48 => const WeatherCondition('Fog', Icons.foggy),
    51 || 53 || 55 => const WeatherCondition('Drizzle', Icons.grain),
    56 || 57 => const WeatherCondition('Freezing drizzle', Icons.grain),
    61 || 63 || 65 => const WeatherCondition('Rain', Icons.water_drop),
    66 || 67 => const WeatherCondition('Freezing rain', Icons.water_drop),
    71 || 73 || 75 || 77 => const WeatherCondition('Snow', Icons.ac_unit),
    80 || 81 || 82 => const WeatherCondition('Rain showers', Icons.umbrella),
    85 || 86 => const WeatherCondition('Snow showers', Icons.ac_unit),
    95 => const WeatherCondition('Thunderstorm', Icons.thunderstorm),
    96 ||
    99 => const WeatherCondition('Thunderstorm with hail', Icons.thunderstorm),
    _ => const WeatherCondition('Unknown', Icons.help_outline),
  };
}
