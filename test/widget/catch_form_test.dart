import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooklog/core/constants.dart';
import 'package:hooklog/core/router.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/weather_snapshot.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/screens/catches/catch_form_screen.dart';
import 'package:hooklog/screens/catches/catches_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/screen_size.dart';

final CatchEntry seaBass = CatchEntry(
  id: 1,
  species: 'Sea bass',
  weightKg: 1.5,
  lengthCm: 48,
  bait: 'Sardine',
  technique: FishingTechnique.surfcasting,
  caughtAt: DateTime.utc(2026, 11, 20, 18, 30),
  latitude: 41.05,
  longitude: -8.65,
  photoFile: 'bass.jpg',
  weather: const WeatherSnapshot(
    temperatureC: 14,
    windSpeedKmh: 10,
    windDirectionDeg: 90,
    pressureHpa: 1020,
    weatherCode: 2,
    waveHeightM: 1.2,
  ),
);

/// Returns the catches provider of the running app.
CatchesProvider catchesOf(WidgetTester tester) {
  return tester.element(find.byType(Navigator).first).read<CatchesProvider>();
}

/// Pumps the app, goes to the Catches tab and opens the new catch form.
Future<void> openNewForm(
  WidgetTester tester, {
  List<CatchEntry> catches = const [],
  AppSettings settings = const AppSettings(),
}) async {
  useTallScreen(tester);
  await pumpHookLog(tester, catches: catches, settings: settings);
  await tester.tap(find.text('Catches').last);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FloatingActionButton, 'Log catch'));
  await tester.pumpAndSettle();
}

/// Types [text] into the form field with the given label.
Future<void> enterField(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
  await tester.pump();
}

/// Taps the Save button of the form and waits for the result.
Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Save'));
  await tester.pumpAndSettle();
}

void main() {
  group('new catch', () {
    testWidgets('opens from the Catches tab', (tester) async {
      await openNewForm(tester);

      expect(find.byType(CatchFormScreen), findsOneWidget);
      expect(find.text('New catch'), findsOneWidget);
    });

    testWidgets('asks for the species before saving', (tester) async {
      await openNewForm(tester);

      await tapSave(tester);

      expect(find.text('Enter the species.'), findsOneWidget);
      expect(catchesOf(tester).catches, isEmpty);
    });

    testWidgets('rejects a negative weight', (tester) async {
      await openNewForm(tester);

      await enterField(tester, 'Species *', 'Sea bass');
      await enterField(tester, 'Weight (kg)', '-2');
      await tapSave(tester);

      expect(find.text('Must be greater than zero.'), findsOneWidget);
      expect(catchesOf(tester).catches, isEmpty);
    });

    testWidgets('saves the catch and goes back to the list', (tester) async {
      await openNewForm(tester);

      await enterField(tester, 'Species *', '  Sea bass ');
      await enterField(tester, 'Weight (kg)', '1,5');
      await enterField(tester, 'Length (cm)', '48');
      await enterField(tester, 'Bait', 'Sardine');
      await tester.tap(find.text('Released'));
      await tester.pump();
      await tapSave(tester);

      expect(find.byType(CatchesScreen), findsOneWidget);
      expect(find.text('Catch saved'), findsOneWidget);
      final saved = catchesOf(tester).catches.single;
      expect(saved.species, 'Sea bass');
      expect(saved.weightKg, 1.5);
      expect(saved.lengthCm, 48);
      expect(saved.bait, 'Sardine');
      expect(saved.released, isTrue);
      expect(saved.notes, isNull);
      expect(saved.latitude, MapConstants.defaultCenter.latitude);
      expect(saved.caughtAt.isUtc, isTrue);
    });

    testWidgets('stores the weight and length in metric', (tester) async {
      await openNewForm(
        tester,
        settings: const AppSettings(
          weightUnit: WeightUnit.lb,
          lengthUnit: LengthUnit.inch,
        ),
      );

      await enterField(tester, 'Species *', 'Sea bass');
      await enterField(tester, 'Weight (lb)', '2');
      await enterField(tester, 'Length (in)', '10');
      await tapSave(tester);

      final saved = catchesOf(tester).catches.single;
      expect(saved.weightKg, closeTo(0.907, 0.001));
      expect(saved.lengthCm, closeTo(25.4, 0.001));
    });

    testWidgets('suggests species already logged', (tester) async {
      await openNewForm(tester, catches: [seaBass]);

      await enterField(tester, 'Species *', 'bass');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sea bass').last);
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(catchesOf(tester).catches.first.species, 'Sea bass');
    });
  });

  group('edit catch', () {
    /// Pumps the app with the sample catch and opens its edit form.
    Future<void> openEditForm(WidgetTester tester, int id) async {
      useTallScreen(tester);
      await pumpHookLog(tester, catches: [seaBass]);
      GoRouter.of(tester.element(find.byType(Navigator).last))
          .push(AppRoutes.editCatch(id));
      await tester.pumpAndSettle();
    }

    testWidgets('fills the form with the catch', (tester) async {
      await openEditForm(tester, 1);

      expect(find.text('Edit catch'), findsOneWidget);
      expect(find.text('Sea bass'), findsOneWidget);
      expect(find.text('1.5'), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(find.text('Sardine'), findsOneWidget);
      expect(find.text('Surfcasting'), findsOneWidget);
    });

    testWidgets('saves the changes and keeps photo and weather', (
      tester,
    ) async {
      await openEditForm(tester, 1);

      await enterField(tester, 'Weight (kg)', '2');
      await enterField(tester, 'Bait', '');
      await tapSave(tester);

      final saved = catchesOf(tester).findById(1)!;
      expect(saved.weightKg, 2);
      expect(saved.bait, isNull);
      expect(saved.photoFile, 'bass.jpg');
      expect(saved.weather?.waveHeightM, 1.2);
      expect(saved.caughtAt, seaBass.caughtAt);
    });

    testWidgets('says when the catch does not exist', (tester) async {
      await openEditForm(tester, 99);

      expect(find.text('Catch not found'), findsOneWidget);
    });
  });
}
