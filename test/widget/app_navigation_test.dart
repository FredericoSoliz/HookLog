import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';

/// Taps the bottom navigation destination with the given label.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the map tab with four destinations', (tester) async {
    await pumpHookLog(tester);

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.byType(FlutterMap), findsOneWidget);
  });

  testWidgets('switches screens when tapping each tab', (tester) async {
    await pumpHookLog(tester);

    await tapTab(tester, 'Catches');
    expect(find.text('No catches yet'), findsOneWidget);

    await tapTab(tester, 'Stats');
    expect(find.widgetWithText(AppBar, 'Stats'), findsOneWidget);

    await tapTab(tester, 'Settings');
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);

    await tapTab(tester, 'Map');
    expect(find.byType(FlutterMap), findsOneWidget);
  });

  testWidgets('highlights the selected tab', (tester) async {
    await pumpHookLog(tester);

    await tapTab(tester, 'Stats');
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });
}
