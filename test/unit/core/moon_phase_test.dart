import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/moon_phase.dart';

void main() {
  test('is a new moon at the 8 April 2024 solar eclipse', () {
    final moon = moonPhaseAt(DateTime.utc(2024, 4, 8, 18, 21));
    expect(moon.name, 'New moon');
    expect(moon.illumination, lessThan(0.01));
  });

  test('is a full moon at the 8 November 2022 lunar eclipse', () {
    final moon = moonPhaseAt(DateTime.utc(2022, 11, 8, 11, 2));
    expect(moon.name, 'Full moon');
    expect(moon.illumination, greaterThan(0.99));
  });

  test('is about half lit at the first quarter (average cycle, ±10%)', () {
    final moon = moonPhaseAt(DateTime.utc(2024, 4, 15, 19, 13));
    expect(moon.name, 'First quarter');
    expect(moon.illumination, closeTo(0.5, 0.1));
  });

  test('keeps the fraction between 0 and 1 for any date', () {
    for (final date in [
      DateTime.utc(1990, 3, 1),
      DateTime.utc(2026, 12, 2),
      DateTime.utc(2050, 7, 20),
    ]) {
      final moon = moonPhaseAt(date);
      expect(moon.fraction, inInclusiveRange(0, 1));
      expect(moon.illumination, inInclusiveRange(0, 1));
    }
  });
}
