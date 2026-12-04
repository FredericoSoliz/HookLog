import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/widgets/empty_state.dart';

void main() {
  testWidgets('shows icon, title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.phishing,
            title: 'Title',
            message: 'Message',
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.phishing), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets('shows an action below the message', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.phishing,
            title: 'Title',
            message: 'Message',
            action: TextButton(
              onPressed: () => tapped = true,
              child: const Text('Act'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Act'));
    expect(tapped, isTrue);
  });
}
