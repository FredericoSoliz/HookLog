import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults to metric units and system theme', () {
      const settings = AppSettings();
      expect(settings.weightUnit, WeightUnit.kg);
      expect(settings.lengthUnit, LengthUnit.cm);
      expect(settings.windUnit, WindUnit.kmh);
      expect(settings.themeMode, ThemeMode.system);
    });

    test('copyWith replaces only the given fields', () {
      final updated = const AppSettings().copyWith(
        weightUnit: WeightUnit.lb,
        themeMode: ThemeMode.dark,
      );
      expect(updated.weightUnit, WeightUnit.lb);
      expect(updated.themeMode, ThemeMode.dark);
      expect(updated.lengthUnit, LengthUnit.cm);
      expect(updated.windUnit, WindUnit.kmh);
    });
  });
}
