import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/screens/spots/spot_form_screen.dart';

import '../helpers/fake_repositories.dart';

void main() {
  testWidgets('shows a hint when there are no spots yet', (tester) async {
    await pumpHookLog(tester);

    expect(find.text('Long-press the map to add a spot'), findsOneWidget);
  });

  testWidgets('hides the hint once there are spots', (tester) async {
    await pumpHookLog(
      tester,
      spots: [
        Spot(
          id: 1,
          name: 'Aguda',
          type: SpotType.beach,
          latitude: 41.05,
          longitude: -8.65,
          createdAt: DateTime.utc(2026, 11, 16),
        ),
      ],
    );

    expect(find.text('Long-press the map to add a spot'), findsNothing);
  });

  testWidgets('long-press opens the new spot form over the tabs', (
    tester,
  ) async {
    await pumpHookLog(tester);

    await tester.longPress(find.byType(FlutterMap));
    await tester.pumpAndSettle();

    expect(find.byType(SpotFormScreen), findsOneWidget);
    expect(find.text('New spot'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('saving a new spot returns to the map with a message', (
    tester,
  ) async {
    await pumpHookLog(tester);

    await tester.longPress(find.byType(FlutterMap));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Aguda');
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotFormScreen), findsNothing);
    expect(find.text('Spot saved'), findsOneWidget);
    expect(find.text('Long-press the map to add a spot'), findsNothing);
  });
}
