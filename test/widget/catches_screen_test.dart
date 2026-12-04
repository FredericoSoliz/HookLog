import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/screens/catches/catch_detail_screen.dart';
import 'package:hooklog/screens/catches/catch_tile.dart';
import 'package:hooklog/screens/catches/catches_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_photo_storage.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/screen_size.dart';

final Spot aguda = Spot(
  id: 1,
  name: 'Aguda Beach',
  type: SpotType.beach,
  latitude: 41.05,
  longitude: -8.65,
  createdAt: DateTime.utc(2026, 11, 1),
);

final Spot granja = Spot(
  id: 2,
  name: 'Granja Pier',
  type: SpotType.pier,
  latitude: 41.03,
  longitude: -8.64,
  createdAt: DateTime.utc(2026, 11, 1),
);

final List<CatchEntry> sampleCatches = [
  CatchEntry(
    id: 1,
    species: 'Sea bass',
    weightKg: 2.4,
    lengthCm: 62,
    caughtAt: DateTime.utc(2026, 11, 20, 18),
    latitude: 41.05,
    longitude: -8.65,
    spotId: 1,
    released: true,
    photoFile: 'bass.jpg',
  ),
  CatchEntry(
    id: 2,
    species: 'Sea bream',
    weightKg: 0.9,
    caughtAt: DateTime.utc(2026, 11, 13, 7),
    latitude: 41.03,
    longitude: -8.64,
    spotId: 2,
  ),
  CatchEntry(
    id: 3,
    species: 'Cuttlefish',
    caughtAt: DateTime.utc(2026, 10, 27, 21),
    latitude: 41.1,
    longitude: -8.66,
  ),
];

/// Pumps the app with the sample data and opens the Catches tab.
Future<void> openCatches(
  WidgetTester tester, {
  List<CatchEntry>? catches,
  AppSettings settings = const AppSettings(),
  FakePhotoStorage? photoStorage,
}) async {
  useTallScreen(tester);
  await pumpHookLog(
    tester,
    catches: catches ?? sampleCatches,
    spots: [aguda, granja],
    settings: settings,
    photoStorage: photoStorage,
  );
  await tester.tap(find.text('Catches').last);
  await tester.pumpAndSettle();
}

/// Returns the species of the catches shown, from top to bottom.
List<String> shownSpecies(WidgetTester tester) {
  return tester
      .widgetList<CatchTile>(find.byType(CatchTile))
      .map((tile) => tile.entry.species)
      .toList();
}

/// Returns the catches provider of the running app.
CatchesProvider catchesOf(WidgetTester tester) {
  return tester.element(find.byType(Navigator).first).read<CatchesProvider>();
}

