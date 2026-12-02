import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Makes the test screen tall enough to show long screens without scrolling.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
