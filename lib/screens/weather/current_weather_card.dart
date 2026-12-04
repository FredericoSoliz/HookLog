import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatting.dart';
import '../../core/utils/units.dart';
import '../../core/utils/weather_codes.dart';
import '../../models/weather_forecast.dart';
import '../../providers/settings_provider.dart';
import 'weather_section.dart';

/// Large card with the weather right now: temperature, sky, wind and pressure.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({super.key, required this.current});

  final CurrentWeather current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final windUnit = context.select<SettingsProvider, WindUnit>(
      (settings) => settings.settings.windUnit,
    );
    final condition = describeWeatherCode(
      current.weatherCode,
      isDay: current.isDay,
    );
    final wind = windUnit.fromKmh(current.windSpeedKmh).round();
    final gusts = windUnit.fromKmh(current.windGustsKmh).round();

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  condition.icon,
                  size: 56,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${current.temperatureC.round()}°',
                        style: theme.textTheme.displayMedium,
                      ),
                      Text(condition.label, style: theme.textTheme.titleMedium),
                      Text(
                        'Feels like ${current.apparentTemperatureC.round()}°',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            WeatherFact(
              icon: Icons.air,
              label: 'Wind ${compassDirection(current.windDirectionDeg)}',
              value: '$wind ${windUnit.symbol} · gusts $gusts',
            ),
            const SizedBox(height: 8),
            WeatherFact(
              icon: Icons.speed,
              label: 'Pressure',
              value: '${current.pressureHpa.round()} hPa',
            ),
            const SizedBox(height: 8),
            WeatherFact(
              icon: Icons.water_drop_outlined,
              label: 'Precipitation',
              value: '${current.precipitationMm.toStringAsFixed(1)} mm',
            ),
          ],
        ),
      ),
    );
  }
}
