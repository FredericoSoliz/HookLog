import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooklog/data/services/photo_storage.dart';
import 'package:hooklog/core/router.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/data/services/location_service.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/fishing_technique.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/models/weather_snapshot.dart';
import 'package:hooklog/providers/catches_provider.dart';
import 'package:hooklog/screens/catches/catch_form_screen.dart';
import 'package:hooklog/screens/catches/catches_screen.dart';
import 'package:hooklog/screens/catches/location_picker_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:provider/provider.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/fake_photo_storage.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/fake_weather.dart';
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

const LatLng here = LatLng(41.0505, -8.656);

final Spot granja = Spot(
  id: 4,
  name: 'Granja Pier',
  type: SpotType.pier,
  latitude: 41.03,
  longitude: -8.64,
  createdAt: DateTime.utc(2026, 11, 16),
);

/// Pumps the app, goes to the Catches tab and opens the new catch form.
Future<void> openNewForm(
  WidgetTester tester, {
  List<CatchEntry> catches = const [],
  List<Spot> spots = const [],
  AppSettings settings = const AppSettings(),
  LocationService? locationService,
  FakeNetwork? network,
  FakePhotoStorage? photoStorage,
}) async {
  useTallScreen(tester);
  await pumpHookLog(
    tester,
    catches: catches,
    spots: spots,
    settings: settings,
    locationService: locationService ?? FakeLocationService.at(here),
    network: network,
    photoStorage: photoStorage,
  );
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

    testWidgets('clears an error as soon as the field is fixed', (
      tester,
    ) async {
      await openNewForm(tester);

      await enterField(tester, 'Weight (kg)', '-2');
      expect(find.text('Must be greater than zero.'), findsNothing);

      await tapSave(tester);
      expect(find.text('Enter the species.'), findsOneWidget);

      await enterField(tester, 'Species *', 'Sea bass');
      await enterField(tester, 'Weight (kg)', '2');
      expect(find.text('Enter the species.'), findsNothing);
      expect(find.text('Must be greater than zero.'), findsNothing);
    });

    testWidgets('closes the keyboard before choosing the date', (tester) async {
      await openNewForm(tester);

      await tester.showKeyboard(
        find.widgetWithText(TextFormField, 'Weight (kg)'),
      );
      await tester.tap(find.text('Date and time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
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
      expect(saved.latitude, here.latitude);
      expect(saved.spotId, isNull);
      expect(saved.caughtAt.isUtc, isTrue);
      expect(saved.weather, isNull);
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

  group('location', () {
    testWidgets('starts at the current position', (tester) async {
      await openNewForm(tester);

      expect(find.text('41.05050, -8.65600'), findsOneWidget);
    });

    testWidgets('asks for a location when it cannot be found', (tester) async {
      await openNewForm(
        tester,
        locationService: FakeLocationService.failing(LocationFailure.denied),
      );
      expect(find.text('Not chosen yet'), findsOneWidget);

      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      expect(find.text('Choose where you caught it.'), findsOneWidget);
      expect(catchesOf(tester).catches, isEmpty);
    });

    testWidgets('links the catch to a chosen spot', (tester) async {
      await openNewForm(tester, spots: [granja]);

      await tester.tap(find.widgetWithText(ActionChip, 'Spot'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Granja Pier'));
      await tester.pumpAndSettle();

      expect(find.text('Granja Pier'), findsOneWidget);
      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      final saved = catchesOf(tester).catches.single;
      expect(saved.spotId, granja.id);
      expect(saved.latitude, granja.latitude);
    });

    testWidgets('keeps the chosen spot when the GPS answers later', (
      tester,
    ) async {
      final gps = FakeLocationService.at(here);
      useTallScreen(tester);
      await pumpHookLog(tester, spots: [granja], locationService: gps);
      await tester.tap(find.text('Catches').last);
      await tester.pumpAndSettle();
      gps.pending = Completer<void>();
      await tester.tap(find.widgetWithText(FloatingActionButton, 'Log catch'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.widgetWithText(ActionChip, 'Spot'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Granja Pier'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      gps.pending!.complete();
      await tester.pumpAndSettle();
      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      final saved = catchesOf(tester).catches.single;
      expect(saved.spotId, granja.id);
      expect(saved.latitude, granja.latitude);
    });

    testWidgets('disables the spot choice when there are no spots', (
      tester,
    ) async {
      await openNewForm(tester);

      final chip = tester.widget<ActionChip>(
        find.widgetWithText(ActionChip, 'Spot'),
      );
      expect(chip.onPressed, isNull);
    });

    testWidgets('picks the location on the map', (tester) async {
      await openNewForm(
        tester,
        locationService: FakeLocationService.failing(LocationFailure.denied),
      );

      await tester.tap(find.widgetWithText(ActionChip, 'On map'));
      await tester.pumpAndSettle();
      expect(find.byType(LocationPickerScreen), findsOneWidget);

      await tester.tap(find.text('Use this location'));
      await tester.pumpAndSettle();

      expect(find.byType(CatchFormScreen), findsOneWidget);
      expect(find.text('41.15000, -8.68000'), findsOneWidget);
    });
  });

  group('weather', () {
    testWidgets('saves the current weather with a new catch', (tester) async {
      await openNewForm(tester, network: FakeNetwork()..online = true);

      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      final weather = catchesOf(tester).catches.single.weather;
      expect(weather?.temperatureC, 11.9);
      expect(weather?.waveHeightM, 1.68);
    });

    testWidgets('fetches the past weather when the place changes', (
      tester,
    ) async {
      useTallScreen(tester);
      final oldCatch = CatchEntry(
        id: 2,
        species: 'Sea bream',
        caughtAt: DateTime.now().toUtc().subtract(const Duration(days: 3)),
        latitude: 41.05,
        longitude: -8.65,
      );
      await pumpHookLog(
        tester,
        catches: [oldCatch],
        spots: [granja],
        network: FakeNetwork()..online = true,
      );
      GoRouter.of(tester.element(find.byType(Navigator).last))
          .push(AppRoutes.editCatch(2));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ActionChip, 'Spot'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Granja Pier'));
      await tester.pumpAndSettle();
      await tapSave(tester);

      final weather = catchesOf(tester).findById(2)!.weather;
      expect(weather?.temperatureC, 16.3);
      expect(weather?.waveHeightM, 2.44);
    });

    testWidgets('saves the catch without weather when offline', (tester) async {
      await openNewForm(tester);

      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      expect(catchesOf(tester).catches.single.weather, isNull);
    });
  });

  group('edit catch', () {
    /// Pumps the app with the sample catch and opens its edit form.
    Future<void> openEditForm(
      WidgetTester tester,
      int id, {
      FakePhotoStorage? photoStorage,
    }) async {
      useTallScreen(tester);
      await pumpHookLog(tester, catches: [seaBass], photoStorage: photoStorage);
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

    testWidgets('deletes the old photo when it is replaced', (tester) async {
      final photos = FakePhotoStorage()..nextPhoto = 'catch_2.jpg';
      await openEditForm(tester, 1, photoStorage: photos);

      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
      expect(photos.deleted, isEmpty);
      await tapSave(tester);

      expect(catchesOf(tester).findById(1)!.photoFile, 'catch_2.jpg');
      expect(photos.deleted, ['bass.jpg']);
    });

    testWidgets('removes the photo from the catch', (tester) async {
      final photos = FakePhotoStorage();
      await openEditForm(tester, 1, photoStorage: photos);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(catchesOf(tester).findById(1)!.photoFile, isNull);
      expect(photos.deleted, ['bass.jpg']);
    });

    testWidgets('keeps the old photo when leaving without saving', (
      tester,
    ) async {
      final photos = FakePhotoStorage();
      await openEditForm(tester, 1, photoStorage: photos);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(catchesOf(tester).findById(1)!.photoFile, 'bass.jpg');
      expect(photos.deleted, isEmpty);
    });
  });

  group('photo', () {
    testWidgets('saves a photo taken with the camera', (tester) async {
      final photos = FakePhotoStorage()..nextPhoto = 'catch_1.jpg';
      await openNewForm(tester, photoStorage: photos);
      expect(find.text('No photo'), findsOneWidget);
      expect(find.text('Remove'), findsNothing);

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(photos.requests, [ImageSource.camera]);
      expect(find.text('Remove'), findsOneWidget);

      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      expect(catchesOf(tester).catches.single.photoFile, 'catch_1.jpg');
      expect(photos.deleted, isEmpty);
    });

    testWidgets('keeps the form usable when the camera is denied', (
      tester,
    ) async {
      final photos = FakePhotoStorage()
        ..failure = const PhotoException('Camera permission was denied.');
      await openNewForm(tester, photoStorage: photos);

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission was denied.'), findsOneWidget);

      await enterField(tester, 'Species *', 'Sea bass');
      await tapSave(tester);

      expect(catchesOf(tester).catches.single.photoFile, isNull);
    });

    testWidgets('does nothing when the user cancels', (tester) async {
      final photos = FakePhotoStorage();
      await openNewForm(tester, photoStorage: photos);

      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();

      expect(photos.requests, [ImageSource.gallery]);
      expect(find.text('No photo'), findsOneWidget);
    });

    testWidgets('deletes a new photo that is replaced', (tester) async {
      final photos = FakePhotoStorage()..nextPhoto = 'catch_1.jpg';
      await openNewForm(tester, photoStorage: photos);

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      photos.nextPhoto = 'catch_2.jpg';
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();

      expect(photos.deleted, ['catch_1.jpg']);
    });

    testWidgets('deletes the new photo when leaving without saving', (
      tester,
    ) async {
      final photos = FakePhotoStorage()..nextPhoto = 'catch_1.jpg';
      await openNewForm(tester, photoStorage: photos);

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(catchesOf(tester).catches, isEmpty);
      expect(photos.deleted, ['catch_1.jpg']);
    });
  });
}
