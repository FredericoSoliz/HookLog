import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/weather_codes.dart';
import '../../models/weather_forecast.dart';
import 'weather_section.dart';

/// Horizontal list with the forecast for the next hours.
class HourlyForecastStrip extends StatelessWidget {
  const HourlyForecastStrip({super.key, required this.hours});

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) {
    return WeatherSection(
      title: 'Next hours',
      child: SizedBox(
        height: 96,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: hours.length,
          itemBuilder: (context, index) => _HourTile(hour: hours[index]),
        ),
      ),
    );
  }
}

/// One hour of the strip: time, sky icon, temperature and rain chance.
class _HourTile extends StatelessWidget {
  const _HourTile({required this.hour});

  final HourlyForecast hour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = describeWeatherCode(hour.weatherCode, isDay: hour.isDay);
    final rain = hour.precipitationProbability;
    return SizedBox(
      width: 60,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat.Hm().format(hour.time),
            style: theme.textTheme.labelMedium,
          ),
          Icon(condition.icon, color: theme.colorScheme.primary),
          Text(
            '${hour.temperatureC.round()}°',
            style: theme.textTheme.titleSmall,
          ),
          Text(
            rain == null ? '' : '$rain%',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
