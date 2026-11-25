import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/router.dart';
import 'package:latlong2/latlong.dart';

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

  group('AppRoutes', () {
    test('newSpot puts the position in the query', () {
      final uri = Uri.parse(AppRoutes.newSpot(const LatLng(41.05, -8.65)));
      expect(uri.path, '/map/spots/new');
      expect(uri.queryParameters['lat'], '41.05');
      expect(uri.queryParameters['lon'], '-8.65');
    });

    test('editSpot puts the id in the path', () {
      expect(AppRoutes.editSpot(7), '/map/spots/7/edit');
    });
  });
}
