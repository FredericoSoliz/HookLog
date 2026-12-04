import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/router.dart';
import '../../data/services/photo_storage.dart';
import '../../models/catch_entry.dart';
import '../../providers/catches_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/spots_provider.dart';
import '../../widgets/empty_state.dart';
import '../weather/weather_section.dart';
import 'catch_facts_card.dart';
import 'catch_mini_map.dart';
import 'catch_weather_card.dart';

/// Screen with everything saved about one catch.
class CatchDetailScreen extends StatelessWidget {
  const CatchDetailScreen({super.key, required this.catchId});

  final int catchId;

  /// Opens the edit form and confirms when the changes are saved.
  Future<void> _edit(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.push<bool>(AppRoutes.editCatch(catchId));
    if (saved == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Catch updated')));
    }
  }

  /// Asks for confirmation, deletes the catch and goes back.
  Future<void> _delete(BuildContext context, CatchEntry entry) async {
    final catches = context.read<CatchesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete catch?'),
        content: Text('This ${entry.species} will be deleted for good.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.pop();
    try {
      await catches.delete(catchId);
      messenger.showSnackBar(const SnackBar(content: Text('Catch deleted')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the catch. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = context.select<CatchesProvider, CatchEntry?>(
      (catches) => catches.findById(catchId),
    );
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Catch not found',
          message: 'This catch may have been deleted.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.species),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => _delete(context, entry),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: _CatchDetailBody(entry: entry),
    );
  }
}

/// Photo, data, weather, notes and map of the catch, one below the other.
class _CatchDetailBody extends StatelessWidget {
  const _CatchDetailBody({required this.entry});

  final CatchEntry entry;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final spotId = entry.spotId;
    final spotName = spotId == null
        ? null
        : context.watch<SpotsProvider>().findById(spotId)?.name;
    final photo = entry.photoFile;
    final notes = entry.notes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              context.read<PhotoStorage>().fileFor(photo),
              height: 260,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 16),
        ],
        CatchFactsCard(entry: entry, settings: settings, spotName: spotName),
        const SizedBox(height: 16),
        CatchWeatherCard(weather: entry.weather, windUnit: settings.windUnit),
        if (notes != null) ...[
          const SizedBox(height: 16),
          WeatherSection(title: 'Notes', child: Text(notes)),
        ],
        const SizedBox(height: 16),
        CatchMiniMap(position: LatLng(entry.latitude, entry.longitude)),
      ],
    );
  }
}
