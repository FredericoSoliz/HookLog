import 'package:flutter/foundation.dart';

import '../data/repositories/settings_repository.dart';
import '../models/app_settings.dart';

/// App state with the user's units and theme preferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository);

  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;

  /// Loads the saved settings from the repository.
  Future<void> load() async {
    _settings = await _repository.load();
    notifyListeners();
  }

  /// Applies new settings right away and saves them.
  Future<void> update(AppSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _repository.save(settings);
  }
}
