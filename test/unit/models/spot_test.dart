import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';

void main() {
  group('Spot', () {
    final spot = Spot(
      id: 1,
      name: 'Aguda Beach',
      type: SpotType.beach,
      latitude: 41.05,
      longitude: -8.65,
      notes: 'Best at high tide',
      isFavorite: true,
      createdAt: DateTime.utc(2026, 11, 16, 18, 40),
    );

    test('toMap uses database column names and values', () {
      expect(spot.toMap(), {
        'id': 1,
        'name': 'Aguda Beach',
        'type': 'beach',
        'latitude': 41.05,
        'longitude': -8.65,
        'notes': 'Best at high tide',
        'is_favorite': 1,
        'created_at': '2026-11-16T18:40:00.000Z',
      });
    });

    test('fromMap restores the same spot', () {
      expect(Spot.fromMap(spot.toMap()).toMap(), spot.toMap());
    });

    test('toMap leaves out the id of a new spot', () {
      final newSpot = Spot(
        name: 'Pier',
        type: SpotType.pier,
        latitude: 41,
        longitude: -8.6,
        createdAt: DateTime.utc(2026),
      );
      expect(newSpot.toMap().containsKey('id'), isFalse);
      expect(newSpot.toMap()['is_favorite'], 0);
    });

    test('toMap stores local dates in UTC', () {
      final local = spot.copyWith(createdAt: DateTime(2026, 7, 1, 12));
      final stored = local.toMap()['created_at'] as String;
      expect(stored.endsWith('Z'), isTrue);
      expect(DateTime.parse(stored), local.createdAt.toUtc());
    });

    test('copyWith replaces only the given fields', () {
      final updated = spot.copyWith(name: 'Leça Pier', isFavorite: false);
      expect(updated.name, 'Leça Pier');
      expect(updated.isFavorite, isFalse);
      expect(updated.id, spot.id);
      expect(updated.type, spot.type);
      expect(updated.notes, spot.notes);
    });
  });
}
