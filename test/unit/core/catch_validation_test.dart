import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/catch_validation.dart';

void main() {
  group('parseDecimal', () {
    test('reads numbers with a dot or a comma', () {
      expect(parseDecimal('2.5'), 2.5);
      expect(parseDecimal('2,5'), 2.5);
      expect(parseDecimal(' 3 '), 3);
    });

    test('returns null for empty or invalid text', () {
      expect(parseDecimal(null), isNull);
      expect(parseDecimal('  '), isNull);
      expect(parseDecimal('abc'), isNull);
    });
  });

  group('validateSpecies', () {
    test('requires a species', () {
      expect(validateSpecies(null), 'Enter the species.');
      expect(validateSpecies('   '), 'Enter the species.');
    });

    test('limits the length', () {
      expect(validateSpecies('a' * maxSpeciesLength), isNull);
      expect(validateSpecies('a' * (maxSpeciesLength + 1)), isNotNull);
    });

    test('accepts a normal name', () {
      expect(validateSpecies('Sea bass'), isNull);
    });
  });

  group('validatePositiveNumber', () {
    test('accepts an empty value because the field is optional', () {
      expect(validatePositiveNumber(null, max: 10), isNull);
      expect(validatePositiveNumber('', max: 10), isNull);
    });

    test('rejects text, zero and negative numbers', () {
      expect(validatePositiveNumber('x', max: 10), 'Enter a valid number.');
      expect(
        validatePositiveNumber('0', max: 10),
        'Must be greater than zero.',
      );
      expect(
        validatePositiveNumber('-1', max: 10),
        'Must be greater than zero.',
      );
    });

    test('rejects values above the maximum', () {
      expect(validatePositiveNumber('10', max: 10), isNull);
      expect(validatePositiveNumber('10.1', max: 10), 'Must be at most 10.');
    });

    test('accepts decimals with a comma', () {
      expect(validatePositiveNumber('1,25', max: 10), isNull);
    });
  });

  group('validateCatchTime', () {
    final now = DateTime(2026, 12, 2, 12);

    test('accepts the present and the past', () {
      expect(validateCatchTime(now, now), isNull);
      expect(validateCatchTime(DateTime(2026, 11, 1), now), isNull);
    });

    test('rejects a time in the future', () {
      expect(
        validateCatchTime(now.add(const Duration(minutes: 1)), now),
        'The catch time cannot be in the future.',
      );
    });
  });
}
