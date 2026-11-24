import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/data/repositories/settings_repository.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Creates a repository backed by in-memory preferences with [values].
Future<LocalSettingsRepository> createRepository([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return LocalSettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  group('LocalSettingsRepository', () {
    test('returns defaults when nothing is saved', () async {
      final repository = await createRepository();
      final settings = await repository.load();
      expect(settings.weightUnit, WeightUnit.kg);
      expect(settings.themeMode, ThemeMode.system);
    });

    test('loads the settings that were saved', () async {
      final repository = await createRepository();
      await repository.save(
        const AppSettings(
          weightUnit: WeightUnit.lb,
          lengthUnit: LengthUnit.inch,
          windUnit: WindUnit.knots,
          themeMode: ThemeMode.dark,
        ),
      );

      final settings = await repository.load();
      expect(settings.weightUnit, WeightUnit.lb);
      expect(settings.lengthUnit, LengthUnit.inch);
      expect(settings.windUnit, WindUnit.knots);
      expect(settings.themeMode, ThemeMode.dark);
    });

    test('stores each value by its enum name', () async {
      final repository = await createRepository();
      await repository.save(const AppSettings(windUnit: WindUnit.knots));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LocalSettingsRepository.windUnitKey), 'knots');
      expect(prefs.getString(LocalSettingsRepository.themeModeKey), 'system');
    });

    test('falls back to the default for an invalid saved value', () async {
      final repository = await createRepository({
        LocalSettingsRepository.weightUnitKey: 'stone',
        LocalSettingsRepository.lengthUnitKey: 'inch',
      });

      final settings = await repository.load();
      expect(settings.weightUnit, WeightUnit.kg);
      expect(settings.lengthUnit, LengthUnit.inch);
    });
  });
}
