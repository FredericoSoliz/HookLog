import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/constants.dart';
import 'package:hooklog/screens/map/map_screen.dart';

/// Pumps the map screen inside a minimal app.
Future<void> pumpMapScreen(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: MapScreen()));
  await tester.pump();
}

void main() {
  testWidgets('shows a full-screen map without an app bar', (tester) async {
    await pumpMapScreen(tester);

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('uses OpenStreetMap tiles with the app user agent', (
    tester,
  ) async {
    await pumpMapScreen(tester);

    final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(tiles.urlTemplate, MapConstants.tileUrl);
    expect(
      tiles.tileProvider.headers['User-Agent'],
      contains(AppConstants.packageId),
    );
  });

  testWidgets('starts centered on the default location', (tester) async {
    await pumpMapScreen(tester);

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter, MapConstants.defaultCenter);
    expect(map.options.initialZoom, MapConstants.defaultZoom);
  });

  testWidgets('credits OpenStreetMap', (tester) async {
    await pumpMapScreen(tester);

    expect(find.byType(RichAttributionWidget), findsOneWidget);
  });
}
