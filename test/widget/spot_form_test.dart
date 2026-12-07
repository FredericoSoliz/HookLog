import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/repositories/spot_repository.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/providers/spots_provider.dart';
import 'package:hooklog/screens/spots/spot_form_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_repositories.dart';

const LatLng aguda = LatLng(41.0505, -8.656);

/// Spot repository whose writes always fail.
class FailingSpotRepository extends FakeSpotRepository {
  @override
  Future<Spot> insert(Spot spot) async => throw Exception('disk full');
}

/// Holds the result returned when the form screen closes.
class FormResult {
  bool? value;
}

/// Pumps a page that opens [form] and records what it returns.
Future<SpotsProvider> pumpForm(
  WidgetTester tester,
  Widget form, {
  SpotRepository? repository,
  List<Spot> spots = const [],
  FormResult? result,
}) async {
  final provider = SpotsProvider(repository ?? FakeSpotRepository(spots));
  await provider.load();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final value = await Navigator.of(context)
                      .push<bool>(MaterialPageRoute(builder: (_) => form));
                  result?.value = value;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return provider;
}

/// Taps the Save button of the form and waits for the result.
Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Save'));
  await tester.pumpAndSettle();
}

void main() {
  group('new spot', () {
    testWidgets('shows the title and the chosen position', (tester) async {
      await pumpForm(tester, const SpotFormScreen.create(position: aguda));

      expect(find.text('New spot'), findsOneWidget);
      expect(find.text('41.05050, -8.65600'), findsOneWidget);
    });

    testWidgets('asks for a name before saving', (tester) async {
      final provider = await pumpForm(
        tester,
        const SpotFormScreen.create(position: aguda),
      );

      await tapSave(tester);

      expect(find.text('Enter a name for the spot.'), findsOneWidget);
      expect(provider.spots, isEmpty);
    });

    testWidgets('clears the name error once a name is typed', (tester) async {
      await pumpForm(tester, const SpotFormScreen.create(position: aguda));

      await tapSave(tester);
      expect(find.text('Enter a name for the spot.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Aguda');
      await tester.pump();
      expect(find.text('Enter a name for the spot.'), findsNothing);
    });

    testWidgets('rejects names that are too long', (tester) async {
      await pumpForm(tester, const SpotFormScreen.create(position: aguda));

      await tester.enterText(find.byType(TextFormField).first, 'a' * 61);
      await tapSave(tester);

      expect(find.textContaining('at most 60'), findsOneWidget);
    });

    testWidgets('saves the spot and returns true', (tester) async {
      final result = FormResult();
      final provider = await pumpForm(
        tester,
        const SpotFormScreen.create(position: aguda),
        result: result,
      );

      await tester.enterText(find.byType(TextFormField).first, '  Aguda  ');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Pier'));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tapSave(tester);

      final saved = provider.spots.single;
      expect(saved.name, 'Aguda');
      expect(saved.type, SpotType.pier);
      expect(saved.isFavorite, isTrue);
      expect(saved.notes, isNull);
      expect(saved.latitude, aguda.latitude);
      expect(result.value, isTrue);
      expect(find.byType(SpotFormScreen), findsNothing);
    });

    testWidgets('stays open and warns when saving fails', (tester) async {
      await pumpForm(
        tester,
        const SpotFormScreen.create(position: aguda),
        repository: FailingSpotRepository(),
      );

      await tester.enterText(find.byType(TextFormField).first, 'Aguda');
      await tapSave(tester);

      expect(find.byType(SpotFormScreen), findsOneWidget);
      expect(find.text('Could not save the spot. Try again.'), findsOneWidget);
    });
  });

  group('edit spot', () {
    final existing = Spot(
      id: 1,
      name: 'Granja',
      type: SpotType.beach,
      latitude: 41.04,
      longitude: -8.65,
      notes: 'Rocks at low tide',
      createdAt: DateTime.utc(2026, 11, 1),
    );

    testWidgets('fills the form with the spot', (tester) async {
      await pumpForm(
        tester,
        const SpotFormScreen.edit(spotId: 1),
        spots: [existing],
      );

      expect(find.text('Edit spot'), findsOneWidget);
      expect(find.text('Granja'), findsOneWidget);
      expect(find.text('Rocks at low tide'), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Beach'),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('saves changes and keeps id and creation date', (tester) async {
      final provider = await pumpForm(
        tester,
        const SpotFormScreen.edit(spotId: 1),
        spots: [existing],
      );

      await tester.enterText(find.byType(TextFormField).first, 'Granja Pier');
      await tapSave(tester);

      final updated = provider.findById(1)!;
      expect(updated.name, 'Granja Pier');
      expect(updated.createdAt, existing.createdAt);
      expect(updated.notes, 'Rocks at low tide');
    });

    testWidgets('shows a message when the spot does not exist', (tester) async {
      await pumpForm(tester, const SpotFormScreen.edit(spotId: 99));

      expect(find.text('Spot not found'), findsOneWidget);
    });
  });
}