/// Swipes the catch with the given species to the left until it is gone.
Future<void> swipeAway(WidgetTester tester, String species) async {
  await tester.drag(find.text(species), const Offset(-600, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the empty state without catches', (tester) async {
    await openCatches(tester, catches: []);

    expect(find.text('No catches yet'), findsOneWidget);
    expect(find.byType(SearchBar), findsNothing);
  });

  testWidgets('groups the catches by month', (tester) async {
    await openCatches(tester);

    expect(shownSpecies(tester), ['Sea bass', 'Sea bream', 'Cuttlefish']);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('2 catches · 3.3 kg'), findsOneWidget);
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('1 catch'), findsOneWidget);
  });

  testWidgets('shows the month weight like the catch weight', (tester) async {
    await openCatches(
      tester,
      catches: [
        CatchEntry(
          id: 9,
          species: 'Mackerel',
          weightKg: 0.45,
          caughtAt: DateTime.utc(2026, 12, 2, 9),
          latitude: 41.17,
          longitude: -8.7,
        ),
      ],
    );

    expect(find.text('1 catch · 0.45 kg'), findsOneWidget);
    expect(find.text('0.45 kg'), findsOneWidget);
  });

  testWidgets('shows size, spot and release of a catch', (tester) async {
    await openCatches(tester);

    expect(find.text('2.4 kg · 62 cm'), findsOneWidget);
    expect(find.textContaining('Aguda Beach · Nov 20'), findsOneWidget);
    expect(find.text('No size'), findsOneWidget);
    expect(find.text('Released'), findsNWidgets(2));
  });

  testWidgets('shows the released tag next to the species', (tester) async {
    await openCatches(tester);

    final tag = tester.getCenter(find.byType(Chip).first);
    final species = tester.getRect(find.text('Sea bass'));
    expect(tag.dy, inInclusiveRange(species.top, species.bottom));
  });

  testWidgets('shows sizes in the chosen units', (tester) async {
    await openCatches(
      tester,
      settings: const AppSettings(
        weightUnit: WeightUnit.lb,
        lengthUnit: LengthUnit.inch,
      ),
    );

    expect(find.text('5.29 lb · 24.4 in'), findsOneWidget);
  });

  testWidgets('searches by species and by spot', (tester) async {
    await openCatches(tester);

    await tester.enterText(find.byType(SearchBar), 'bream');
    await tester.pumpAndSettle();
    expect(shownSpecies(tester), ['Sea bream']);

    await tester.enterText(find.byType(SearchBar), 'aguda');
    await tester.pumpAndSettle();
    expect(shownSpecies(tester), ['Sea bass']);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(shownSpecies(tester), hasLength(3));
  });

  testWidgets('says when nothing matches', (tester) async {
    await openCatches(tester);

    await tester.enterText(find.byType(SearchBar), 'shark');
    await tester.pumpAndSettle();

    expect(find.byType(CatchTile), findsNothing);
    expect(find.text('No matching catches'), findsOneWidget);
  });

  testWidgets('filters released catches', (tester) async {
    await openCatches(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Released'));
    await tester.pumpAndSettle();

    expect(shownSpecies(tester), ['Sea bass']);
  });

  testWidgets('filters by species and clears it', (tester) async {
    await openCatches(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Species'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Cuttlefish'));
    await tester.pumpAndSettle();
    expect(shownSpecies(tester), ['Cuttlefish']);

    await tester.tap(find.widgetWithText(FilterChip, 'Cuttlefish'));
    await tester.pumpAndSettle();
    expect(shownSpecies(tester), hasLength(3));
  });

  testWidgets('filters by spot', (tester) async {
    await openCatches(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Spot'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Granja Pier'));
    await tester.pumpAndSettle();

    expect(shownSpecies(tester), ['Sea bream']);
    expect(find.widgetWithText(FilterChip, 'Granja Pier'), findsOneWidget);
  });

  testWidgets('opens a catch when tapped', (tester) async {
    await openCatches(tester);

    await tester.tap(find.text('Sea bream'));
    await tester.pumpAndSettle();

    expect(find.byType(CatchDetailScreen), findsOneWidget);
  });

  testWidgets('deletes a swiped catch when the message closes', (tester) async {
    final photos = FakePhotoStorage();
    await openCatches(tester, photoStorage: photos);

    await swipeAway(tester, 'Sea bass');
    expect(shownSpecies(tester), ['Sea bream', 'Cuttlefish']);
    expect(find.text('Sea bass deleted'), findsOneWidget);
    expect(catchesOf(tester).findById(1), isNull);

    await tester.pump(CatchesScreen.undoDuration);
    await tester.pumpAndSettle();

    expect(find.text('Sea bass deleted'), findsNothing);
    expect(photos.deleted, ['bass.jpg']);
  });

  testWidgets('puts a swiped catch back on Undo', (tester) async {
    final photos = FakePhotoStorage();
    await openCatches(tester, photoStorage: photos);

    await swipeAway(tester, 'Sea bass');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(shownSpecies(tester), ['Sea bass', 'Sea bream', 'Cuttlefish']);
    expect(catchesOf(tester).findById(1), isNotNull);
    expect(photos.deleted, isEmpty);
  });

  testWidgets('keeps the Log catch button above the message', (tester) async {
    await openCatches(tester);

    await swipeAway(tester, 'Sea bass');

    final button = tester.getRect(find.byType(FloatingActionButton));
    final message = tester.getRect(find.byType(SnackBar));
    expect(button.bottom, lessThanOrEqualTo(message.top));
  });
}
