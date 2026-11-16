import 'package:go_router/go_router.dart';

import '../screens/catches/catches_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/stats/stats_screen.dart';

/// Paths of the app routes.
class AppRoutes {
  AppRoutes._();

  static const String map = '/map';
  static const String catches = '/catches';
  static const String stats = '/stats';
  static const String settings = '/settings';
}

/// Creates the router with one branch per bottom navigation tab.
GoRouter createRouter() {
  return GoRouter(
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
