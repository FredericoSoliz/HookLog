import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/units.dart';
import '../../models/app_settings.dart';

/// Loads and saves the user settings.
abstract class SettingsRepository {
  /// Returns the saved settings, or the defaults if nothing was saved.
  Future<AppSettings> load();

  /// Saves the given settings.
  Future<void> save(AppSettings settings);
}

/// Settings repository that stores values in shared_preferences.
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String weightUnitKey = 'weight_unit';
  static const String lengthUnitKey = 'length_unit';
  static const String windUnitKey = 'wind_unit';
  static const String themeModeKey = 'theme_mode';

  /// Reads each preference, falling back to the default when missing or invalid.
  @override
  Future<AppSettings> load() async {
    const defaults = AppSettings();
    return AppSettings(
      weightUnit: _read(WeightUnit.values, weightUnitKey, defaults.weightUnit),
      lengthUnit: _read(LengthUnit.values, lengthUnitKey, defaults.lengthUnit),
      windUnit: _read(WindUnit.values, windUnitKey, defaults.windUnit),
      themeMode: _read(ThemeMode.values, themeModeKey, defaults.themeMode),
    );
  }

  /// Stores each preference by its enum name.
  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(weightUnitKey, settings.weightUnit.name);
    await _prefs.setString(lengthUnitKey, settings.lengthUnit.name);
    await _prefs.setString(windUnitKey, settings.windUnit.name);
    await _prefs.setString(themeModeKey, settings.themeMode.name);
  }

  /// Returns the enum value saved under [key], or [fallback] if there is none.
  T _read<T extends Enum>(List<T> values, String key, T fallback) {
    final name = _prefs.getString(key);
    return values.asNameMap()[name] ?? fallback;
  }
}
