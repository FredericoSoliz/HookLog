import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/catch_filter.dart';
import 'package:hooklog/models/catch_entry.dart';

/// Builds a catch with the given values, caught at noon UTC.
CatchEntry buildCatch(
  String species, {
  int month = 11,
  int day = 10,
  int? spotId,
  bool released = false,
  double? weightKg,
}) {
  return CatchEntry(
    species: species,
    caughtAt: DateTime.utc(2026, month, day, 12),
    latitude: 41.05,
    longitude: -8.65,
    spotId: spotId,
    released: released,
    weightKg: weightKg,
  );
}

void main() {
  group('CatchFilter', () {
    final bass = buildCatch('Sea bass', spotId: 1, released: true);
    final bream = buildCatch('Sea bream', spotId: 2);

    test('lets every catch through by default', () {
      const filter = CatchFilter();
      expect(filter.isActive, isFalse);
      expect(filter.matches(bass), isTrue);
      expect(filter.matches(bream), isTrue);
    });

    test('searches the species ignoring case and spaces', () {
      final filter = const CatchFilter().withQuery('  BASS ');
      expect(filter.isActive, isTrue);
      expect(filter.matches(bass), isTrue);
      expect(filter.matches(bream), isFalse);
    });

    test('searches the spot name', () {
      final filter = const CatchFilter().withQuery('aguda');
      expect(filter.matches(bream, spotName: 'Aguda Beach'), isTrue);
      expect(filter.matches(bream), isFalse);
    });

    test('keeps only the chosen species', () {
      final filter = const CatchFilter().withSpecies('sea BASS');
      expect(filter.matches(bass), isTrue);
      expect(filter.matches(bream), isFalse);
      expect(filter.withSpecies(null).matches(bream), isTrue);
    });

    test('keeps only the chosen spot', () {
      final filter = const CatchFilter().withSpot(2);
      expect(filter.matches(bass), isFalse);
      expect(filter.matches(bream), isTrue);
    });

    test('keeps only released catches', () {
      final filter = const CatchFilter().toggleReleased();
      expect(filter.matches(bass), isTrue);
      expect(filter.matches(bream), isFalse);
      expect(filter.toggleReleased().isActive, isFalse);
    });

    test('combines all filters', () {
      final filter = const CatchFilter()
          .withQuery('sea')
          .withSpot(1)
          .toggleReleased();
      expect(filter.matches(bass), isTrue);
      expect(filter.matches(bream), isFalse);
      expect(filter.withQuery('x').matches(bass), isFalse);
    });
  });

  group('groupByMonth', () {
    test('groups catches by month in the given order', () {
      final months = groupByMonth([
        buildCatch('Sea bass', month: 11, day: 20, weightKg: 2),
        buildCatch('Mackerel', month: 11, day: 2, weightKg: 0.5),
        buildCatch('Cuttlefish', month: 10, day: 27),
      ]);

      expect(months, hasLength(2));
      expect(months.first.month, DateTime(2026, 11));
      expect(months.first.catches, hasLength(2));
      expect(months.first.totalKg, 2.5);
      expect(months.last.month, DateTime(2026, 10));
      expect(months.last.totalKg, 0);
    });

    test('returns no months without catches', () {
      expect(groupByMonth([]), isEmpty);
    });
  });
}
