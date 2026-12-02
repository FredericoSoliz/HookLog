import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/location_service.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/providers/spots_provider.dart';
import 'package:hooklog/screens/map/map_screen.dart';
import 'package:provider/provider.dart';

import 'fake_location_service.dart';
import 'fake_photo_storage.dart';
import 'fake_repositories.dart';

/// Pumps the map screen with in-memory spots, catches and location.
Future<void> pumpMapScreen(
  WidgetTester tester, {
  LocationService? locationService,
  List<Spot> spots = const [],
  List<CatchEntry> catches = const [],
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<LocationService>.value(
          value:
              locationService ??
              FakeLocationService.failing(LocationFailure.denied),
        ),
        ChangeNotifierProvider(
          create: (_) => SpotsProvider(FakeSpotRepository(spots))..load(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatchesProvider(FakeCatchRepository(catches), FakePhotoStorage())
                ..load(),
        ),
      ],
      child: const MaterialApp(home: MapScreen()),
    ),
  );
  await tester.pump();
  await tester.pump();
}
