import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../weather/weather_section.dart';

/// Card with a bar chart of the catches of each month of a year.
class MonthlyChartCard extends StatelessWidget {
  const MonthlyChartCard({super.key, required this.year, required this.counts});

  final int year;
  final List<int> counts;

  static const double height = 180;

  /// Builds the short name of a month under its bar, from 0 for January.
  Widget _monthLabel(double value, TitleMeta meta) {
    final name = DateFormat('MMMMM').format(DateTime(year, value.toInt() + 1));
    return SideTitleWidget(meta: meta, child: Text(name));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highest = counts.fold(0, (max, count) => count > max ? count : max);
    return WeatherSection(
      title: 'Catches per month · $year',
      child: SizedBox(
        height: height,
        child: BarChart(
          BarChartData(
            maxY: highest < 4 ? 4 : highest.toDouble(),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: _monthLabel,
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => colors.inverseSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                    BarTooltipItem(
                      '${rod.toY.round()}',
                      TextStyle(color: colors.onInverseSurface),
                    ),
              ),
            ),
            barGroups: [
              for (var month = 0; month < counts.length; month++)
                BarChartGroupData(
                  x: month,
                  barRods: [
                    BarChartRodData(
                      toY: counts[month].toDouble(),
                      color: colors.primary,
                      width: 14,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
