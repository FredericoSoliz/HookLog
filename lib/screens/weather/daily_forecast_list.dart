import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/weather_codes.dart';
import '../../models/weather_forecast.dart';
import 'weather_section.dart';

/// Section with one row per forecast day.
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({super.key, required this.days});

  final List<DailyForecast> days;

  @override
  Widget build(BuildContext context) {
    return WeatherSection(
      title: 'Next days',
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++)
            _DayRow(day: days[i], label: i == 0 ? 'Today' : null),
        ],
      ),
    );
  }
}

/// One day: name, sky, rain chance and minimum and maximum temperature.
class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, this.label});

  final DailyForecast day;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = describeWeatherCode(day.weatherCode);
    final rain = day.precipitationProbability;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label ?? DateFormat.E().format(day.date),
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Icon(condition.icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              condition.label,
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              rain == null ? '' : '$rain%',
              style: theme.textTheme.labelSmall,
            ),
          ),
          Text(
            '${day.minTemperatureC.round()}° / ${day.maxTemperatureC.round()}°',
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
