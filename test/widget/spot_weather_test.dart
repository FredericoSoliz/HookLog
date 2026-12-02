import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/data/repositories/weather_cache.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/screens/map/spot_marker.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/fake_weather.dart';
import '../helpers/weather_fixtures.dart';

final Spot aguda = Spot(
  id: 1,
  name: 'Aguda Beach',
  type: SpotType.beach,
  latitude: 41.15,
  longitude: -8.68,
  createdAt: DateTime.utc(2026, 11, 16),
);

/// Pumps the app with one spot and opens its sheet.
Future<void> openSheet(
  WidgetTester tester,
  FakeNetwork network, {
  AppSettings settings = const AppSettings(),
  Map<String, Object> preferences = const {},
}) async {
  await pumpHookLog(
    tester,
    spots: [aguda],
    network: network,
    settings: settings,
    preferences: preferences,
  );
  await tester.tap(find.byType(SpotMarker));
  await tester.pumpAndSettle();
}

/// Builds a cache entry for the spot fetched [age] ago.
Map<String, Object> cachedWeather(Duration age) {
  return {
    WeatherCache.keyFor(aguda.latitude, aguda.longitude): jsonEncode({
      'fetched_at': DateTime.now().subtract(age).toUtc().toIso8601String(),
      'forecast': jsonDecode(forecastJson),
      'marine': jsonDecode(marineJson),
    }),
  };
}

void main() {
  testWidgets('shows sky, wind, waves and water when online', (tester) async {
    await openSheet(tester, FakeNetwork()..online = true);

    expect(find.text('12°'), findsOneWidget);
    expect(find.text('Overcast'), findsOneWidget);
    expect(find.text('4 km/h'), findsOneWidget);
    expect(find.text('Wind N'), findsOneWidget);
    expect(find.text('1.7 m'), findsOneWidget);
    expect(find.text('15°'), findsOneWidget);
    expect(find.text('Updated just now · Open-Meteo'), findsOneWidget);
  });

  testWidgets('shows the wind in knots when chosen in the settings', (
    tester,
  ) async {
    await openSheet(
      tester,
      FakeNetwork()..online = true,
      settings: const AppSettings(windUnit: WindUnit.knots),
    );

    expect(find.text('2 kn'), findsOneWidget);
  });

  testWidgets('shows dashes for waves and water inland', (tester) async {
    await openSheet(
      tester,
      FakeNetwork()
        ..online = true
        ..seaAvailable = false,
    );

    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('offers to try again when offline with nothing cached', (
    tester,
  ) async {
    final network = FakeNetwork();
    await openSheet(tester, network);

    expect(find.text('No internet connection.'), findsOneWidget);

    network.online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsNothing);
    expect(find.text('12°'), findsOneWidget);
  });

  testWidgets('shows the last report when offline', (tester) async {
    await openSheet(
      tester,
      FakeNetwork(),
      preferences: cachedWeather(const Duration(hours: 3)),
    );

    expect(find.text('12°'), findsOneWidget);
    expect(find.text('Offline · updated 3 h ago'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });
}
