import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/providers/spots_provider.dart';
import 'package:hooklog/screens/catches/catch_form_screen.dart';
import 'package:hooklog/screens/map/map_screen.dart';
import 'package:hooklog/screens/map/spot_marker.dart';
import 'package:hooklog/screens/map/spot_sheet.dart';
import 'package:hooklog/screens/spots/spot_form_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/screen_size.dart';

final Spot aguda = Spot(
  id: 1,
  name: 'Aguda Beach',
  type: SpotType.beach,
  latitude: 41.15,
  longitude: -8.68,
  notes: 'Best at high tide',
  createdAt: DateTime.utc(2026, 11, 16),
);

/// Builds a catch linked to the given spot.
CatchEntry buildCatch(int id, {int? spotId}) {
  return CatchEntry(
    id: id,
    species: 'Sea bass',
    caughtAt: DateTime.utc(2026, 11, id),
    latitude: 41.15,
    longitude: -8.68,
    spotId: spotId,
  );
}

/// Pumps the app with one spot and opens its details sheet.
Future<void> openSheet(
  WidgetTester tester, {
  List<CatchEntry> catches = const [],
  LatLng? userPosition,
}) async {
  await pumpHookLog(
    tester,
    spots: [aguda],
    catches: catches,
    locationService: userPosition == null
        ? null
        : FakeLocationService.at(userPosition),
  );
  await tester.tap(find.byType(SpotMarker));
  await tester.pumpAndSettle();
}

/// Returns the spots provider used by the running app.
SpotsProvider spotsOf(WidgetTester tester) {
  return tester.element(find.byType(MapScreen)).read<SpotsProvider>();
}

void main() {
  testWidgets('tapping a pin shows the spot details', (tester) async {
    await openSheet(
      tester,
      catches: [
        buildCatch(1, spotId: 1),
        buildCatch(2, spotId: 1),
        buildCatch(3),
      ],
    );

    expect(find.byType(SpotSheet), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);
    expect(find.text('Beach'), findsOneWidget);
    expect(find.text('Best at high tide'), findsOneWidget);
    expect(find.text('2 catches here'), findsOneWidget);
  });

  testWidgets('shows the distance when the user position is known', (
    tester,
  ) async {
    await openSheet(tester, userPosition: const LatLng(41.16, -8.68));

    expect(find.text('Beach · 1.1 km away'), findsOneWidget);
  });

  testWidgets('the star toggles the favorite flag', (tester) async {
    await openSheet(tester);

    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();

    expect(spotsOf(tester).findById(1)!.isFavorite, isTrue);
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
  });

  testWidgets('Edit opens the spot form with its data', (tester) async {
    await openSheet(tester);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotFormScreen), findsOneWidget);
    expect(find.text('Edit spot'), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);
  });

  testWidgets('Delete asks first and keeps the spot when cancelled', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete spot?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(spotsOf(tester).spots, hasLength(1));
    expect(find.byType(SpotMarker), findsOneWidget);
  });

  testWidgets('confirming Delete removes the pin', (tester) async {
    await openSheet(tester, catches: [buildCatch(1, spotId: 1)]);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(spotsOf(tester).spots, isEmpty);
    expect(find.byType(SpotMarker), findsNothing);
    expect(find.text('Spot deleted'), findsOneWidget);
  });

  testWidgets('logs a catch at the spot', (tester) async {
    useTallScreen(tester);
    await openSheet(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Log catch'));
    await tester.pumpAndSettle();

    expect(find.byType(CatchFormScreen), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);
  });
}
