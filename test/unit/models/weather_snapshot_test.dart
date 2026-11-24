import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/weather_snapshot.dart';

void main() {
  group('WeatherSnapshot', () {
    const full = WeatherSnapshot(
      temperatureC: 17,
      windSpeedKmh: 12.5,
      windDirectionDeg: 315,
      weatherCode: 2,
      pressureHpa: 1018,
      waveHeightM: 1.2,
      waterTemperatureC: 16.4,
    );

    test('toJson and fromJson keep all values', () {
      final restored = WeatherSnapshot.fromJson(full.toJson());
      expect(restored.toJson(), full.toJson());
    });

    test('marine values can be null for inland spots', () {
      const inland = WeatherSnapshot(
        temperatureC: 20,
        windSpeedKmh: 5,
        windDirectionDeg: 90,
        weatherCode: 0,
        pressureHpa: 1012,
      );
      final restored = WeatherSnapshot.fromJson(inland.toJson());
      expect(restored.waveHeightM, isNull);
      expect(restored.waterTemperatureC, isNull);
    });

    test('fromJson accepts whole numbers for decimal fields', () {
      final snapshot = WeatherSnapshot.fromJson({
        'temperature_c': 17,
        'wind_speed_kmh': 12,
        'wind_direction_deg': 315,
        'weather_code': 2,
        'pressure_hpa': 1018,
        'wave_height_m': 1,
        'water_temperature_c': null,
      });
      expect(snapshot.temperatureC, 17.0);
      expect(snapshot.waveHeightM, 1.0);
    });
  });
}
