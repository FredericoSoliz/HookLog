import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/app.dart';
import 'package:hooklog/data/repositories/catch_repository.dart';
import 'package:hooklog/data/repositories/settings_repository.dart';
import 'package:hooklog/data/repositories/spot_repository.dart';
import 'package:hooklog/data/services/location_service.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_location_service.dart';
import 'fake_photo_storage.dart';
import 'fake_weather.dart';

/// In-memory spot repository for widget tests.
class FakeSpotRepository implements SpotRepository {
  FakeSpotRepository([List<Spot> spots = const []]) : _spots = [...spots];

  final List<Spot> _spots;

  @override
  Future<List<Spot>> getAll() async => [..._spots];

  @override
  Future<Spot> insert(Spot spot) async {
    final saved = spot.copyWith(id: _spots.length + 1);
    _spots.add(saved);
    return saved;
  }

  @override
  Future<void> update(Spot spot) async {
    _spots[_spots.indexWhere((s) => s.id == spot.id)] = spot;
  }

  @override
  Future<void> delete(int id) async => _spots.removeWhere((s) => s.id == id);
}

/// In-memory catch repository for widget tests.
class FakeCatchRepository implements CatchRepository {
  FakeCatchRepository([List<CatchEntry> catches = const []])
    : _catches = [...catches];

  final List<CatchEntry> _catches;

  @override
  Future<List<CatchEntry>> getAll() async => [..._catches];

  @override
  Future<CatchEntry> insert(CatchEntry entry) async {
    final saved = entry.copyWith(id: _catches.length + 1);
    _catches.add(saved);
    return saved;
  }

  @override
  Future<void> update(CatchEntry entry) async {
    _catches[_catches.indexWhere((c) => c.id == entry.id)] = entry;
  }

  @override
  Future<void> delete(int id) async => _catches.removeWhere((c) => c.id == id);
}

/// In-memory settings repository for widget tests.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}

/// Pumps the whole app with in-memory repositories and waits for it to settle.
Future<SettingsProvider> pumpHookLog(
  WidgetTester tester, {
  List<Spot> spots = const [],
  List<CatchEntry> catches = const [],
  AppSettings settings = const AppSettings(),
  LocationService? locationService,
  FakeNetwork? network,
  FakePhotoStorage? photoStorage,
  Map<String, Object> preferences = const {},
}) async {
  final settingsProvider = SettingsProvider(FakeSettingsRepository(settings));
  await settingsProvider.load();
  SharedPreferences.setMockInitialValues(preferences);
  final weatherProvider = await createFakeWeatherProvider(
    network ?? FakeNetwork(),
  );
  await tester.pumpWidget(
    HookLogApp(
      spotRepository: FakeSpotRepository(spots),
      catchRepository: FakeCatchRepository(catches),
      settingsProvider: settingsProvider,
      weatherProvider: weatherProvider,
      locationService:
          locationService ??
          FakeLocationService.failing(LocationFailure.denied),
      photoStorage: photoStorage ?? FakePhotoStorage(),
    ),
  );
  await tester.pumpAndSettle();
  return settingsProvider;
}
