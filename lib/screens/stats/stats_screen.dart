import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router.dart';
import '../../core/utils/stats_calculator.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/empty_state.dart';
import 'monthly_chart_card.dart';
import 'records_card.dart';
import 'stats_totals.dart';
import 'top_species_card.dart';

/// Statistics and records calculated from the catches.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsPeriod _period = StatsPeriod.year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: Consumer<CatchesProvider>(
        builder: (context, catches, _) {
          if (catches.catches.isEmpty) {
            return const EmptyState(
              icon: Icons.bar_chart,
              title: 'No data yet',
              message: 'Stats will appear once you log some catches.',
              action: _LogCatchButton(),
            );
          }
          final now = DateTime.now();
          final inPeriod = catchesInPeriod(catches.catches, _period, now);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<StatsPeriod>(
                segments: [
                  for (final period in StatsPeriod.values)
                    ButtonSegment(value: period, label: Text(period.label)),
                ],
                selected: {_period},
                onSelectionChanged: (selection) =>
                    setState(() => _period = selection.first),
              ),
              const SizedBox(height: 16),
              if (inPeriod.isEmpty)
                _NoCatchesInPeriod(period: _period)
              else
                _PeriodStats(stats: calculateStats(inPeriod)),
              if (_period != StatsPeriod.month && inPeriod.isNotEmpty) ...[
                const SizedBox(height: 16),
                MonthlyChartCard(
                  year: now.year,
                  counts: catchesPerMonth(catches.catches, now.year),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Totals and records of the chosen period.
class _PeriodStats extends StatelessWidget {
  const _PeriodStats({required this.stats});

  final CatchStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatsTotals(stats: stats),
        const SizedBox(height: 16),
        RecordsCard(stats: stats),
        const SizedBox(height: 16),
        TopSpeciesCard(species: stats.topSpecies),
      ],
    );
  }
}

/// Message shown when the chosen period has no catches.
class _NoCatchesInPeriod extends StatelessWidget {
  const _NoCatchesInPeriod({required this.period});

  final StatsPeriod period;

  @override
  Widget build(BuildContext context) {
    final span = period == StatsPeriod.month ? 'this month' : 'this year';
    return EmptyState(
      icon: Icons.event_busy,
      title: 'No catches $span',
      message: 'Choose another period to see your stats.',
    );
  }
}

/// Button that opens the form to log the first catch.
class _LogCatchButton extends StatelessWidget {
  const _LogCatchButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: () => context.push<bool>(AppRoutes.newCatch()),
      icon: const Icon(Icons.add),
      label: const Text('Log a catch'),
    );
  }
}
