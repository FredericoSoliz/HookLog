import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';

void main() {
  group('WeightUnit', () {
    test('kg keeps the value unchanged', () {
      expect(WeightUnit.kg.fromKg(2.4), 2.4);
      expect(WeightUnit.kg.toKg(2.4), 2.4);
    });

    test('converts kilograms to pounds and back', () {
      expect(WeightUnit.lb.fromKg(1), closeTo(2.2046, 0.0001));
      expect(WeightUnit.lb.toKg(10), closeTo(4.5359, 0.0001));
      expect(WeightUnit.lb.toKg(WeightUnit.lb.fromKg(3.7)), closeTo(3.7, 1e-9));
    });

    test('has a display symbol', () {
      expect(WeightUnit.kg.symbol, 'kg');
      expect(WeightUnit.lb.symbol, 'lb');
    });
  });

  group('LengthUnit', () {
    test('cm keeps the value unchanged', () {
      expect(LengthUnit.cm.fromCm(62), 62);
      expect(LengthUnit.cm.toCm(62), 62);
    });

    test('converts centimetres to inches and back', () {
      expect(LengthUnit.inch.fromCm(2.54), closeTo(1, 1e-9));
      expect(LengthUnit.inch.toCm(10), closeTo(25.4, 1e-9));
    });

    test('has a display symbol', () {
      expect(LengthUnit.inch.symbol, 'in');
    });
  });

  group('WindUnit', () {
    test('km/h keeps the value unchanged', () {
      expect(WindUnit.kmh.fromKmh(12), 12);
    });

    test('converts km/h to knots', () {
      expect(WindUnit.knots.fromKmh(1.852), closeTo(1, 1e-9));
      expect(WindUnit.knots.fromKmh(18.52), closeTo(10, 1e-9));
    });
  });
}
