import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/units.dart';
import '../../providers/settings_provider.dart';
import '../weather/weather_section.dart';
import 'about_section.dart';
import 'choice_setting.dart';

/// App settings: units, theme and information about the app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _UnitsSection(),
          SizedBox(height: 16),
          _ThemeSection(),
          SizedBox(height: 16),
          AboutSection(),
        ],
      ),
    );
  }
}

/// Choices for the weight, length and wind units.
class _UnitsSection extends StatelessWidget {
  const _UnitsSection();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final provider = context.read<SettingsProvider>();
    return WeatherSection(
      title: 'Units',
      child: Column(
        spacing: 16,
        children: [
          ChoiceSetting<WeightUnit>(
            label: 'Weight',
            values: WeightUnit.values,
            selected: settings.weightUnit,
            labelOf: (unit) => unit.symbol,
            onChanged: (unit) =>
                provider.update(settings.copyWith(weightUnit: unit)),
          ),
          ChoiceSetting<LengthUnit>(
            label: 'Length',
            values: LengthUnit.values,
            selected: settings.lengthUnit,
            labelOf: (unit) => unit.symbol,
            onChanged: (unit) =>
                provider.update(settings.copyWith(lengthUnit: unit)),
          ),
          ChoiceSetting<WindUnit>(
            label: 'Wind speed',
            values: WindUnit.values,
            selected: settings.windUnit,
            labelOf: (unit) => unit.symbol,
            onChanged: (unit) =>
                provider.update(settings.copyWith(windUnit: unit)),
          ),
        ],
      ),
    );
  }
}

/// Choice between the light, dark and system theme.
class _ThemeSection extends StatelessWidget {
  const _ThemeSection();

  /// Returns the label shown for a theme mode.
  static String _label(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    return WeatherSection(
      title: 'Appearance',
      child: ChoiceSetting<ThemeMode>(
        label: 'Theme',
        values: ThemeMode.values,
        selected: settings.themeMode,
        labelOf: _label,
        onChanged: (mode) => context.read<SettingsProvider>().update(
          settings.copyWith(themeMode: mode),
        ),
      ),
    );
  }
}
