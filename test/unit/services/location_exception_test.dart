import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/data/services/location_service.dart';

void main() {
  group('LocationFailure', () {
    test('has a readable message for every reason', () {
      for (final failure in LocationFailure.values) {
        expect(failure.message, isNotEmpty);
      }
    });

    test('points to the app settings when permission is blocked', () {
      expect(LocationFailure.deniedForever.message, contains('settings'));
    });
  });

  group('LocationException', () {
    test('keeps the failure and uses its message as text', () {
      const error = LocationException(LocationFailure.denied);
      expect(error.failure, LocationFailure.denied);
      expect(error.toString(), LocationFailure.denied.message);
    });
  });
}
