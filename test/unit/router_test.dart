import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/router.dart';

void main() {
  group('createRouter', () {
    test('starts on the map route', () {
      final router = createRouter();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.map);
      router.dispose();
    });

    test('returns a new router on each call', () {
      final first = createRouter();
      final second = createRouter();
      expect(identical(first, second), isFalse);
      first.dispose();
      second.dispose();
    });
  });
}
