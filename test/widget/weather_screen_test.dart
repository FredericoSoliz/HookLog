import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooklog/core/router.dart';
import 'package:hooklog/core/utils/moon_phase.dart';
import 'package:hooklog/screens/map/map_screen.dart';
import 'package:hooklog/screens/map/spot_marker.dart';
import 'package:hooklog/screens/weather/weather_screen.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/fake_weather.dart';

/// Makes the test screen tall enough to show the whole forecast.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps the app with one spot and opens its forecast from the spot sheet.
Future<void> openForecast(
  WidgetTester tester,
  FakeNetwork network, {
  Map<String, Object> preferences = const {},
}) async {
  useTallScreen(tester);
  await pumpHookLog(
    tester,
    spots: [aguda],
    network: network,
    preferences: preferences,
  );
  await tester.tap(find.byType(SpotMarker));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Forecast'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens the full forecast from the spot sheet', (tester) async {
    await openForecast(tester, FakeNetwork()..online = true);

    expect(find.byType(WeatherScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Aguda Beach'), findsOneWidget);
    expect(find.text('Feels like 12°'), findsOneWidget);
    expect(find.text('Updated just now · Open-Meteo'), findsOneWidget);
  });

  testWidgets('shows the next hours and days', (tester) async {
    await openForecast(tester, FakeNetwork()..online = true);

    expect(find.text('19:00'), findsOneWidget);
    expect(find.text('21:00'), findsOneWidget);
    expect(find.text('18:00'), findsNothing);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Thu'), findsOneWidget);
    expect(find.text('9° / 15°'), findsOneWidget);
  });

  testWidgets('shows the sea, the sun and the moon', (tester) async {
    await openForecast(tester, FakeNetwork()..online = true);

    expect(find.text('Waves from W'), findsOneWidget);
    expect(find.text('1.7 m'), findsOneWidget);
    expect(find.text('11 s'), findsOneWidget);
    expect(find.text('07:35'), findsOneWidget);
    expect(find.text('17:15'), findsOneWidget);
    expect(find.text(moonPhaseAt(DateTime.now()).name), findsOneWidget);
  });

  testWidgets('says when there is no sea data', (tester) async {
    await openForecast(
      tester,
      FakeNetwork()
        ..online = true
        ..seaAvailable = false,
    );

    expect(find.text('Sea data is not available for this spot.'), findsOne);
  });

  testWidgets('offers to try again when offline with nothing cached', (
    tester,
  ) async {
    final network = FakeNetwork();
    await openForecast(tester, network);

    expect(find.text('No internet connection.'), findsOneWidget);

    network.online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Feels like 12°'), findsOneWidget);
  });

  testWidgets('refreshes an old report when pulled down', (tester) async {
    final network = FakeNetwork();
    await openForecast(
      tester,
      network,
      preferences: cachedWeather(const Duration(hours: 3)),
    );
    expect(find.text('Offline · updated 3 h ago'), findsOneWidget);

    network.online = true;
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 1000),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Updated just now · Open-Meteo'), findsOneWidget);
  });

  testWidgets('says when the spot does not exist', (tester) async {
    await pumpHookLog(tester, network: FakeNetwork());

    GoRouter.of(tester.element(find.byType(MapScreen)))
        .push(AppRoutes.spotWeather(99));
    await tester.pumpAndSettle();

    expect(find.text('Spot not found'), findsOneWidget);
  });
}
