import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/app.dart';

/// Taps the bottom navigation destination with the given label.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the map tab with four destinations', (tester) async {
    await tester.pumpWidget(const HookLogApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.widgetWithText(AppBar, 'Map'), findsOneWidget);
  });

  testWidgets('switches screens when tapping each tab', (tester) async {
    await tester.pumpWidget(const HookLogApp());
    await tester.pumpAndSettle();

    await tapTab(tester, 'Catches');
    expect(find.text('No catches yet'), findsOneWidget);

    await tapTab(tester, 'Stats');
    expect(find.widgetWithText(AppBar, 'Stats'), findsOneWidget);

    await tapTab(tester, 'Settings');
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);

    await tapTab(tester, 'Map');
    expect(find.widgetWithText(AppBar, 'Map'), findsOneWidget);
  });

  testWidgets('highlights the selected tab', (tester) async {
    await tester.pumpWidget(const HookLogApp());
    await tester.pumpAndSettle();

    await tapTab(tester, 'Stats');
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });
}
