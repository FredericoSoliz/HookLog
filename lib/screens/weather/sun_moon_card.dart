import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/moon_phase.dart';
import '../../models/weather_forecast.dart';
import 'weather_section.dart';

/// Section with the sunrise and sunset of the day and the current moon phase.
class SunMoonCard extends StatelessWidget {
  const SunMoonCard({super.key, required this.today});

  final DailyForecast? today;

  @override
  Widget build(BuildContext context) {
    final day = today;
    final moon = moonPhaseAt(DateTime.now());
    final time = DateFormat.Hm();

    return WeatherSection(
      title: 'Sun and moon',
      child: Column(
        children: [
          if (day != null) ...[
            WeatherFact(
              icon: Icons.wb_twilight,
              label: 'Sunrise',
              value: time.format(day.sunrise),
            ),
            const SizedBox(height: 8),
            WeatherFact(
              icon: Icons.nights_stay_outlined,
              label: 'Sunset',
              value: time.format(day.sunset),
            ),
            const SizedBox(height: 8),
          ],
          WeatherFact(
            icon: Icons.dark_mode_outlined,
            label: moon.name,
            value: '${(moon.illumination * 100).round()}% lit',
          ),
        ],
      ),
    );
  }
}
