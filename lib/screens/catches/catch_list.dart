import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/catch_filter.dart';
import '../../core/utils/formatting.dart';
import '../../core/utils/units.dart';
import '../../data/services/photo_storage.dart';
import '../../models/catch_entry.dart';
import '../../providers/settings_provider.dart';
import '../../providers/spots_provider.dart';
import '../../widgets/empty_state.dart';
import 'catch_tile.dart';

/// Catches that pass the filter, grouped under a header for each month.
class CatchList extends StatelessWidget {
  const CatchList({
    super.key,
    required this.catches,
    required this.filter,
    required this.onTap,
    required this.onDelete,
  });

  final List<CatchEntry> catches;
  final CatchFilter filter;
  final ValueChanged<CatchEntry> onTap;
  final ValueChanged<CatchEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    final spots = context.watch<SpotsProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final photos = context.read<PhotoStorage>();

    String? spotName(CatchEntry entry) =>
        entry.spotId == null ? null : spots.findById(entry.spotId!)?.name;

    final visible = catches
        .where((entry) => filter.matches(entry, spotName: spotName(entry)))
        .toList();
    if (visible.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No matching catches',
        message: 'Try another search or filter.',
      );
    }

    final rows = <Object>[
      for (final month in groupByMonth(visible)) ...[month, ...month.catches],
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is CatchMonth) {
          return _MonthHeader(month: row, weightUnit: settings.weightUnit);
        }
        final entry = row as CatchEntry;
        final photo = entry.photoFile;
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          background: const _DeleteBackground(),
          onDismissed: (_) => onDelete(entry),
          child: CatchTile(
            entry: entry,
            settings: settings,
            spotName: spotName(entry),
            photo: photo == null ? null : photos.fileFor(photo),
            onTap: () => onTap(entry),
          ),
        );
      },
    );
  }
}

/// Red area with a bin shown behind a catch while it is swiped away.
class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.only(right: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.delete_outline, color: colors.onError),
    );
  }
}

/// Month name with the number of catches and their total weight.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month, required this.weightUnit});

  final CatchMonth month;
  final WeightUnit weightUnit;

  /// Count of catches and, when known, their total weight.
  String get _summary {
    final count = month.catches.length;
    final text = count == 1 ? '1 catch' : '$count catches';
    if (month.totalKg == 0) return text;
    final weight = formatDecimal(weightUnit.fromKg(month.totalKg), 1);
    return '$text · $weight ${weightUnit.symbol}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              DateFormat.yMMMM().format(month.month),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            _summary,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
