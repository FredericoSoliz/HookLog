import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../screens/catches/catches_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/spots/spot_form_screen.dart';
import '../screens/stats/stats_screen.dart';
import '../screens/weather/weather_screen.dart';
import 'constants.dart';

/// Paths of the app routes.
class AppRoutes {
  AppRoutes._();

  static const String map = '/map';
  static const String catches = '/catches';
  static const String stats = '/stats';
  static const String settings = '/settings';

  /// Path of the form that creates a spot at the given position.
  static String newSpot(LatLng position) =>
      '$map/spots/new?lat=${position.latitude}&lon=${position.longitude}';

  /// Path of the form that edits the spot with the given id.
  static String editSpot(int id) => '$map/spots/$id/edit';

  /// Path of the forecast screen of the spot with the given id.
  static String spotWeather(int id) => '$map/spots/$id/weather';
}

/// Creates the router with one branch per bottom navigation tab.
GoRouter createRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.map,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const MapScreen(),
                routes: [
                  GoRoute(
                    path: 'spots/new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => SpotFormScreen.create(
                      position: _positionFrom(state.uri.queryParameters),
                    ),
                  ),
                  GoRoute(
                    path: 'spots/:id/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => SpotFormScreen.edit(
                      spotId: int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                  GoRoute(
                    path: 'spots/:id/weather',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => WeatherScreen(
                      spotId: int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.catches,
                builder: (context, state) => const CatchesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Reads the lat and lon query parameters, using the map center if missing.
LatLng _positionFrom(Map<String, String> query) {
  final lat = double.tryParse(query['lat'] ?? '');
  final lon = double.tryParse(query['lon'] ?? '');
  if (lat == null || lon == null) return MapConstants.defaultCenter;
  return LatLng(lat, lon);
}
