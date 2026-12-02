import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../widgets/empty_state.dart';

/// List of all registered catches.
class CatchesScreen extends StatelessWidget {
  const CatchesScreen({super.key});

  /// Opens the catch form and confirms when the new catch is saved.
  Future<void> _logCatch(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.push<bool>(AppRoutes.newCatch());
    if (saved == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Catch saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catches')),
      body: const EmptyState(
        icon: Icons.phishing,
        title: 'No catches yet',
        message: 'Log your first catch to start your journal.',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _logCatch(context),
        icon: const Icon(Icons.add),
        label: const Text('Log catch'),
      ),
    );
  }
}
