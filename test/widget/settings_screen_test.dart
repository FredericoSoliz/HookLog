import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/constants.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/providers/settings_provider.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/screen_size.dart';

/// Pumps the app and opens the Settings tab.
Future<SettingsProvider> openSettings(
  WidgetTester tester, {
  AppSettings settings = const AppSettings(),
  List<CatchEntry> catches = const [],
}) async {
  useTallScreen(tester);
  final provider = await pumpHookLog(
    tester,
    settings: settings,
    catches: catches,
  );
  await tester.tap(find.text('Settings').last);
  await tester.pumpAndSettle();
  return provider;
}

/// Taps the segment with the given label.
Future<void> chooseSegment(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Returns the value selected in the segmented button of type [T].
T selectedValue<T>(WidgetTester tester) {
  return tester
      .widget<SegmentedButton<T>>(find.byType(SegmentedButton<T>))
      .selected
      .single;
}

/// Returns the brightness of the theme in use.
Brightness currentBrightness(WidgetTester tester) {
  return Theme.of(tester.element(find.text('Appearance'))).brightness;
}

void main() {
  testWidgets('shows the saved settings', (tester) async {
    await openSettings(
      tester,
      settings: const AppSettings(
        weightUnit: WeightUnit.lb,
        windUnit: WindUnit.knots,
        themeMode: ThemeMode.dark,
      ),
    );

    expect(selectedValue<WeightUnit>(tester), WeightUnit.lb);
    expect(selectedValue<LengthUnit>(tester), LengthUnit.cm);
    expect(selectedValue<WindUnit>(tester), WindUnit.knots);
    expect(selectedValue<ThemeMode>(tester), ThemeMode.dark);
  });

  testWidgets('changes and saves each unit', (tester) async {
    final provider = await openSettings(tester);

    await chooseSegment(tester, 'lb');
    await chooseSegment(tester, 'in');
    await chooseSegment(tester, 'kn');

    expect(provider.settings.weightUnit, WeightUnit.lb);
    expect(provider.settings.lengthUnit, LengthUnit.inch);
    expect(provider.settings.windUnit, WindUnit.knots);
    expect(selectedValue<WeightUnit>(tester), WeightUnit.lb);
  });

  testWidgets('uses the new unit in the other tabs', (tester) async {
    await openSettings(
      tester,
      catches: [
        CatchEntry(
          id: 1,
          species: 'Sea bass',
          caughtAt: DateTime.now().toUtc(),
          latitude: 41.05,
          longitude: -8.65,
          weightKg: 2,
        ),
      ],
    );

    await chooseSegment(tester, 'lb');
    await tester.tap(find.text('Catches').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('4.41 lb'), findsWidgets);
  });

  testWidgets('switches between light and dark theme', (tester) async {
    final provider = await openSettings(
      tester,
      settings: const AppSettings(themeMode: ThemeMode.light),
    );
    expect(currentBrightness(tester), Brightness.light);

    await chooseSegment(tester, 'Dark');

    expect(provider.settings.themeMode, ThemeMode.dark);
    expect(currentBrightness(tester), Brightness.dark);

    await chooseSegment(tester, 'System');
    expect(provider.settings.themeMode, ThemeMode.system);
  });

  testWidgets('shows the version and opens the licenses', (tester) async {
    await openSettings(tester);

    expect(find.text('Version ${AppConstants.appVersion}'), findsOneWidget);
    expect(find.text('Open-Meteo'), findsOneWidget);

    await tester.tap(find.text('Open-source licenses'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });
}
