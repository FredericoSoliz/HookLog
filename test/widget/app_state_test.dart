import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/providers/spots_provider.dart';
import 'package:hooklog/screens/shell_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_repositories.dart';

/// Returns the theme mode currently used by the app.
ThemeMode currentThemeMode(WidgetTester tester) {
  return tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
}

void main() {
  testWidgets('uses the theme mode from the saved settings', (tester) async {
    await pumpHookLog(
      tester,
      settings: const AppSettings(themeMode: ThemeMode.dark),
    );

    expect(currentThemeMode(tester), ThemeMode.dark);
  });

  testWidgets('switches theme when the settings change', (tester) async {
    final settings = await pumpHookLog(tester);
    expect(currentThemeMode(tester), ThemeMode.system);

    await settings.update(
      settings.settings.copyWith(themeMode: ThemeMode.light),
    );
    await tester.pumpAndSettle();

    expect(currentThemeMode(tester), ThemeMode.light);
  });

  testWidgets('loads spots and catches when the app starts', (tester) async {
    await pumpHookLog(
      tester,
      spots: [
        Spot(
          id: 1,
          name: 'Aguda Beach',
          type: SpotType.beach,
          latitude: 41.05,
          longitude: -8.65,
          createdAt: DateTime.utc(2026, 11, 16),
        ),
      ],
      catches: [
        CatchEntry(
          id: 1,
          species: 'Sea bass',
          caughtAt: DateTime.utc(2026, 11, 16, 18),
          latitude: 41.05,
          longitude: -8.65,
        ),
      ],
    );

    final context = tester.element(find.byType(ShellScreen));
    expect(context.read<SpotsProvider>().spots, hasLength(1));
    expect(context.read<CatchesProvider>().catches, hasLength(1));
  });
}
