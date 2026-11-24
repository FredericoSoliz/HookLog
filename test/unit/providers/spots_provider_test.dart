import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/repositories/spot_repository.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/providers/spots_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'spots_provider_test.mocks.dart';

/// Builds a spot with the given id and name for the tests.
Spot buildSpot(int? id, String name) {
  return Spot(
    id: id,
    name: name,
    type: SpotType.beach,
    latitude: 41.05,
    longitude: -8.65,
    createdAt: DateTime.utc(2026, 11, 16),
  );
}

@GenerateMocks([SpotRepository])
void main() {
  late MockSpotRepository repository;
  late SpotsProvider provider;
  late int notifications;

  setUp(() {
    repository = MockSpotRepository();
    provider = SpotsProvider(repository);
    notifications = 0;
    provider.addListener(() => notifications++);
  });

  group('load', () {
    test('fills the list and notifies listeners', () async {
      when(
        repository.getAll(),
      ).thenAnswer((_) async => [buildSpot(1, 'Aguda'), buildSpot(2, 'Leça')]);

      await provider.load();

      expect(provider.spots.map((s) => s.name), ['Aguda', 'Leça']);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(notifications, 2);
    });

    test('is loading while the repository has not answered', () async {
      final completer = Completer<List<Spot>>();
      when(repository.getAll()).thenAnswer((_) => completer.future);

      final loading = provider.load();
      expect(provider.isLoading, isTrue);

      completer.complete([]);
      await loading;
      expect(provider.isLoading, isFalse);
    });

    test('records an error message when the repository fails', () async {
      when(repository.getAll()).thenThrow(Exception('disk error'));

      await provider.load();

      expect(provider.spots, isEmpty);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoading, isFalse);
    });
  });

  group('changes', () {
    setUp(() async {
      when(
        repository.getAll(),
      ).thenAnswer((_) async => [buildSpot(1, 'Aguda'), buildSpot(2, 'Pier')]);
      await provider.load();
      notifications = 0;
    });

    test('add saves the spot and keeps the list sorted by name', () async {
      when(repository.insert(any))
          .thenAnswer((_) async => buildSpot(3, 'Leça'));

      final saved = await provider.add(buildSpot(null, 'Leça'));

      expect(saved.id, 3);
      expect(provider.spots.map((s) => s.name), ['Aguda', 'Leça', 'Pier']);
      expect(notifications, 1);
      verify(repository.insert(any)).called(1);
    });

    test('update replaces the spot in the list', () async {
      when(repository.update(any)).thenAnswer((_) async {});

      await provider.update(buildSpot(2, 'Leça Pier'));

      expect(provider.findById(2)?.name, 'Leça Pier');
      expect(provider.spots, hasLength(2));
    });

    test('delete removes the spot from the list', () async {
      when(repository.delete(1)).thenAnswer((_) async {});

      await provider.delete(1);

      expect(provider.findById(1), isNull);
      expect(provider.spots, hasLength(1));
    });

    test('a failed change throws and leaves the list unchanged', () async {
      when(repository.delete(1)).thenThrow(StateError('not found'));

      await expectLater(provider.delete(1), throwsStateError);

      expect(provider.spots, hasLength(2));
      expect(notifications, 0);
    });
  });
}
