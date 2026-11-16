import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// App settings such as units and theme.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const EmptyState(
        icon: Icons.tune,
        title: 'Settings',
        message: 'Units and theme options will be available here.',
      ),
    );
  }
}
