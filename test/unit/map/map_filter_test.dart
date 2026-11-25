import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/screens/map/map_filter.dart';

/// Builds a spot with the given name and favorite flag.
Spot buildSpot(String name, {bool favorite = false}) {
  return Spot(
    name: name,
    type: SpotType.beach,
    latitude: 41.05,
    longitude: -8.65,
    isFavorite: favorite,
    createdAt: DateTime.utc(2026, 11, 16),
  );
}

void main() {
  final spots = [
    buildSpot('Aguda', favorite: true),
    buildSpot('Leça'),
    buildSpot('Espinho', favorite: true),
  ];
  final catches = [
    CatchEntry(
      species: 'Sea bass',
      caughtAt: DateTime.utc(2026, 11, 16),
      latitude: 41.05,
      longitude: -8.65,
    ),
  ];

  group('visible markers', () {
    test('shows every spot and catch by default', () {
      const filter = MapFilter();
      expect(filter.visibleSpots(spots), hasLength(3));
      expect(filter.visibleCatches(catches), hasLength(1));
    });

    test('shows only favorite spots when favorites only is on', () {
      const filter = MapFilter(favoritesOnly: true);
      final names = filter.visibleSpots(spots).map((s) => s.name);
      expect(names, ['Aguda', 'Espinho']);
    });

    test('hides spots and catches when their layer is off', () {
      const filter = MapFilter(showSpots: false, showCatches: false);
      expect(filter.visibleSpots(spots), isEmpty);
      expect(filter.visibleCatches(catches), isEmpty);
    });
  });

  group('toggles', () {
    test('toggleCatches flips only the catches layer', () {
      final filter = const MapFilter().toggleCatches();
      expect(filter.showCatches, isFalse);
      expect(filter.showSpots, isTrue);
    });

    test('hiding spots also turns off favorites only', () {
      final filter = const MapFilter(favoritesOnly: true).toggleSpots();
      expect(filter.showSpots, isFalse);
      expect(filter.favoritesOnly, isFalse);
    });

    test('turning on favorites also shows spots', () {
      final filter = const MapFilter(showSpots: false).toggleFavorites();
      expect(filter.favoritesOnly, isTrue);
      expect(filter.showSpots, isTrue);
    });

    test('turning off favorites keeps the spots layer as it was', () {
      final filter = const MapFilter(favoritesOnly: true).toggleFavorites();
      expect(filter.favoritesOnly, isFalse);
      expect(filter.showSpots, isTrue);
    });
  });
}
