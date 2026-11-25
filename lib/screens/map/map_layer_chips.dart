import 'package:flutter/material.dart';

import 'map_filter.dart';

/// Row of chips that turns the map marker layers on and off.
class MapLayerChips extends StatelessWidget {
  const MapLayerChips({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final MapFilter filter;
  final ValueChanged<MapFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _LayerChip(
          label: 'Spots',
          selected: filter.showSpots,
          onTap: () => onChanged(filter.toggleSpots()),
        ),
        _LayerChip(
          label: 'Catches',
          selected: filter.showCatches,
          onTap: () => onChanged(filter.toggleCatches()),
        ),
        _LayerChip(
          label: 'Favorites',
          icon: Icons.star_outline,
          selected: filter.favoritesOnly,
          onTap: () => onChanged(filter.toggleFavorites()),
        ),
      ],
    );
  }
}

/// Single elevated filter chip that floats over the map.
class _LayerChip extends StatelessWidget {
  const _LayerChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      avatar: !selected && icon != null ? Icon(icon, size: 18) : null,
      selected: selected,
      onSelected: (_) => onTap(),
      elevation: 2,
      backgroundColor: Theme.of(context).colorScheme.surface,
      side: BorderSide.none,
    );
  }
}
