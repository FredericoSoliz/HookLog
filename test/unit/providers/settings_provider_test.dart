import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/data/repositories/settings_repository.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/providers/settings_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'settings_provider_test.mocks.dart';

@GenerateMocks([SettingsRepository])
void main() {
  late MockSettingsRepository repository;
  late SettingsProvider provider;

  setUp(() {
    repository = MockSettingsRepository();
    provider = SettingsProvider(repository);
  });

  test('starts with the default settings', () {
    expect(provider.settings.weightUnit, WeightUnit.kg);
    expect(provider.settings.themeMode, ThemeMode.system);
  });

  test('load replaces the settings with the saved ones', () async {
    when(repository.load())
        .thenAnswer((_) async => const AppSettings(themeMode: ThemeMode.dark));
    var notified = false;
    provider.addListener(() => notified = true);

    await provider.load();

    expect(provider.settings.themeMode, ThemeMode.dark);
    expect(notified, isTrue);
  });

  test('update applies the new settings and saves them', () async {
    const updated = AppSettings(windUnit: WindUnit.knots);
    when(repository.save(updated)).thenAnswer((_) async {});

    await provider.update(updated);

    expect(provider.settings.windUnit, WindUnit.knots);
    verify(repository.save(updated)).called(1);
  });
}
