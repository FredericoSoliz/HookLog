import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants.dart';

/// Map where the user moves a fixed pin to choose where a catch was made.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, required this.initialPosition});

  final LatLng initialPosition;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();

  /// Releases the map controller when the screen is removed.
  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Closes the screen returning the point under the pin.
  void _confirm() {
    Navigator.of(context).pop(_mapController.camera.center);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Choose location')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialPosition,
              initialZoom: MapConstants.userZoom,
              minZoom: MapConstants.minZoom,
              maxZoom: MapConstants.maxZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: MapConstants.tileUrl,
                userAgentPackageName: AppConstants.packageId,
              ),
              const RichAttributionWidget(
                attributions: [TextSourceAttribution(MapConstants.attribution)],
              ),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Icon(
                  Icons.location_on,
                  size: 48,
                  color: theme.colorScheme.tertiary,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _confirm,
        icon: const Icon(Icons.check),
        label: const Text('Use this location'),
      ),
    );
  }
}
