import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/weather_snapshot.dart';

void main() {
  group('CatchEntry', () {
    final full = CatchEntry(
      id: 7,
      species: 'Sea bass',
      weightKg: 2.4,
      lengthCm: 62,
      bait: 'Ragworm',
      technique: FishingTechnique.surfcasting,
      caughtAt: DateTime.utc(2026, 11, 16, 18, 40),
      latitude: 41.05,
      longitude: -8.65,
      spotId: 1,
      photoFile: 'catch_7.jpg',
      released: true,
      notes: 'Caught at dusk',
      weather: const WeatherSnapshot(
        temperatureC: 17,
        windSpeedKmh: 12,
        windDirectionDeg: 315,
        weatherCode: 2,
        pressureHpa: 1018,
        waveHeightM: 1.2,
        waterTemperatureC: 16.4,
      ),
    );

    final minimal = CatchEntry(
      species: 'Mackerel',
      caughtAt: DateTime.utc(2026, 11, 2, 8, 30),
      latitude: 41.14,
      longitude: -8.67,
    );

    test('fromMap restores a catch with every field', () {
      final restored = CatchEntry.fromMap(full.toMap());
      expect(restored.toMap(), full.toMap());
      expect(restored.technique, FishingTechnique.surfcasting);
      expect(restored.weather?.waveHeightM, 1.2);
    });

    test('fromMap restores a catch with only required fields', () {
      final restored = CatchEntry.fromMap(minimal.toMap());
      expect(restored.weightKg, isNull);
      expect(restored.technique, isNull);
      expect(restored.spotId, isNull);
      expect(restored.weather, isNull);
      expect(restored.released, isFalse);
    });

    test('toMap stores enums by name, flags as 0/1 and weather as JSON', () {
      final map = full.toMap();
      expect(map['technique'], 'surfcasting');
      expect(map['released'], 1);
      expect(map['weather_json'], isA<String>());
      expect(map['caught_at'], '2026-11-16T18:40:00.000Z');
    });

    test('toMap leaves out the id of a new catch', () {
      expect(minimal.toMap().containsKey('id'), isFalse);
    });

    test('fromMap accepts whole numbers stored in decimal columns', () {
      final map = minimal.toMap()
        ..['weight_kg'] = 2
        ..['length_cm'] = 40;
      final restored = CatchEntry.fromMap(map);
      expect(restored.weightKg, 2.0);
      expect(restored.lengthCm, 40.0);
    });

    test('copyWith replaces only the given fields', () {
      final updated = full.copyWith(species: 'Gilthead bream', released: false);
      expect(updated.species, 'Gilthead bream');
      expect(updated.released, isFalse);
      expect(updated.weightKg, full.weightKg);
      expect(updated.weather, full.weather);
    });
  });
}
