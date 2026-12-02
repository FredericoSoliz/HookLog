import 'package:flutter/material.dart';

import '../../models/spot.dart';

/// Bottom sheet that lists the user's spots and returns the one tapped.
class SpotPickerSheet extends StatelessWidget {
  const SpotPickerSheet({super.key, required this.spots, this.selectedId});

  final List<Spot> spots;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Choose a spot',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: spots.length,
              itemBuilder: (context, index) {
                final spot = spots[index];
                return ListTile(
                  leading: Icon(spot.isFavorite ? Icons.star : Icons.place),
                  title: Text(spot.name),
                  subtitle: Text(spot.type.label),
                  selected: spot.id == selectedId,
                  onTap: () => Navigator.of(context).pop(spot),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
