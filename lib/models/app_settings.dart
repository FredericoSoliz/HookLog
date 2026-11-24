import 'package:flutter/material.dart';

import '../core/utils/units.dart';

/// User preferences for units and theme.
class AppSettings {
  const AppSettings({
    this.weightUnit = WeightUnit.kg,
    this.lengthUnit = LengthUnit.cm,
    this.windUnit = WindUnit.kmh,
    this.themeMode = ThemeMode.system,
  });

  final WeightUnit weightUnit;
  final LengthUnit lengthUnit;
  final WindUnit windUnit;
  final ThemeMode themeMode;

  /// Returns a copy of the settings with the given fields replaced.
  AppSettings copyWith({
    WeightUnit? weightUnit,
    LengthUnit? lengthUnit,
    WindUnit? windUnit,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      weightUnit: weightUnit ?? this.weightUnit,
      lengthUnit: lengthUnit ?? this.lengthUnit,
      windUnit: windUnit ?? this.windUnit,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
