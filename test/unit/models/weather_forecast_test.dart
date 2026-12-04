import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/models/weather_forecast.dart';

import '../../helpers/weather_fixtures.dart';

void main() {
  final forecast = WeatherForecast.fromJson(
    jsonDecode(forecastJson) as Map<String, dynamic>,
  );

  group('WeatherForecast.fromJson', () {
    test('reads the current weather', () {
      final current = forecast.current;
      expect(current.time, DateTime(2026, 11, 25, 19, 45));
      expect(current.temperatureC, 11.9);
      expect(current.weatherCode, 3);
      expect(current.windDirectionDeg, 360);
      expect(current.windGustsKmh, 13.0);
      expect(current.pressureHpa, 1020.2);
    });

    test('reads every hour and accepts whole numbers', () {
      expect(forecast.hourly, hasLength(4));
      expect(forecast.hourly.last.windSpeedKmh, 7.0);
      expect(forecast.hourly.last.weatherCode, 61);
    });

    test('reads whether it is day or night', () {
      expect(forecast.current.isDay, isFalse);
      expect(forecast.hourly.first.isDay, isFalse);
    });

    test('treats a forecast without is_day as daytime', () {
      final json = jsonDecode(forecastJson) as Map<String, dynamic>;
      (json['current'] as Map<String, dynamic>).remove('is_day');
      (json['hourly'] as Map<String, dynamic>).remove('is_day');
      final old = WeatherForecast.fromJson(json);
      expect(old.current.isDay, isTrue);
      expect(old.hourly.first.isDay, isTrue);
    });

    test('keeps missing precipitation probabilities as null', () {
      expect(forecast.hourly[2].precipitationProbability, isNull);
      expect(forecast.daily[1].precipitationProbability, isNull);
    });

    test('reads every day with sunrise and sunset', () {
      expect(forecast.daily, hasLength(2));
      final today = forecast.daily.first;
      expect(today.date, DateTime(2026, 11, 25));
      expect(today.maxTemperatureC, 15.2);
      expect(today.sunrise, DateTime(2026, 11, 25, 7, 35));
      expect(today.sunset, DateTime(2026, 11, 25, 17, 15));
    });
  });

  group('nextHours', () {
    test('starts at the current hour', () {
      final hours = forecast.nextHours();
      expect(hours.first.time, DateTime(2026, 11, 25, 19));
      expect(hours, hasLength(3));
    });

    test('returns at most the requested number of hours', () {
      expect(forecast.nextHours(count: 2), hasLength(2));
    });
  });
}
