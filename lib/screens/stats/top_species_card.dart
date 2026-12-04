import 'package:flutter/material.dart';

import '../../core/utils/stats_calculator.dart';
import '../weather/weather_section.dart';

/// Card with the most caught species, each with a bar of its share.
class TopSpeciesCard extends StatelessWidget {
  const TopSpeciesCard({super.key, required this.species});

  final List<SpeciesCount> species;

  @override
  Widget build(BuildContext context) {
    final most = species.isEmpty ? 1 : species.first.count;
    return WeatherSection(
      title: 'Most caught species',
      child: Column(
        spacing: 10,
        children: [
          for (final entry in species)
            _SpeciesBar(entry: entry, share: entry.count / most),
        ],
      ),
    );
  }
}

/// Species name, a bar as long as its share and its number of catches.
class _SpeciesBar extends StatelessWidget {
  const _SpeciesBar({required this.entry, required this.share});

  final SpeciesCount entry;
  final double share;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(entry.species, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 10,
              color: colors.tertiary,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text('${entry.count}', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
