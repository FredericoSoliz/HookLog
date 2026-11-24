/// Weather and sea conditions saved together with a catch.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.windDirectionDeg,
    required this.weatherCode,
    required this.pressureHpa,
    this.waveHeightM,
    this.waterTemperatureC,
  });

  final double temperatureC;
  final double windSpeedKmh;
  final int windDirectionDeg;
  final int weatherCode;
  final double pressureHpa;
  final double? waveHeightM;
  final double? waterTemperatureC;

  /// Creates a snapshot from a JSON map.
  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    return WeatherSnapshot(
      temperatureC: (json['temperature_c'] as num).toDouble(),
      windSpeedKmh: (json['wind_speed_kmh'] as num).toDouble(),
      windDirectionDeg: json['wind_direction_deg'] as int,
      weatherCode: json['weather_code'] as int,
      pressureHpa: (json['pressure_hpa'] as num).toDouble(),
      waveHeightM: (json['wave_height_m'] as num?)?.toDouble(),
      waterTemperatureC: (json['water_temperature_c'] as num?)?.toDouble(),
    );
  }

  /// Converts the snapshot to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'temperature_c': temperatureC,
      'wind_speed_kmh': windSpeedKmh,
      'wind_direction_deg': windDirectionDeg,
      'weather_code': weatherCode,
      'pressure_hpa': pressureHpa,
      'wave_height_m': waveHeightM,
      'water_temperature_c': waterTemperatureC,
    };
  }
}
