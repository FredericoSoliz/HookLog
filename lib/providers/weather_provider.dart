import 'package:flutter/foundation.dart';

import '../data/repositories/weather_cache.dart';
import '../data/services/marine_service.dart';
import '../data/services/past_weather_service.dart';
import '../data/services/weather_service.dart';
import '../models/weather_report.dart';
import '../models/weather_snapshot.dart';

/// Weather of one location: the last report plus loading and error state.
class WeatherState {
  const WeatherState({this.report, this.isLoading = false, this.errorMessage});

  final WeatherReport? report;
  final bool isLoading;
  final String? errorMessage;
}

/// App state with the weather of every location the user looked at.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    required this._weatherService,
    required this._marineService,
    required this._cache,
    required this._pastWeatherService,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const Duration maxAge = Duration(minutes: 30);

  /// Catches up to this old use the current conditions instead of the past.
  static const Duration recentCatchAge = Duration(hours: 1);

  final WeatherService _weatherService;
  final MarineService _marineService;
  final PastWeatherService _pastWeatherService;
  final WeatherCache _cache;
  final DateTime Function() _now;
  final Map<String, WeatherState> _states = {};

  /// Returns the weather state of the location, empty if never loaded.
  WeatherState stateFor(double latitude, double longitude) {
    return _states[WeatherCache.keyFor(latitude, longitude)] ??
        const WeatherState();
  }

  /// Shows the cached report, then fetches a new one if it is old or [force].
  Future<void> load(
    double latitude,
    double longitude, {
    bool force = false,
  }) async {
    final key = WeatherCache.keyFor(latitude, longitude);
    final cached = _states[key]?.report ?? _cache.read(latitude, longitude);
    if (!force && cached != null && !cached.isOlderThan(maxAge, _now())) {
      _states[key] = WeatherState(report: cached);
      notifyListeners();
      return;
    }

    _states[key] = WeatherState(report: cached, isLoading: true);
    notifyListeners();
    try {
      final report = await _fetch(latitude, longitude);
      _states[key] = WeatherState(report: report);
    } on WeatherException catch (error) {
      _states[key] = WeatherState(report: cached, errorMessage: error.message);
    }
    notifyListeners();
  }

  /// Returns the current conditions to save with a catch, if they are known.
  WeatherSnapshot? snapshotFor(double latitude, double longitude) {
    return stateFor(latitude, longitude).report?.toSnapshot();
  }

  /// Returns the conditions at [time] to save with a catch, or null if unknown.
  Future<WeatherSnapshot?> snapshotAt(
    double latitude,
    double longitude,
    DateTime time,
  ) async {
    final now = _now();
    final age = now.difference(time);
    if (age <= recentCatchAge) {
      await load(latitude, longitude);
      final report = stateFor(latitude, longitude).report;
      if (report == null || report.isOlderThan(recentCatchAge, now)) {
        return null;
      }
      return report.toSnapshot();
    }
    if (age > const Duration(days: PastWeatherService.maxPastDays)) {
      return null;
    }
    try {
      return await _pastWeatherService.fetchSnapshot(
        latitude,
        longitude,
        time,
        now: now,
      );
    } on WeatherException {
      return null;
    }
  }

  /// Downloads forecast and sea data, saves them in the cache and parses them.
  Future<WeatherReport> _fetch(double latitude, double longitude) async {
    final forecastJson = await _weatherService.fetchForecastJson(
      latitude,
      longitude,
    );
    Map<String, dynamic>? marineJson;
    try {
      marineJson = await _marineService.fetchMarineJson(latitude, longitude);
    } on WeatherException {
      marineJson = null;
    }

    final fetchedAt = _now();
    final WeatherReport report;
    try {
      report = WeatherReport.fromJson(
        forecastJson: forecastJson,
        marineJson: marineJson,
        fetchedAt: fetchedAt,
      );
    } on TypeError {
      throw const WeatherException('Unexpected weather data.');
    }
    await _cache.write(
      latitude,
      longitude,
      forecastJson: forecastJson,
      marineJson: marineJson,
      fetchedAt: fetchedAt,
    );
    return report;
  }
}
