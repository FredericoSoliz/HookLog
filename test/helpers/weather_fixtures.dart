/// Trimmed real Open-Meteo forecast response for Aguda (25 Nov 2026).
const String forecastJson = '''
{
  "latitude": 41.089127,
  "longitude": -8.633582,
  "timezone": "Europe/Lisbon",
  "current": {
    "time": "2026-11-25T19:45",
    "interval": 900,
    "temperature_2m": 11.9,
    "apparent_temperature": 11.7,
    "weather_code": 3,
    "wind_speed_10m": 3.6,
    "wind_direction_10m": 360,
    "wind_gusts_10m": 13.0,
    "surface_pressure": 1020.2,
    "precipitation": 0.00,
    "is_day": 0
  },
  "hourly": {
    "time": ["2026-11-25T18:00", "2026-11-25T19:00", "2026-11-25T20:00", "2026-11-25T21:00"],
    "temperature_2m": [12.4, 12.1, 11.8, 11.5],
    "weather_code": [2, 3, 3, 61],
    "wind_speed_10m": [5.0, 4.2, 3.6, 7],
    "precipitation_probability": [0, 5, null, 40],
    "is_day": [0, 0, 0, 0]
  },
  "daily": {
    "time": ["2026-11-25", "2026-11-26"],
    "weather_code": [3, 61],
    "temperature_2m_max": [15.2, 14],
    "temperature_2m_min": [9.1, 10.3],
    "sunrise": ["2026-11-25T07:35", "2026-11-26T07:36"],
    "sunset": ["2026-11-25T17:15", "2026-11-26T17:14"],
    "precipitation_probability_max": [10, null]
  }
}
''';

/// Real Open-Meteo Marine API response for Aguda (2 Dec 2026).
const String marineJson = '''
{
  "latitude": 41.041664,
  "longitude": -8.624985,
  "timezone": "Europe/Lisbon",
  "current": {
    "time": "2026-12-02T10:00",
    "interval": 900,
    "wave_height": 1.68,
    "wave_period": 10.55,
    "wave_direction": 291,
    "sea_surface_temperature": 15.1
  }
}
''';

/// Real Open-Meteo Marine API response for an inland point (2 Dec 2026).
const String inlandMarineJson = '''
{
  "latitude": 41.125,
  "longitude": -8.0416565,
  "current": {
    "time": "2026-12-02T10:00",
    "interval": 900,
    "wave_height": null,
    "wave_period": null,
    "wave_direction": null,
    "sea_surface_temperature": null
  }
}
''';

/// Real hourly Open-Meteo forecast for Aguda, in GMT (28 Nov 2026).
const String pastForecastJson = '''
{
  "timezone": "GMT",
  "hourly": {
    "time": ["2026-11-28T10:00", "2026-11-28T11:00", "2026-11-28T12:00"],
    "temperature_2m": [16.0, 16.3, 16.2],
    "weather_code": [3, 3, 3],
    "wind_speed_10m": [13.1, 14.8, 14.8],
    "wind_direction_10m": [172, 177, 179],
    "surface_pressure": [1020.1, 1020.7, 1019.5]
  }
}
''';

/// Real hourly Open-Meteo Marine data for Aguda, in GMT (28 Nov 2026).
const String pastMarineJson = '''
{
  "timezone": "GMT",
  "hourly": {
    "time": ["2026-11-28T10:00", "2026-11-28T11:00", "2026-11-28T12:00"],
    "wave_height": [2.46, 2.44, 2.44],
    "sea_surface_temperature": [15.7, 15.7, 15.7]
  }
}
''';
