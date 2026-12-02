import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatting.dart';
import '../../core/utils/units.dart';
import '../../core/utils/weather_codes.dart';
import '../../models/weather_report.dart';
import '../../providers/settings_provider.dart';
import '../../providers/weather_provider.dart';

/// Short weather and sea summary of a location, shown in the spot sheet.
class SpotWeatherSummary extends StatefulWidget {
  const SpotWeatherSummary({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  State<SpotWeatherSummary> createState() => _SpotWeatherSummaryState();
}

class _SpotWeatherSummaryState extends State<SpotWeatherSummary> {
  double get latitude => widget.latitude;
  double get longitude => widget.longitude;

  /// Asks for the weather once the first frame has been drawn.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WeatherProvider>().load(latitude, longitude);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WeatherProvider>().stateFor(
      latitude,
      longitude,
    );
    final report = state.report;

    if (report == null && state.errorMessage != null) {
      return _WeatherError(
        message: state.errorMessage!,
        onRetry: () => context.read<WeatherProvider>().load(
          latitude,
          longitude,
          force: true,
        ),
      );
    }
    if (report == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: LinearProgressIndicator(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _WeatherTiles(report: report),
        const SizedBox(height: 8),
        _UpdatedLine(
          report: report,
          isLoading: state.isLoading,
          isOffline: state.errorMessage != null,
        ),
      ],
    );
  }
}

/// Row of four tiles with sky, wind, waves and water temperature.
class _WeatherTiles extends StatelessWidget {
  const _WeatherTiles({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final windUnit = context.select<SettingsProvider, WindUnit>(
      (settings) => settings.settings.windUnit,
    );
    final current = report.forecast.current;
    final marine = report.marine;
    final condition = describeWeatherCode(current.weatherCode);
    final wind = windUnit.fromKmh(current.windSpeedKmh);

    return Row(
      children: [
        _Tile(
          icon: condition.icon,
          value: '${current.temperatureC.round()}°',
          label: condition.label,
        ),
        _Tile(
          icon: Icons.air,
          value: '${wind.round()} ${windUnit.symbol}',
          label: 'Wind ${compassDirection(current.windDirectionDeg)}',
        ),
        _Tile(
          icon: Icons.waves,
          value: marine?.waveHeightM == null
              ? '—'
              : '${marine!.waveHeightM!.toStringAsFixed(1)} m',
          label: 'Waves',
        ),
        _Tile(
          icon: Icons.thermostat,
          value: marine?.seaTemperatureC == null
              ? '—'
              : '${marine!.seaTemperatureC!.round()}°',
          label: 'Water',
        ),
      ],
    );
  }
}

/// Single tile with an icon, a value and a short label.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleSmall),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Line that says how old the report is and whether it is being refreshed.
class _UpdatedLine extends StatelessWidget {
  const _UpdatedLine({
    required this.report,
    required this.isLoading,
    required this.isOffline,
  });

  final WeatherReport report;
  final bool isLoading;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = timeAgo(report.fetchedAt, DateTime.now());
    return Row(
      children: [
        Icon(
          isOffline ? Icons.cloud_off : Icons.schedule,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Text(
          isOffline ? 'Offline · updated $age' : 'Updated $age · Open-Meteo',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (isLoading) ...[
          const SizedBox(width: 8),
          const SizedBox.square(
            dimension: 12,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ],
    );
  }
}

/// Message shown when there is no weather to show, with a retry button.
class _WeatherError extends StatelessWidget {
  const _WeatherError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.cloud_off, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    );
  }
}
