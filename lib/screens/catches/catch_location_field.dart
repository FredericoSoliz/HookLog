import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../models/spot.dart';

/// Shows where a catch was made and the three ways of choosing it.
class CatchLocationField extends StatelessWidget {
  const CatchLocationField({
    super.key,
    required this.position,
    required this.spot,
    required this.isLocating,
    required this.hasSpots,
    required this.onChooseSpot,
    required this.onUseMyLocation,
    required this.onPickOnMap,
    this.errorText,
  });

  final LatLng? position;
  final Spot? spot;
  final bool isLocating;
  final bool hasSpots;
  final VoidCallback onChooseSpot;
  final VoidCallback onUseMyLocation;
  final VoidCallback onPickOnMap;
  final String? errorText;

  /// Describes the chosen place in one line.
  String _description() {
    final chosenSpot = spot;
    final point = position;
    if (chosenSpot != null) return chosenSpot.name;
    if (isLocating) return 'Finding your location…';
    if (point == null) return 'Not chosen yet';
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(spot == null ? Icons.my_location : Icons.place),
          title: const Text('Location *'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_description()),
              if (error != null)
                Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ),
          trailing: isLocating
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.place_outlined),
              label: const Text('Spot'),
              onPressed: hasSpots ? onChooseSpot : null,
            ),
            ActionChip(
              avatar: const Icon(Icons.gps_fixed),
              label: const Text('My location'),
              onPressed: isLocating ? null : onUseMyLocation,
            ),
            ActionChip(
              avatar: const Icon(Icons.map_outlined),
              label: const Text('On map'),
              onPressed: onPickOnMap,
            ),
          ],
        ),
      ],
    );
  }
}
