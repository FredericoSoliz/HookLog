import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/spot.dart';
import '../../providers/spots_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/weather_status.dart';
import 'current_weather_card.dart';
import 'daily_forecast_list.dart';
import 'hourly_forecast_strip.dart';
import 'sea_conditions_card.dart';
import 'sun_moon_card.dart';

/// Full weather and sea forecast of a fishing spot.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.spotId});

  final int spotId;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  /// Asks for the weather of the spot once the first frame has been drawn.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final spot = context.read<SpotsProvider>().findById(widget.spotId);
      if (spot != null) _load(spot);
    });
  }

  /// Loads the weather of the spot, downloading it again if [force].
  Future<void> _load(Spot spot, {bool force = false}) {
    return context.read<WeatherProvider>().load(
      spot.latitude,
      spot.longitude,
      force: force,
    );
  }

  @override
  Widget build(BuildContext context) {
    final spot = context.select<SpotsProvider, Spot?>(
      (spots) => spots.findById(widget.spotId),
    );
    if (spot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Forecast')),
        body: const EmptyState(
          icon: Icons.location_off_outlined,
          title: 'Spot not found',
          message: 'This spot may have been deleted.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(spot.name)),
      body: RefreshIndicator(
        onRefresh: () => _load(spot, force: true),
        child: _ForecastBody(
          spot: spot,
          onRetry: () => _load(spot, force: true),
        ),
      ),
    );
  }
}

/// Scrollable content of the forecast, or its loading and error states.
class _ForecastBody extends StatelessWidget {
  const _ForecastBody({required this.spot, required this.onRetry});

  final Spot spot;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WeatherProvider>().stateFor(
      spot.latitude,
      spot.longitude,
    );
    final report = state.report;

    if (report == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          if (state.errorMessage != null)
            WeatherErrorMessage(message: state.errorMessage!, onRetry: onRetry)
          else
            const LinearProgressIndicator(),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        WeatherUpdatedLine(
          report: report,
          isLoading: state.isLoading,
          isOffline: state.errorMessage != null,
        ),
        const SizedBox(height: 12),
        CurrentWeatherCard(current: report.forecast.current),
        const SizedBox(height: 12),
        HourlyForecastStrip(hours: report.forecast.nextHours()),
        const SizedBox(height: 12),
        SeaConditionsCard(marine: report.marine),
        const SizedBox(height: 12),
        SunMoonCard(
          today: report.forecast.daily.isEmpty
              ? null
              : report.forecast.daily.first,
        ),
        const SizedBox(height: 12),
        DailyForecastList(days: report.forecast.daily),
      ],
    );
  }
}
