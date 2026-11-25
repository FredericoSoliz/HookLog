import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/distance.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('distanceInMeters', () {
    test('is zero for the same point', () {
      const point = LatLng(41.05, -8.65);
      expect(distanceInMeters(point, point), 0);
    });

    test('is about 1.1 km for 0.01 degrees of latitude', () {
      final meters = distanceInMeters(
        const LatLng(41.05, -8.65),
        const LatLng(41.06, -8.65),
      );
      expect(meters, closeTo(1112, 5));
    });
  });

  group('formatDistance', () {
    test('uses whole metres below 1 km', () {
      expect(formatDistance(0), '0 m');
      expect(formatDistance(349.6), '350 m');
    });

    test('switches to kilometres when it rounds to 1000 m', () {
      expect(formatDistance(999.6), '1.0 km');
    });

    test('uses one decimal below 10 km', () {
      expect(formatDistance(3240), '3.2 km');
    });

    test('uses whole kilometres from 10 km', () {
      expect(formatDistance(12600), '13 km');
    });
  });
}
