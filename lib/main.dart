import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'data/repositories/catch_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/spot_repository.dart';
import 'data/services/location_service.dart';
import 'providers/settings_provider.dart';

/// Opens local storage, loads the saved settings and starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();
  final prefs = await SharedPreferences.getInstance();

  final settingsProvider = SettingsProvider(LocalSettingsRepository(prefs));
  await settingsProvider.load();

  runApp(
    HookLogApp(
      spotRepository: LocalSpotRepository(database),
      catchRepository: LocalCatchRepository(database),
      settingsProvider: settingsProvider,
      locationService: GeolocatorLocationService(),
    ),
  );
}
