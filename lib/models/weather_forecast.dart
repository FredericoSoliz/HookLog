/// Weather right now at a location.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperatureC,
    required this.apparentTemperatureC,
    required this.weatherCode,
    required this.windSpeedKmh,
    required this.windDirectionDeg,
    required this.windGustsKmh,
    required this.pressureHpa,
    required this.precipitationMm,
    this.isDay = true,
  });

  final DateTime time;
  final double temperatureC;
  final double apparentTemperatureC;
  final int weatherCode;
  final double windSpeedKmh;
  final int windDirectionDeg;
  final double windGustsKmh;
  final double pressureHpa;
  final double precipitationMm;
  final bool isDay;

  /// Creates the current weather from the "current" object of Open-Meteo.
  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: DateTime.parse(json['time'] as String),
      temperatureC: (json['temperature_2m'] as num).toDouble(),
      apparentTemperatureC: (json['apparent_temperature'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      windSpeedKmh: (json['wind_speed_10m'] as num).toDouble(),
      windDirectionDeg: (json['wind_direction_10m'] as num).toInt(),
      windGustsKmh: (json['wind_gusts_10m'] as num).toDouble(),
      pressureHpa: (json['surface_pressure'] as num).toDouble(),
      precipitationMm: (json['precipitation'] as num).toDouble(),
      isDay: json['is_day'] != 0,
    );
  }
}

/// Forecast for one hour.
class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    required this.windSpeedKmh,
    this.precipitationProbability,
    this.isDay = true,
  });

  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final double windSpeedKmh;
  final int? precipitationProbability;
  final bool isDay;
}

/// Forecast for one day.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperatureC,
    required this.minTemperatureC,
    required this.sunrise,
    required this.sunset,
    this.precipitationProbability,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemperatureC;
  final double minTemperatureC;
  final DateTime sunrise;
  final DateTime sunset;
  final int? precipitationProbability;
}

/// Current weather with hourly and daily forecasts for a location.
class WeatherForecast {
  const WeatherForecast({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  /// Creates a forecast from an Open-Meteo forecast response.
  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final hours = json['hourly'] as Map<String, dynamic>;
    final days = json['daily'] as Map<String, dynamic>;
    return WeatherForecast(
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      hourly: [
        for (var i = 0; i < (hours['time'] as List).length; i++)
          HourlyForecast(
            time: DateTime.parse(hours['time'][i] as String),
            temperatureC: (hours['temperature_2m'][i] as num).toDouble(),
            weatherCode: (hours['weather_code'][i] as num).toInt(),
            windSpeedKmh: (hours['wind_speed_10m'][i] as num).toDouble(),
            precipitationProbability:
                (hours['precipitation_probability'][i] as num?)?.toInt(),
            isDay: (hours['is_day'] as List?)?[i] != 0,
          ),
      ],
      daily: [
        for (var i = 0; i < (days['time'] as List).length; i++)
          DailyForecast(
            date: DateTime.parse(days['time'][i] as String),
            weatherCode: (days['weather_code'][i] as num).toInt(),
            maxTemperatureC: (days['temperature_2m_max'][i] as num).toDouble(),
            minTemperatureC: (days['temperature_2m_min'][i] as num).toDouble(),
            sunrise: DateTime.parse(days['sunrise'][i] as String),
            sunset: DateTime.parse(days['sunset'][i] as String),
            precipitationProbability:
                (days['precipitation_probability_max'][i] as num?)?.toInt(),
          ),
      ],
    );
  }

  /// Returns up to [count] hourly forecasts starting at the current hour.
  List<HourlyForecast> nextHours({int count = 24}) {
    final start = DateTime(
      current.time.year,
      current.time.month,
      current.time.day,
      current.time.hour,
    );
    return hourly.where((h) => !h.time.isBefore(start)).take(count).toList();
  }
}
