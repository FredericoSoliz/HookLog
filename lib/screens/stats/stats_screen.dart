import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Statistics and records calculated from the catches.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: const EmptyState(
        icon: Icons.bar_chart,
        title: 'No data yet',
        message: 'Stats will appear once you log some catches.',
      ),
    );
  }
}
