import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants.dart';
import '../map/catch_marker.dart';

/// Small fixed map centred on the place of a catch.
class CatchMiniMap extends StatelessWidget {
  const CatchMiniMap({super.key, required this.position});

  final LatLng position;

  static const double height = 180;
  static const double zoom = 14;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: position,
            initialZoom: zoom,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: MapConstants.tileUrl,
              userAgentPackageName: AppConstants.packageId,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: position,
                  width: CatchMarker.size,
                  height: CatchMarker.size,
                  child: const CatchMarker(),
                ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text(
                MapConstants.attribution,
                style: TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
