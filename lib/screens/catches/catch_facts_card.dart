import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/formatting.dart';
import '../../models/app_settings.dart';
import '../../models/catch_entry.dart';
import '../weather/weather_section.dart';

/// Card with the data of a catch: when, where, size, bait and technique.
class CatchFactsCard extends StatelessWidget {
  const CatchFactsCard({
    super.key,
    required this.entry,
    required this.settings,
    this.spotName,
  });

  final CatchEntry entry;
  final AppSettings settings;
  final String? spotName;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.yMMMd().add_Hm().format(entry.caughtAt.toLocal());
    final facts = [
      WeatherFact(icon: Icons.event, label: 'Caught', value: time),
      WeatherFact(
        icon: Icons.place_outlined,
        label: 'Spot',
        value: spotName ?? 'No spot',
      ),
      if (entry.weightKg != null)
        WeatherFact(
          icon: Icons.scale_outlined,
          label: 'Weight',
          value: formatWeight(entry.weightKg!, settings.weightUnit),
        ),
      if (entry.lengthCm != null)
        WeatherFact(
          icon: Icons.straighten,
          label: 'Length',
          value: formatLength(entry.lengthCm!, settings.lengthUnit),
        ),
      if (entry.bait != null)
        WeatherFact(
          icon: Icons.bug_report_outlined,
          label: 'Bait',
          value: entry.bait!,
        ),
      if (entry.technique != null)
        WeatherFact(
          icon: Icons.sports_handball_outlined,
          label: 'Technique',
          value: entry.technique!.label,
        ),
      WeatherFact(
        icon: Icons.water,
        label: 'Released',
        value: entry.released ? 'Yes' : 'No',
      ),
    ];
    return WeatherSection(
      title: 'Details',
      child: Column(spacing: 8, children: facts),
    );
  }
}
