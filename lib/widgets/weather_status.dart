import 'package:flutter/material.dart';

import '../core/utils/formatting.dart';
import '../models/weather_report.dart';

/// Line that says how old a weather report is and whether it is being refreshed.
class WeatherUpdatedLine extends StatelessWidget {
  const WeatherUpdatedLine({
    super.key,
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
class WeatherErrorMessage extends StatelessWidget {
  const WeatherErrorMessage({
    super.key,
    required this.message,
    required this.onRetry,
  });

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
