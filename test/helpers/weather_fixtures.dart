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
    "precipitation": 0.00
  },
  "hourly": {
    "time": ["2026-11-25T18:00", "2026-11-25T19:00", "2026-11-25T20:00", "2026-11-25T21:00"],
    "temperature_2m": [12.4, 12.1, 11.8, 11.5],
    "weather_code": [2, 3, 3, 61],
    "wind_speed_10m": [5.0, 4.2, 3.6, 7],
    "precipitation_probability": [0, 5, null, 40]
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
