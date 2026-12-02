/// Sea conditions at a location; every value is null away from the sea.
class MarineConditions {
  const MarineConditions({
    required this.time,
    this.waveHeightM,
    this.wavePeriodS,
    this.waveDirectionDeg,
    this.seaTemperatureC,
  });

  final DateTime time;
  final double? waveHeightM;
  final double? wavePeriodS;
  final int? waveDirectionDeg;
  final double? seaTemperatureC;

  /// Whether the location has any sea data (false for inland spots).
  bool get isAvailable => waveHeightM != null || seaTemperatureC != null;

  /// Creates the conditions from an Open-Meteo Marine API response.
  factory MarineConditions.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return MarineConditions(
      time: DateTime.parse(current['time'] as String),
      waveHeightM: (current['wave_height'] as num?)?.toDouble(),
      wavePeriodS: (current['wave_period'] as num?)?.toDouble(),
      waveDirectionDeg: (current['wave_direction'] as num?)?.toInt(),
      seaTemperatureC: (current['sea_surface_temperature'] as num?)?.toDouble(),
    );
  }
}
