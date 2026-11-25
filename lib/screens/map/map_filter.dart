import '../../models/catch_entry.dart';
import '../../models/spot.dart';

/// Which marker layers are visible on the map.
class MapFilter {
  const MapFilter({
    this.showSpots = true,
    this.showCatches = true,
    this.favoritesOnly = false,
  });

  final bool showSpots;
  final bool showCatches;
  final bool favoritesOnly;

  /// Shows or hides spots; hiding them also turns off favorites only.
  MapFilter toggleSpots() {
    return MapFilter(
      showSpots: !showSpots,
      showCatches: showCatches,
      favoritesOnly: showSpots ? false : favoritesOnly,
    );
  }

  /// Shows or hides catches.
  MapFilter toggleCatches() {
    return MapFilter(
      showSpots: showSpots,
      showCatches: !showCatches,
      favoritesOnly: favoritesOnly,
    );
  }

  /// Turns favorites only on or off; turning it on also shows spots.
  MapFilter toggleFavorites() {
    return MapFilter(
      showSpots: favoritesOnly ? showSpots : true,
      showCatches: showCatches,
      favoritesOnly: !favoritesOnly,
    );
  }

  /// Returns the spots that should be drawn with this filter.
  List<Spot> visibleSpots(List<Spot> spots) {
    if (!showSpots) return [];
    if (!favoritesOnly) return spots;
    return spots.where((spot) => spot.isFavorite).toList();
  }

  /// Returns the catches that should be drawn with this filter.
  List<CatchEntry> visibleCatches(List<CatchEntry> catches) {
    return showCatches ? catches : [];
  }
}
