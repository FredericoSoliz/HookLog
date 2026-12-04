import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../screens/catches/catch_detail_screen.dart';
import '../screens/catches/catch_form_screen.dart';
import '../screens/catches/catches_screen.dart';
import '../screens/catches/location_picker_screen.dart';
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

  /// Path of the form that logs a new catch, optionally at a place or spot.
  static String newCatch({LatLng? position, int? spotId}) {
    final query = [
      if (position != null) ...[
        'lat=${position.latitude}',
        'lon=${position.longitude}',
      ],
      if (spotId != null) 'spotId=$spotId',
    ];
    return query.isEmpty ? '$catches/new' : '$catches/new?${query.join('&')}';
  }

  /// Path of the map where a catch location is picked, starting at [start].
  static String pickLocation(LatLng start) =>
      '$catches/pick-location?lat=${start.latitude}&lon=${start.longitude}';

  /// Path of the details screen of the catch with the given id.
  static String catchDetail(int id) => '$catches/$id';

  /// Path of the form that edits the catch with the given id.
  static String editCatch(int id) => '$catches/$id/edit';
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
                builder: (context, state) =>
                    const ScaffoldMessenger(child: MapScreen()),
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
                builder: (context, state) =>
                    const ScaffoldMessenger(child: CatchesScreen()),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => CatchFormScreen.create(
                      position: _optionalPositionFrom(
                        state.uri.queryParameters,
                      ),
                      spotId: int.tryParse(
                        state.uri.queryParameters['spotId'] ?? '',
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'pick-location',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => LocationPickerScreen(
                      initialPosition: _positionFrom(state.uri.queryParameters),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => CatchDetailScreen(
                      catchId: int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => CatchFormScreen.edit(
                      catchId: int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                ],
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
  return _optionalPositionFrom(query) ?? MapConstants.defaultCenter;
}

/// Reads the lat and lon query parameters, or returns null if missing.
LatLng? _optionalPositionFrom(Map<String, String> query) {
  final lat = double.tryParse(query['lat'] ?? '');
  final lon = double.tryParse(query['lon'] ?? '');
  if (lat == null || lon == null) return null;
  return LatLng(lat, lon);
}
