import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/formatting.dart';
import 'package:hooklog/core/utils/units.dart';

void main() {
  group('compassDirection', () {
    test('names the main directions', () {
      expect(compassDirection(0), 'N');
      expect(compassDirection(90), 'E');
      expect(compassDirection(180), 'S');
      expect(compassDirection(270), 'W');
    });

    test('rounds to the nearest of the 8 points', () {
      expect(compassDirection(44), 'NE');
      expect(compassDirection(291), 'W');
      expect(compassDirection(315), 'NW');
      expect(compassDirection(350), 'N');
    });

    test('accepts 360 and values outside 0-359', () {
      expect(compassDirection(360), 'N');
      expect(compassDirection(-45), 'NW');
      expect(compassDirection(405), 'NE');
    });
  });

  group('timeAgo', () {
    final now = DateTime(2026, 12, 2, 12);

    test('says just now under a minute', () {
      expect(
        timeAgo(now.subtract(const Duration(seconds: 30)), now),
        'just now',
      );
    });

    test('uses minutes, hours and days', () {
      expect(
        timeAgo(now.subtract(const Duration(minutes: 5)), now),
        '5 min ago',
      );
      expect(timeAgo(now.subtract(const Duration(hours: 3)), now), '3 h ago');
      expect(timeAgo(now.subtract(const Duration(days: 2)), now), '2 d ago');
    });
  });

  group('formatDecimal', () {
    test('drops trailing zeros', () {
      expect(formatDecimal(2.50, 2), '2.5');
      expect(formatDecimal(3.0, 2), '3');
      expect(formatDecimal(40, 1), '40');
    });

    test('rounds to the given decimals', () {
      expect(formatDecimal(1.236, 2), '1.24');
      expect(formatDecimal(5.29109, 2), '5.29');
    });
  });

  group('formatWeight and formatLength', () {
    test('write metric values with their unit', () {
      expect(formatWeight(2.4, WeightUnit.kg), '2.4 kg');
      expect(formatLength(62, LengthUnit.cm), '62 cm');
    });

    test('convert to imperial units', () {
      expect(formatWeight(2.4, WeightUnit.lb), '5.29 lb');
      expect(formatLength(62, LengthUnit.inch), '24.4 in');
    });
  });

  group('countLabel', () {
    test('uses the singular only for one', () {
      expect(countLabel(1, 'catch', 'catches'), '1 catch');
      expect(countLabel(0, 'catch', 'catches'), '0 catches');
      expect(countLabel(3, 'catch', 'catches'), '3 catches');
    });
  });
}
