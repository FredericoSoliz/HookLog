import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../core/constants.dart';

/// Home screen with a full-screen OpenStreetMap map.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: FlutterMap(
          options: const MapOptions(
            initialCenter: MapConstants.defaultCenter,
            initialZoom: MapConstants.defaultZoom,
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
      ),
    );
  }
}
