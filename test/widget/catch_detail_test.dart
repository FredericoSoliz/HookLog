import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooklog/core/router.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/models/weather_snapshot.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/screens/catches/catch_detail_screen.dart';
import 'package:hooklog/screens/catches/catch_form_screen.dart';
import 'package:hooklog/screens/catches/catch_mini_map.dart';
import 'package:hooklog/screens/map/catch_marker.dart';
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

final CatchEntry seaBass = CatchEntry(
  id: 1,
  species: 'Sea bass',
  weightKg: 2.4,
  lengthCm: 62,
  bait: 'Sardine',
  technique: FishingTechnique.surfcasting,
  caughtAt: DateTime.utc(2026, 11, 20, 18, 30),
  latitude: 41.05,
  longitude: -8.65,
  spotId: 1,
  photoFile: 'bass.jpg',
  released: true,
  notes: 'Low tide, calm sea.',
  weather: const WeatherSnapshot(
    temperatureC: 14.4,
    windSpeedKmh: 12,
    windDirectionDeg: 180,
    weatherCode: 61,
    pressureHpa: 1019.6,
    waveHeightM: 1.24,
    waterTemperatureC: 15.7,
  ),
);

final CatchEntry mackerel = CatchEntry(
  id: 2,
  species: 'Mackerel',
  caughtAt: DateTime.utc(2026, 11, 2, 8),
  latitude: 41.1,
  longitude: -8.66,
);

/// Returns the catches provider of the running app.
CatchesProvider catchesOf(WidgetTester tester) {
  return tester.element(find.byType(Navigator).first).read<CatchesProvider>();
}

/// Pumps the app with the sample catches and opens the details of [id].
Future<void> openDetail(
  WidgetTester tester,
  int id, {
  FakePhotoStorage? photoStorage,
}) async {
  useTallScreen(tester);
  await pumpHookLog(
    tester,
    catches: [seaBass, mackerel],
    spots: [aguda],
    photoStorage: photoStorage,
  );
  GoRouter.of(tester.element(find.byType(Navigator).last))
      .push(AppRoutes.catchDetail(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the data of the catch', (tester) async {
    await openDetail(tester, 1);

    expect(find.byType(CatchDetailScreen), findsOneWidget);
    expect(find.text('Sea bass'), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);
    expect(find.text('2.4 kg'), findsOneWidget);
    expect(find.text('62 cm'), findsOneWidget);
    expect(find.text('Sardine'), findsOneWidget);
    expect(find.text('Surfcasting'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('Low tide, calm sea.'), findsOneWidget);
  });

  testWidgets('shows the saved weather and the place', (tester) async {
    await openDetail(tester, 1);

    expect(find.text('Rain'), findsOneWidget);
    expect(find.text('14°'), findsOneWidget);
    expect(find.text('Wind S'), findsOneWidget);
    expect(find.text('12 km/h'), findsOneWidget);
    expect(find.text('1020 hPa'), findsOneWidget);
    expect(find.text('1.2 m'), findsOneWidget);
    expect(find.byType(CatchMiniMap), findsOneWidget);
  });

  testWidgets('says when no weather was saved', (tester) async {
    await openDetail(tester, 2);

    expect(find.text('No weather was saved for this catch.'), findsOneWidget);
    expect(find.text('No spot'), findsOneWidget);
    expect(find.text('Bait'), findsNothing);
  });

  testWidgets('opens the edit form', (tester) async {
    await openDetail(tester, 1);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(CatchFormScreen), findsOneWidget);
  });

  testWidgets('deletes the catch after confirming', (tester) async {
    final photos = FakePhotoStorage();
    await openDetail(tester, 1, photoStorage: photos);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(CatchDetailScreen), findsNothing);
    expect(find.text('Catch deleted'), findsOneWidget);
    expect(catchesOf(tester).findById(1), isNull);
    expect(photos.deleted, ['bass.jpg']);
  });

  testWidgets('keeps the catch when the deletion is cancelled', (tester) async {
    await openDetail(tester, 1);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(CatchDetailScreen), findsOneWidget);
    expect(catchesOf(tester).findById(1), isNotNull);
  });

  testWidgets('says when the catch does not exist', (tester) async {
    await openDetail(tester, 99);

    expect(find.text('Catch not found'), findsOneWidget);
  });

  testWidgets('opens from a catch on the map', (tester) async {
    useTallScreen(tester);
    await pumpHookLog(tester, catches: [mackerel]);

    await tester.tap(find.byType(CatchMarker));
    await tester.pumpAndSettle();

    expect(find.byType(CatchDetailScreen), findsOneWidget);
    expect(find.text('Mackerel'), findsOneWidget);
  });
}
