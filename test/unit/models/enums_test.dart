import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/spot_type.dart';

void main() {
  group('SpotType', () {
    test('has an English label for each value', () {
      expect(SpotType.beach.label, 'Beach');
      expect(SpotType.pier.label, 'Pier');
      expect(SpotType.values.every((t) => t.label.isNotEmpty), isTrue);
    });

    test('can be restored from its name', () {
      for (final type in SpotType.values) {
        expect(SpotType.values.byName(type.name), type);
      }
    });

    test('throws for an unknown name', () {
      expect(() => SpotType.values.byName('lake'), throwsArgumentError);
    });
  });

  group('FishingTechnique', () {
    test('has an English label for each value', () {
      expect(FishingTechnique.surfcasting.label, 'Surfcasting');
      expect(FishingTechnique.float.label, 'Float fishing');
      expect(FishingTechnique.values.every((t) => t.label.isNotEmpty), isTrue);
    });

    test('can be restored from its name', () {
      for (final technique in FishingTechnique.values) {
        expect(FishingTechnique.values.byName(technique.name), technique);
      }
    });
  });
}
