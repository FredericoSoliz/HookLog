import 'marine_conditions.dart';
import 'weather_forecast.dart';
import 'weather_snapshot.dart';

/// Weather forecast and sea conditions for a location, with when they were fetched.
class WeatherReport {
  const WeatherReport({
    required this.forecast,
    required this.fetchedAt,
    this.marine,
  });

  final WeatherForecast forecast;
  final MarineConditions? marine;
  final DateTime fetchedAt;

  /// Creates a report from the raw Open-Meteo responses.
  factory WeatherReport.fromJson({
    required Map<String, dynamic> forecastJson,
    Map<String, dynamic>? marineJson,
    required DateTime fetchedAt,
  }) {
    return WeatherReport(
      forecast: WeatherForecast.fromJson(forecastJson),
      marine: marineJson == null ? null : MarineConditions.fromJson(marineJson),
      fetchedAt: fetchedAt,
    );
  }

  /// Whether the report is older than [maxAge] at the moment [now].
  bool isOlderThan(Duration maxAge, DateTime now) {
    return now.difference(fetchedAt) > maxAge;
  }

  /// Returns the current conditions in the form saved with a catch.
  WeatherSnapshot toSnapshot() {
    final current = forecast.current;
    return WeatherSnapshot(
      temperatureC: current.temperatureC,
      windSpeedKmh: current.windSpeedKmh,
      windDirectionDeg: current.windDirectionDeg,
      weatherCode: current.weatherCode,
      pressureHpa: current.pressureHpa,
      waveHeightM: marine?.waveHeightM,
      waterTemperatureC: marine?.seaTemperatureC,
    );
  }
}
