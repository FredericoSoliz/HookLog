import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Home screen with the map of spots and catches.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: const EmptyState(
        icon: Icons.map_outlined,
        title: 'Map',
        message: 'Your fishing spots and catches will show up here.',
      ),
    );
  }
}
