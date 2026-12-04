import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatting.dart';
import '../../core/utils/stats_calculator.dart';
import '../../core/utils/units.dart';
import '../../providers/settings_provider.dart';

/// Four tiles with the number of catches, weight, releases and outings.
class StatsTotals extends StatelessWidget {
  const StatsTotals({super.key, required this.stats});

  final CatchStats stats;

  @override
  Widget build(BuildContext context) {
    final unit = context.select<SettingsProvider, WeightUnit>(
      (settings) => settings.settings.weightUnit,
    );
    final average = stats.averageWeightKg;
    final percent = (stats.releasedShare * 100).round();
    return Column(
      spacing: 12,
      children: [
        _TileRow(
          left: StatTile(
            icon: Icons.phishing,
            label: 'Catches',
            value: '${stats.total}',
          ),
          right: StatTile(
            icon: Icons.scale_outlined,
            label: 'Total weight',
            value: average == null
                ? '–'
                : formatWeight(stats.totalWeightKg, unit),
            detail: average == null
                ? 'No weights logged'
                : 'Average ${formatWeight(average, unit)}',
          ),
        ),
        _TileRow(
          left: StatTile(
            icon: Icons.water,
            label: 'Released',
            value: '$percent%',
            detail:
                '${stats.releasedCount} of ${countLabel(stats.total, 'catch', 'catches')}',
          ),
          right: StatTile(
            icon: Icons.event,
            label: 'Outings',
            value: '${stats.outings}',
            detail: stats.catchesPerOuting == 1
                ? '1 catch per outing'
                : '${formatDecimal(stats.catchesPerOuting, 1)} '
                      'catches per outing',
          ),
        ),
      ],
    );
  }
}

/// Two tiles side by side with the same height.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(child: left),
          Expanded(child: right),
        ],
      ),
    );
  }
}

/// Card with one statistic: a label, a big value and an optional detail.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final detail = this.detail;
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(label, style: muted),
              ],
            ),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.headlineMedium),
            if (detail != null) Text(detail, style: muted),
          ],
        ),
      ),
    );
  }
}
