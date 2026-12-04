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

    test('spotWeather puts the id in the path', () {
      expect(AppRoutes.spotWeather(3), '/map/spots/3/weather');
    });

    test('newCatch has no query without a position or spot', () {
      expect(AppRoutes.newCatch(), '/catches/new');
    });

    test('newCatch puts the position and spot in the query', () {
      final uri = Uri.parse(
        AppRoutes.newCatch(position: const LatLng(41.05, -8.65), spotId: 2),
      );
      expect(uri.path, '/catches/new');
      expect(uri.queryParameters['lat'], '41.05');
      expect(uri.queryParameters['lon'], '-8.65');
      expect(uri.queryParameters['spotId'], '2');
    });

    test('pickLocation puts the start position in the query', () {
      final uri = Uri.parse(AppRoutes.pickLocation(const LatLng(41.05, -8.65)));
      expect(uri.path, '/catches/pick-location');
      expect(uri.queryParameters['lat'], '41.05');
      expect(uri.queryParameters['lon'], '-8.65');
    });

    test('catchDetail puts the id in the path', () {
      expect(AppRoutes.catchDetail(5), '/catches/5');
    });

    test('editCatch puts the id in the path', () {
      expect(AppRoutes.editCatch(5), '/catches/5/edit');
    });
  });
}
