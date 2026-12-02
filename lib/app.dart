import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'data/repositories/catch_repository.dart';
import 'data/repositories/spot_repository.dart';
import 'data/services/location_service.dart';
import 'providers/catches_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/spots_provider.dart';
import 'providers/weather_provider.dart';

/// Root widget that provides the app state, services, theme and router.
class HookLogApp extends StatefulWidget {
  const HookLogApp({
    super.key,
    required this.spotRepository,
    required this.catchRepository,
    required this.settingsProvider,
    required this.weatherProvider,
    required this.locationService,
  });

  final SpotRepository spotRepository;
  final CatchRepository catchRepository;
  final SettingsProvider settingsProvider;
  final WeatherProvider weatherProvider;
  final LocationService locationService;

  @override
  State<HookLogApp> createState() => _HookLogAppState();
}

class _HookLogAppState extends State<HookLogApp> {
  final GoRouter _router = createRouter();

  /// Releases the router when the app is closed.
  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocationService>.value(value: widget.locationService),
        ChangeNotifierProvider.value(value: widget.settingsProvider),
        ChangeNotifierProvider.value(value: widget.weatherProvider),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => SpotsProvider(widget.spotRepository)..load(),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => CatchesProvider(widget.catchRepository)..load(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) => MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.settings.themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
