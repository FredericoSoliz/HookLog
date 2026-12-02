import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/utils/distance.dart';
import '../../models/spot.dart';
import '../../providers/catches_provider.dart';
import '../../providers/spots_provider.dart';
import 'spot_weather_summary.dart';

/// Action chosen in the spot sheet that the map screen has to carry out.
enum SpotSheetAction { edit, delete, forecast }

/// Bottom sheet with the details and actions of a fishing spot.
class SpotSheet extends StatelessWidget {
  const SpotSheet({super.key, required this.spotId, this.userPosition});

  final int spotId;
  final LatLng? userPosition;

  /// Flips the favorite flag of the spot, warning if it cannot be saved.
  Future<void> _toggleFavorite(BuildContext context, Spot spot) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<SpotsProvider>().update(
        spot.copyWith(isFavorite: !spot.isFavorite),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not update the spot.')),
      );
    }
  }

  /// Builds the line with the spot type and, if known, its distance.
  String _subtitle(Spot spot) {
    final position = userPosition;
    if (position == null) return spot.type.label;
    final meters = distanceInMeters(
      position,
      LatLng(spot.latitude, spot.longitude),
    );
    return '${spot.type.label} · ${formatDistance(meters)} away';
  }

  @override
  Widget build(BuildContext context) {
    final spot = context.watch<SpotsProvider>().findById(spotId);
    if (spot == null) return const SizedBox.shrink();
    final catchCount = context.select<CatchesProvider, int>(
      (catches) => catches.countForSpot(spotId),
    );
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spot.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        _subtitle(spot),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: spot.isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  onPressed: () => _toggleFavorite(context, spot),
                  icon: Icon(
                    spot.isFavorite ? Icons.star : Icons.star_outline,
                    color: spot.isFavorite ? Colors.amber.shade700 : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SpotWeatherSummary(
              latitude: spot.latitude,
              longitude: spot.longitude,
            ),
            if (spot.notes != null) ...[
              const SizedBox(height: 8),
              Text(spot.notes!, style: theme.textTheme.bodyMedium),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phishing),
              title: Text(
                catchCount == 1 ? '1 catch here' : '$catchCount catches here',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(SpotSheetAction.edit),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(SpotSheetAction.delete),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () =>
                        Navigator.of(context).pop(SpotSheetAction.forecast),
                    child: const Text('Forecast'),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: FilledButton(
                    onPressed: null,
                    child: Text('Log catch'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Catch logging is coming soon.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
