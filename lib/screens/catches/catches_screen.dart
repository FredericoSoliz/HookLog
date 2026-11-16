import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// List of all registered catches.
class CatchesScreen extends StatelessWidget {
  const CatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catches')),
      body: const EmptyState(
        icon: Icons.phishing,
        title: 'No catches yet',
        message: 'Log your first catch to start your journal.',
      ),
    );
  }
}
