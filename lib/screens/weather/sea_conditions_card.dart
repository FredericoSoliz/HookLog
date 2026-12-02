import 'package:flutter/material.dart';

import '../../core/utils/formatting.dart';
import '../../models/marine_conditions.dart';
import 'weather_section.dart';

/// Section with waves and water temperature, or a note for inland spots.
class SeaConditionsCard extends StatelessWidget {
  const SeaConditionsCard({super.key, required this.marine});

  final MarineConditions? marine;

  @override
  Widget build(BuildContext context) {
    final sea = marine;
    if (sea == null || !sea.isAvailable) {
      return const WeatherSection(
        title: 'Sea',
        child: Text('Sea data is not available for this spot.'),
      );
    }

    final direction = sea.waveDirectionDeg;
    return WeatherSection(
      title: 'Sea',
      child: Column(
        children: [
          WeatherFact(
            icon: Icons.waves,
            label: direction == null
                ? 'Waves'
                : 'Waves from ${compassDirection(direction)}',
            value: sea.waveHeightM == null
                ? '—'
                : '${sea.waveHeightM!.toStringAsFixed(1)} m',
          ),
          const SizedBox(height: 8),
          WeatherFact(
            icon: Icons.timer_outlined,
            label: 'Wave period',
            value: sea.wavePeriodS == null
                ? '—'
                : '${sea.wavePeriodS!.round()} s',
          ),
          const SizedBox(height: 8),
          WeatherFact(
            icon: Icons.thermostat,
            label: 'Water',
            value: sea.seaTemperatureC == null
                ? '—'
                : '${sea.seaTemperatureC!.round()}°',
          ),
        ],
      ),
    );
  }
}
