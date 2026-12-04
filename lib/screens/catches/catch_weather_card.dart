import 'package:flutter/material.dart';

import '../../core/utils/formatting.dart';
import '../../core/utils/units.dart';
import '../../core/utils/weather_codes.dart';
import '../../models/weather_snapshot.dart';
import '../weather/weather_section.dart';

/// Card with the weather and sea saved when the catch was logged.
class CatchWeatherCard extends StatelessWidget {
  const CatchWeatherCard({
    super.key,
    required this.weather,
    required this.windUnit,
  });

  final WeatherSnapshot? weather;
  final WindUnit windUnit;

  @override
  Widget build(BuildContext context) {
    final weather = this.weather;
    if (weather == null) {
      return const WeatherSection(
        title: 'Weather',
        child: Text('No weather was saved for this catch.'),
      );
    }
    final condition = describeWeatherCode(weather.weatherCode);
    final wind = windUnit.fromKmh(weather.windSpeedKmh).round();
    final waves = weather.waveHeightM;
    final water = weather.waterTemperatureC;
    return WeatherSection(
      title: 'Weather',
      child: Column(
        spacing: 8,
        children: [
          WeatherFact(
            icon: condition.icon,
            label: condition.label,
            value: '${weather.temperatureC.round()}°',
          ),
          WeatherFact(
            icon: Icons.air,
            label: 'Wind ${compassDirection(weather.windDirectionDeg)}',
            value: '$wind ${windUnit.symbol}',
          ),
          WeatherFact(
            icon: Icons.speed,
            label: 'Pressure',
            value: '${weather.pressureHpa.round()} hPa',
          ),
          if (waves != null)
            WeatherFact(
              icon: Icons.waves,
              label: 'Waves',
              value: '${waves.toStringAsFixed(1)} m',
            ),
          if (water != null)
            WeatherFact(
              icon: Icons.thermostat,
              label: 'Water',
              value: '${water.round()}°',
            ),
        ],
      ),
    );
  }
}
