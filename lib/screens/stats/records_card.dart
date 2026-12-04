import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatting.dart';
import '../../core/utils/stats_calculator.dart';
import '../../models/catch_entry.dart';
import '../../providers/settings_provider.dart';
import '../../providers/spots_provider.dart';

/// Card with the biggest fish and the most productive spot.
class RecordsCard extends StatelessWidget {
  const RecordsCard({super.key, required this.stats});

  final CatchStats stats;

  @override
  Widget build(BuildContext context) {
    final spots = context.watch<SpotsProvider>();
    final biggest = stats.biggest;
    final bestSpotId = stats.bestSpotId;
    final bestSpot = bestSpotId == null ? null : spots.findById(bestSpotId);
    final share = (stats.bestSpotCount / stats.total * 100).round();
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            _RecordRow(
              icon: Icons.emoji_events_outlined,
              title: 'Biggest fish',
              value: biggest == null ? 'No sizes logged' : biggest.species,
              detail: biggest == null ? null : _BiggestDetail(entry: biggest),
            ),
            const Divider(height: 1),
            _RecordRow(
              icon: Icons.place_outlined,
              title: 'Best spot',
              value: bestSpot?.name ?? 'No spot linked',
              detail: bestSpot == null
                  ? null
                  : Text(
                      '${countLabel(stats.bestSpotCount, 'catch', 'catches')} '
                      '· $share% of the total',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Size, date and spot of the biggest fish.
class _BiggestDetail extends StatelessWidget {
  const _BiggestDetail({required this.entry});

  final CatchEntry entry;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final spotId = entry.spotId;
    final spotName = spotId == null
        ? null
        : context.watch<SpotsProvider>().findById(spotId)?.name;
    final parts = [
      if (entry.weightKg != null)
        formatWeight(entry.weightKg!, settings.weightUnit),
      if (entry.lengthCm != null)
        formatLength(entry.lengthCm!, settings.lengthUnit),
      DateFormat.yMMMd().format(entry.caughtAt.toLocal()),
      ?spotName,
    ];
    return Text(parts.join(' · '));
  }
}

/// One record: an icon, a small title, the record and its details.
class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.icon,
    required this.title,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String value;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final detail = this.detail;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(icon, color: theme.colorScheme.onSecondaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: muted),
                Text(value, style: theme.textTheme.titleMedium),
                if (detail != null)
                  DefaultTextStyle.merge(style: muted, child: detail),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
