import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/constants.dart';
import 'package:hooklog/data/services/location_service.dart';
import 'package:hooklog/screens/map/map_screen.dart';
import 'package:hooklog/screens/map/user_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_location_service.dart';

const LatLng aguda = LatLng(41.05, -8.65);

/// Pumps the map screen with the given location service.
Future<void> pumpMapScreen(
  WidgetTester tester,
  LocationService locationService,
) async {
  await tester.pumpWidget(
    Provider<LocationService>.value(
      value: locationService,
      child: const MaterialApp(home: MapScreen()),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('map', () {
    testWidgets('shows a full-screen map without an app bar', (tester) async {
      await pumpMapScreen(tester, FakeLocationService.at(aguda));

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('uses OpenStreetMap tiles with the app user agent', (
      tester,
    ) async {
      await pumpMapScreen(tester, FakeLocationService.at(aguda));

      final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(tiles.urlTemplate, MapConstants.tileUrl);
      expect(
        tiles.tileProvider.headers['User-Agent'],
        contains(AppConstants.packageId),
      );
    });

    testWidgets('starts centered on the default location', (tester) async {
      await pumpMapScreen(tester, FakeLocationService.at(aguda));

      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.initialCenter, MapConstants.defaultCenter);
      expect(map.options.initialZoom, MapConstants.defaultZoom);
    });

    testWidgets('credits OpenStreetMap', (tester) async {
      await pumpMapScreen(tester, FakeLocationService.at(aguda));

      expect(find.byType(RichAttributionWidget), findsOneWidget);
    });
  });

  group('user location', () {
    testWidgets('asks for the location when the map opens', (tester) async {
      final service = FakeLocationService.at(aguda);
      await pumpMapScreen(tester, service);

      expect(service.requests, 1);
      expect(find.byType(UserLocationMarker), findsOneWidget);
    });

    testWidgets('stays quiet if the location fails on start', (tester) async {
      await pumpMapScreen(
        tester,
        FakeLocationService.failing(LocationFailure.denied),
      );

      expect(find.byType(UserLocationMarker), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('shows the reason when the button fails', (tester) async {
      await pumpMapScreen(
        tester,
        FakeLocationService.failing(LocationFailure.serviceDisabled),
      );

      await tester.tap(find.byTooltip('My location'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text(LocationFailure.serviceDisabled.message),
        findsOneWidget,
      );
    });

    testWidgets('offers the app settings when permission is blocked', (
      tester,
    ) async {
      final service = FakeLocationService.failing(
        LocationFailure.deniedForever,
      );
      await pumpMapScreen(tester, service);

      await tester.tap(find.byTooltip('My location'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.widgetWithText(SnackBarAction, 'Settings'));
      await tester.pump();

      expect(service.settingsOpened, 1);
    });

    testWidgets('shows progress while locating', (tester) async {
      final service = FakeLocationService.at(aguda);
      await pumpMapScreen(tester, service);
      service.pending = Completer<void>();

      await tester.tap(find.byTooltip('My location'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      service.pending!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byIcon(Icons.my_location), findsOneWidget);
    });
  });
}
