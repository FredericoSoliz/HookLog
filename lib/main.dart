import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'data/repositories/catch_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/spot_repository.dart';
import 'data/repositories/weather_cache.dart';
import 'data/services/location_service.dart';
import 'data/services/marine_service.dart';
import 'data/services/past_weather_service.dart';
import 'data/services/photo_storage.dart';
import 'data/services/weather_service.dart';
import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';

/// Opens local storage, loads the saved settings and starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();
  final prefs = await SharedPreferences.getInstance();
  final photosDirectory = await LocalPhotoStorage.openDirectory();

  final settingsProvider = SettingsProvider(LocalSettingsRepository(prefs));
  await settingsProvider.load();

  runApp(
    HookLogApp(
      spotRepository: LocalSpotRepository(database),
      catchRepository: LocalCatchRepository(database),
      settingsProvider: settingsProvider,
      weatherProvider: WeatherProvider(
        weatherService: WeatherService(),
        marineService: MarineService(),
        cache: WeatherCache(prefs),
        pastWeatherService: PastWeatherService(),
      ),
      locationService: GeolocatorLocationService(),
      photoStorage: LocalPhotoStorage(photosDirectory),
    ),
  );
}
