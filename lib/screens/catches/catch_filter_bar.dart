import 'package:flutter/material.dart';

import '../../core/utils/catch_filter.dart';

/// Row of chips to filter catches by release, species and spot.
class CatchFilterBar extends StatelessWidget {
  const CatchFilterBar({
    super.key,
    required this.filter,
    required this.spotName,
    required this.onToggleReleased,
    required this.onSpeciesTap,
    required this.onSpotTap,
  });

  final CatchFilter filter;
  final String? spotName;
  final VoidCallback onToggleReleased;
  final VoidCallback? onSpeciesTap;
  final VoidCallback? onSpotTap;

  @override
  Widget build(BuildContext context) {
    final species = filter.species;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          FilterChip(
            label: const Text('Released'),
            selected: filter.releasedOnly,
            onSelected: (_) => onToggleReleased(),
          ),
          _MenuChip(
            label: species ?? 'Species',
            selected: species != null,
            onTap: onSpeciesTap,
          ),
          _MenuChip(
            label: filter.spotId == null ? 'Spot' : spotName ?? 'Spot',
            selected: filter.spotId != null,
            onTap: onSpotTap,
          ),
        ],
      ),
    );
  }
}

/// Chip that opens a list of choices, or clears the choice when selected.
class _MenuChip extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          Icon(selected ? Icons.close : Icons.arrow_drop_down, size: 18),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: onTap == null ? null : (_) => onTap(),
    );
  }
}
