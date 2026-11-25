import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/services/location_service.dart';
import 'user_location_marker.dart';

/// Home screen with a full-screen OpenStreetMap map.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _userPosition;
  bool _isLocating = false;

  /// Releases the map controller when the screen is removed.
  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Finds the user and centers the map, showing errors only if they asked.
  Future<void> _locateUser({required bool userRequested}) async {
    final locationService = context.read<LocationService>();
    setState(() => _isLocating = true);
    try {
      final position = await locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() => _userPosition = position);
      _mapController.move(position, MapConstants.userZoom);
    } on LocationException catch (error) {
      if (mounted && userRequested) _showLocationError(error.failure);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Shows why the location failed, with a shortcut to settings if blocked.
  void _showLocationError(LocationFailure failure) {
    final locationService = context.read<LocationService>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure.message),
        action: failure == LocationFailure.deniedForever
            ? SnackBarAction(
                label: 'Settings',
                onPressed: locationService.openAppSettings,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: MapConstants.defaultCenter,
            initialZoom: MapConstants.defaultZoom,
            minZoom: MapConstants.minZoom,
            maxZoom: MapConstants.maxZoom,
            onMapReady: () => _locateUser(userRequested: false),
          ),
          children: [
            TileLayer(
              urlTemplate: MapConstants.tileUrl,
              userAgentPackageName: AppConstants.packageId,
            ),
            if (_userPosition != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _userPosition!,
                    width: 44,
                    height: 44,
                    child: const UserLocationMarker(),
                  ),
                ],
              ),
            const RichAttributionWidget(
              attributions: [TextSourceAttribution(MapConstants.attribution)],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'My location',
          onPressed: _isLocating
              ? null
              : () => _locateUser(userRequested: true),
          child: _isLocating
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Icon(Icons.my_location),
        ),
      ),
    );
  }
}
