import 'dart:math';

/// Phase of the moon at a given moment.
class MoonPhase {
  const MoonPhase({
    required this.fraction,
    required this.illumination,
    required this.name,
  });

  /// Position in the lunar cycle: 0 is new moon, 0.5 is full moon.
  final double fraction;

  /// Lit part of the moon, from 0 to 1.
  final double illumination;

  final String name;
}

const double _synodicMonthDays = 29.530588853;
final DateTime _knownNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

const List<String> _phaseNames = [
  'New moon',
  'Waxing crescent',
  'First quarter',
  'Waxing gibbous',
  'Full moon',
  'Waning gibbous',
  'Last quarter',
  'Waning crescent',
];

/// Calculates the moon phase at [time] from the average lunar cycle.
MoonPhase moonPhaseAt(DateTime time) {
  final days =
      time.toUtc().difference(_knownNewMoon).inMinutes / Duration.minutesPerDay;
  final fraction = (days / _synodicMonthDays) % 1;
  final illumination = (1 - cos(2 * pi * fraction)) / 2;
  final index = (fraction * 8 + 0.5).floor() % 8;
  return MoonPhase(
    fraction: fraction,
    illumination: illumination,
    name: _phaseNames[index],
  );
}
