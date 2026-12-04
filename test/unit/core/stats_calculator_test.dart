import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/stats_calculator.dart';
import 'package:hooklog/models/catch_entry.dart';

/// Builds a catch at the given local time, stored in UTC like the app does.
CatchEntry buildCatch(
  String species,
  DateTime localTime, {
  double? weightKg,
  double? lengthCm,
  int? spotId,
  bool released = false,
}) {
  return CatchEntry(
    species: species,
    caughtAt: localTime.toUtc(),
    latitude: 41.05,
    longitude: -8.65,
    weightKg: weightKg,
    lengthCm: lengthCm,
    spotId: spotId,
    released: released,
  );
}

void main() {
  final now = DateTime(2026, 12, 4, 11);
  final catches = [
    buildCatch(
      'Sea bass',
      DateTime(2026, 12, 2, 18),
      weightKg: 2.4,
      lengthCm: 62,
      spotId: 1,
      released: true,
    ),
    buildCatch('Sea bass', DateTime(2026, 12, 2, 19), weightKg: 1, spotId: 1),
    buildCatch('Sea bream', DateTime(2026, 11, 13, 7), weightKg: 0.9),
    buildCatch('mackerel', DateTime(2026, 3, 1, 8), lengthCm: 30, spotId: 2),
    buildCatch('Mackerel', DateTime(2025, 8, 10, 8), released: true),
  ];

  group('catchesInPeriod', () {
    test('keeps the catches of the current month', () {
      expect(catchesInPeriod(catches, StatsPeriod.month, now), hasLength(2));
    });

    test('keeps the catches of the current year', () {
      expect(catchesInPeriod(catches, StatsPeriod.year, now), hasLength(4));
    });

    test('keeps every catch for all time', () {
      expect(catchesInPeriod(catches, StatsPeriod.all, now), hasLength(5));
    });
  });

  group('calculateStats', () {
    test('adds up totals and averages', () {
      final stats = calculateStats(catches);

      expect(stats.total, 5);
      expect(stats.totalWeightKg, closeTo(4.3, 0.001));
      expect(stats.averageWeightKg, closeTo(4.3 / 3, 0.001));
      expect(stats.releasedCount, 2);
      expect(stats.releasedShare, 0.4);
      expect(stats.outings, 4);
      expect(stats.catchesPerOuting, 1.25);
    });

    test('finds the biggest fish and the best spot', () {
      final stats = calculateStats(catches);

      expect(stats.biggest?.weightKg, 2.4);
      expect(stats.bestSpotId, 1);
      expect(stats.bestSpotCount, 2);
    });

    test('has empty values without catches', () {
      final stats = calculateStats([]);

      expect(stats.total, 0);
      expect(stats.totalWeightKg, 0);
      expect(stats.averageWeightKg, isNull);
      expect(stats.releasedShare, 0);
      expect(stats.catchesPerOuting, 0);
      expect(stats.biggest, isNull);
      expect(stats.bestSpotId, isNull);
      expect(stats.topSpecies, isEmpty);
    });
  });

  group('countOutings', () {
    test('counts each local day once', () {
      expect(countOutings(catches.take(2).toList()), 1);
      expect(countOutings(catches), 4);
    });
  });

  group('biggestCatch', () {
    test('uses the length when weights are equal or missing', () {
      final short = buildCatch('A', now, lengthCm: 20);
      final long = buildCatch('B', now, lengthCm: 40);
      expect(biggestCatch([short, long]), long);
    });

    test('ignores catches without a size', () {
      expect(biggestCatch([buildCatch('A', now)]), isNull);
    });
  });

  group('topSpecies', () {
    test('groups species ignoring case and sorts by count', () {
      final top = topSpecies(catches);

      expect(top.map((s) => s.species), ['mackerel', 'Sea bass', 'Sea bream']);
      expect(top.map((s) => s.count), [2, 2, 1]);
    });

    test('keeps at most the given number of species', () {
      expect(topSpecies(catches, limit: 1), hasLength(1));
    });
  });

  group('catchesPerMonth', () {
    test('counts the catches of each month of the year', () {
      final months = catchesPerMonth(catches, 2026);

      expect(months, hasLength(12));
      expect(months[2], 1);
      expect(months[10], 1);
      expect(months[11], 2);
      expect(months.reduce((a, b) => a + b), 4);
    });
  });
}
