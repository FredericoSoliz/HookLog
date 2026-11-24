import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/database/app_database.dart';
import 'package:hooklog/data/repositories/catch_repository.dart';
import 'package:hooklog/data/repositories/spot_repository.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/models/weather_snapshot.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

/// Builds a spot with the given name for the tests.
Spot buildSpot(String name) {
  return Spot(
    name: name,
    type: SpotType.beach,
    latitude: 41.05,
    longitude: -8.65,
    createdAt: DateTime.utc(2026, 11, 16),
  );
}

/// Builds a catch caught at the given day of November 2026.
CatchEntry buildCatch(String species, int day, {int? spotId}) {
  return CatchEntry(
    species: species,
    weightKg: 1.5,
    technique: FishingTechnique.spinning,
    caughtAt: DateTime.utc(2026, 11, day, 18),
    latitude: 41.05,
    longitude: -8.65,
    spotId: spotId,
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Database db;
  late LocalSpotRepository spots;
  late LocalCatchRepository catches;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    spots = LocalSpotRepository(db);
    catches = LocalCatchRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('LocalSpotRepository', () {
    testWidgets('insert assigns an id and getAll returns it', (tester) async {
      final saved = await spots.insert(buildSpot('Aguda Beach'));
      expect(saved.id, isNotNull);

      final all = await spots.getAll();
      expect(all, hasLength(1));
      expect(all.first.name, 'Aguda Beach');
      expect(all.first.type, SpotType.beach);
    });

    testWidgets('getAll sorts spots by name ignoring case', (tester) async {
      await spots.insert(buildSpot('pier'));
      await spots.insert(buildSpot('Aguda Beach'));
      await spots.insert(buildSpot('Leça'));

      final names = (await spots.getAll()).map((s) => s.name).toList();
      expect(names, ['Aguda Beach', 'Leça', 'pier']);
    });

    testWidgets('update saves the changes', (tester) async {
      final saved = await spots.insert(buildSpot('Aguda'));
      await spots.update(saved.copyWith(name: 'Aguda Beach', isFavorite: true));

      final updated = (await spots.getAll()).single;
      expect(updated.name, 'Aguda Beach');
      expect(updated.isFavorite, isTrue);
    });

    testWidgets('delete removes the spot', (tester) async {
      final saved = await spots.insert(buildSpot('Aguda'));
      await spots.delete(saved.id!);
      expect(await spots.getAll(), isEmpty);
    });

    testWidgets('update and delete throw for a missing spot', (tester) async {
      final missing = buildSpot('Ghost').copyWith(id: 99);
      await expectLater(spots.update(missing), throwsStateError);
      await expectLater(spots.delete(99), throwsStateError);
      await expectLater(spots.update(buildSpot('No id')), throwsArgumentError);
    });
  });

  group('LocalCatchRepository', () {
    testWidgets('insert and getAll keep every field', (tester) async {
      final entry = buildCatch('Sea bass', 16).copyWith(
        released: true,
        photoFile: 'catch_1.jpg',
        weather: const WeatherSnapshot(
          temperatureC: 17,
          windSpeedKmh: 12,
          windDirectionDeg: 315,
          weatherCode: 2,
          pressureHpa: 1018,
          waveHeightM: 1.2,
        ),
      );
      final saved = await catches.insert(entry);

      final loaded = (await catches.getAll()).single;
      expect(loaded.id, saved.id);
      expect(loaded.toMap(), saved.toMap());
      expect(loaded.weather?.waveHeightM, 1.2);
    });

    testWidgets('getAll returns the newest catch first', (tester) async {
      await catches.insert(buildCatch('Mackerel', 2));
      await catches.insert(buildCatch('Sea bass', 16));
      await catches.insert(buildCatch('Sea bream', 11));

      final species = (await catches.getAll()).map((c) => c.species).toList();
      expect(species, ['Sea bass', 'Sea bream', 'Mackerel']);
    });

    testWidgets('update and delete change the stored catch', (tester) async {
      final saved = await catches.insert(buildCatch('Sea bass', 16));
      await catches.update(saved.copyWith(weightKg: 2.4));
      expect((await catches.getAll()).single.weightKg, 2.4);

      await catches.delete(saved.id!);
      expect(await catches.getAll(), isEmpty);
    });

    testWidgets('update and delete throw for a missing catch', (tester) async {
      final missing = buildCatch('Ghost', 1).copyWith(id: 99);
      await expectLater(catches.update(missing), throwsStateError);
      await expectLater(catches.delete(99), throwsStateError);
    });
  });

  group('Spot and catch relationship', () {
    testWidgets('deleting a spot keeps its catches without a spot', (
      tester,
    ) async {
      final spot = await spots.insert(buildSpot('Aguda Beach'));
      await catches.insert(buildCatch('Sea bass', 16, spotId: spot.id));

      await spots.delete(spot.id!);

      final remaining = (await catches.getAll()).single;
      expect(remaining.species, 'Sea bass');
      expect(remaining.spotId, isNull);
    });

    testWidgets('rejects a catch linked to a spot that does not exist', (
      tester,
    ) async {
      await expectLater(
        catches.insert(buildCatch('Sea bass', 16, spotId: 42)),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
