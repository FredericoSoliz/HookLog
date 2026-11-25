import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/screens/map/catch_marker.dart';
import 'package:hooklog/screens/map/map_layer_chips.dart';
import 'package:hooklog/screens/map/spot_marker.dart';

import '../helpers/pump_map_screen.dart';

/// Builds a spot near the default map center.
Spot buildSpot(int id, String name, {bool favorite = false}) {
  return Spot(
    id: id,
    name: name,
    type: SpotType.beach,
    latitude: 41.15 + id / 100,
    longitude: -8.68,
    isFavorite: favorite,
    createdAt: DateTime.utc(2026, 11, 16),
  );
}

/// Builds a catch near the default map center.
CatchEntry buildCatch(int id) {
  return CatchEntry(
    id: id,
    species: 'Sea bass',
    caughtAt: DateTime.utc(2026, 11, id),
    latitude: 41.14,
    longitude: -8.67 + id / 100,
  );
}

/// Taps the map layer chip with the given label.
Future<void> tapChip(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(MapLayerChips), matching: find.text(label)),
  );
  await tester.pump();
}

void main() {
  final spots = [buildSpot(1, 'Aguda', favorite: true), buildSpot(2, 'Leça')];
  final catches = [buildCatch(1), buildCatch(2), buildCatch(3)];

  testWidgets('draws a pin per spot and a dot per catch', (tester) async {
    await pumpMapScreen(tester, spots: spots, catches: catches);

    expect(find.byType(SpotMarker), findsNWidgets(2));
    expect(find.byType(CatchMarker), findsNWidgets(3));
  });

  testWidgets('shows the three layer chips', (tester) async {
    await pumpMapScreen(tester);

    expect(find.text('Spots'), findsOneWidget);
    expect(find.text('Catches'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('hides catches when the Catches chip is turned off', (
    tester,
  ) async {
    await pumpMapScreen(tester, spots: spots, catches: catches);

    await tapChip(tester, 'Catches');

    expect(find.byType(CatchMarker), findsNothing);
    expect(find.byType(SpotMarker), findsNWidgets(2));
  });

  testWidgets('shows only favorite spots with the Favorites chip', (
    tester,
  ) async {
    await pumpMapScreen(tester, spots: spots, catches: catches);

    await tapChip(tester, 'Favorites');

    expect(find.byType(SpotMarker), findsOneWidget);
    final marker = tester.widget<SpotMarker>(find.byType(SpotMarker));
    expect(marker.isFavorite, isTrue);
  });

  testWidgets('hides spots when the Spots chip is turned off', (tester) async {
    await pumpMapScreen(tester, spots: spots, catches: catches);

    await tapChip(tester, 'Spots');

    expect(find.byType(SpotMarker), findsNothing);
    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Spots'),
    );
    expect(chip.selected, isFalse);
  });
}
