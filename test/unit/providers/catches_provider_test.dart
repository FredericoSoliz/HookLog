import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/repositories/catch_repository.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/fake_photo_storage.dart';
import 'catches_provider_test.mocks.dart';

/// Builds a catch with the given id and species caught on a November day.
CatchEntry buildCatch(int? id, String species, int day) {
  return CatchEntry(
    id: id,
    species: species,
    caughtAt: DateTime.utc(2026, 11, day, 18),
    latitude: 41.05,
    longitude: -8.65,
  );
}

@GenerateMocks([CatchRepository])
void main() {
  late MockCatchRepository repository;
  late FakePhotoStorage photos;
  late CatchesProvider provider;

  setUp(() {
    repository = MockCatchRepository();
    photos = FakePhotoStorage();
    provider = CatchesProvider(repository, photos);
  });

  group('load', () {
    test('fills the list from the repository', () async {
      when(repository.getAll()).thenAnswer(
        (_) async => [
          buildCatch(2, 'Sea bass', 16),
          buildCatch(1, 'Mackerel', 2),
        ],
      );

      await provider.load();

      expect(provider.catches, hasLength(2));
      expect(provider.errorMessage, isNull);
    });

    test('records an error message when the repository fails', () async {
      when(repository.getAll()).thenThrow(Exception('disk error'));

      await provider.load();

      expect(provider.catches, isEmpty);
      expect(provider.errorMessage, isNotNull);
    });
  });

  group('countForSpot', () {
    test('counts only the catches linked to the spot', () async {
      when(repository.getAll()).thenAnswer(
        (_) async => [
          buildCatch(1, 'Sea bass', 16).copyWith(spotId: 1),
          buildCatch(2, 'Mackerel', 12).copyWith(spotId: 1),
          buildCatch(3, 'Sea bream', 10).copyWith(spotId: 2),
          buildCatch(4, 'Choco', 2),
        ],
      );

      await provider.load();

      expect(provider.countForSpot(1), 2);
      expect(provider.countForSpot(2), 1);
      expect(provider.countForSpot(3), 0);
    });
  });

  group('knownSpecies', () {
    test('lists each species once, sorted and ignoring case', () async {
      when(repository.getAll()).thenAnswer(
        (_) async => [
          buildCatch(1, 'Sea bass', 16),
          buildCatch(2, 'mackerel', 12),
          buildCatch(3, 'sea bass', 10),
          buildCatch(4, 'Choco', 2),
        ],
      );

      await provider.load();

      expect(provider.knownSpecies, ['Choco', 'mackerel', 'Sea bass']);
    });
  });

  group('changes', () {
    setUp(() async {
      when(repository.getAll()).thenAnswer(
        (_) async => [
          buildCatch(2, 'Sea bass', 16).copyWith(photoFile: 'bass.jpg'),
          buildCatch(1, 'Mackerel', 2),
        ],
      );
      await provider.load();
    });

    test('add keeps the newest catch first', () async {
      when(repository.insert(any))
          .thenAnswer((_) async => buildCatch(3, 'Sea bream', 11));

      final saved = await provider.add(buildCatch(null, 'Sea bream', 11));

      expect(saved.id, 3);
      expect(provider.catches.map((c) => c.species), [
        'Sea bass',
        'Sea bream',
        'Mackerel',
      ]);
    });

    test('update replaces the catch and re-sorts by date', () async {
      when(repository.update(any)).thenAnswer((_) async {});

      await provider.update(buildCatch(1, 'Mackerel', 20));

      expect(provider.catches.first.id, 1);
      expect(provider.findById(1)?.caughtAt.day, 20);
    });

    test('delete removes the catch from the list', () async {
      when(repository.delete(2)).thenAnswer((_) async {});

      await provider.delete(2);

      expect(provider.findById(2), isNull);
      expect(provider.catches, hasLength(1));
    });

    test('delete also removes the photo of the catch', () async {
      when(repository.delete(2)).thenAnswer((_) async {});

      await provider.delete(2);

      expect(photos.deleted, ['bass.jpg']);
    });

    test('delete of a catch without photo removes no file', () async {
      when(repository.delete(1)).thenAnswer((_) async {});

      await provider.delete(1);

      expect(photos.deleted, isEmpty);
    });

    test('remove hides the catch until it is restored', () {
      provider.remove(2);
      expect(provider.findById(2), isNull);
      verifyNever(repository.delete(any));

      provider.restore(2);
      expect(provider.catches.map((c) => c.id), [2, 1]);
    });

    test('delete after remove deletes the catch and its photo', () async {
      when(repository.delete(2)).thenAnswer((_) async {});
      provider.remove(2);

      await provider.delete(2);
      provider.restore(2);

      expect(provider.findById(2), isNull);
      expect(photos.deleted, ['bass.jpg']);
    });

    test('a failed delete after remove puts the catch back', () async {
      when(repository.delete(2)).thenThrow(Exception('disk full'));
      provider.remove(2);

      await expectLater(provider.delete(2), throwsException);

      expect(provider.findById(2), isNotNull);
    });

    test('load keeps a removed catch hidden', () async {
      provider.remove(2);

      await provider.load();

      expect(provider.findById(2), isNull);
      expect(provider.catches, hasLength(1));
    });

    test('a failed delete keeps the photo', () async {
      when(repository.delete(2)).thenThrow(Exception('disk full'));

      await expectLater(provider.delete(2), throwsException);

      expect(photos.deleted, isEmpty);
      expect(provider.findById(2), isNotNull);
    });

    test('a failed change throws and leaves the list unchanged', () async {
      when(repository.insert(any)).thenThrow(Exception('disk full'));

      await expectLater(
        provider.add(buildCatch(null, 'Sea bream', 11)),
        throwsException,
      );

      expect(provider.catches, hasLength(2));
    });
  });
}
