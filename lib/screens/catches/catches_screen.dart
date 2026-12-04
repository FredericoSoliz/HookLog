import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router.dart';
import '../../core/utils/catch_filter.dart';
import '../../models/catch_entry.dart';
import '../../models/spot.dart';
import '../../providers/catches_provider.dart';
import '../../providers/spots_provider.dart';
import '../../widgets/empty_state.dart';
import 'catch_filter_bar.dart';
import 'catch_list.dart';
import 'species_picker_sheet.dart';
import 'spot_picker_sheet.dart';

/// List of all registered catches with search and filters.
class CatchesScreen extends StatefulWidget {
  const CatchesScreen({super.key});

  static const Duration undoDuration = Duration(seconds: 6);

  @override
  State<CatchesScreen> createState() => _CatchesScreenState();
}

class _CatchesScreenState extends State<CatchesScreen> {
  final _searchController = TextEditingController();
  CatchFilter _filter = const CatchFilter();

  /// Releases the search controller.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Opens the catch form and confirms when the new catch is saved.
  Future<void> _logCatch() async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.push<bool>(AppRoutes.newCatch());
    if (saved == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Catch saved')));
    }
  }

  /// Opens the details screen of a catch.
  void _openCatch(CatchEntry entry) {
    context.push<void>(AppRoutes.catchDetail(entry.id!));
  }

  /// Takes a swiped catch out of the list and deletes it unless the user
  /// taps Undo before the message closes.
  Future<void> _deleteCatch(CatchEntry entry) async {
    final catches = context.read<CatchesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    catches.remove(entry.id!);
    messenger.hideCurrentSnackBar();
    final reason = await messenger
        .showSnackBar(
          SnackBar(
            content: Text('${entry.species} deleted'),
            duration: CatchesScreen.undoDuration,
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: () {}),
          ),
        )
        .closed;
    if (reason == SnackBarClosedReason.action) {
      catches.restore(entry.id!);
      return;
    }
    try {
      await catches.delete(entry.id!);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the catch. Try again.')),
      );
    }
  }

  /// Updates the search text of the filter.
  void _search(String text) {
    setState(() => _filter = _filter.withQuery(text));
  }

  /// Empties the search field.
  void _clearSearch() {
    _searchController.clear();
    _search('');
  }

  /// Clears the species filter, or asks for a species when there is none.
  Future<void> _chooseSpecies() async {
    if (_filter.species != null) {
      setState(() => _filter = _filter.withSpecies(null));
      return;
    }
    final species = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SpeciesPickerSheet(
        species: context.read<CatchesProvider>().knownSpecies,
      ),
    );
    if (species != null) setState(() => _filter = _filter.withSpecies(species));
  }

  /// Clears the spot filter, or asks for a spot when there is none.
  Future<void> _chooseSpot(List<Spot> spots) async {
    if (_filter.spotId != null) {
      setState(() => _filter = _filter.withSpot(null));
      return;
    }
    final spot = await showModalBottomSheet<Spot>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SpotPickerSheet(spots: spots),
    );
    if (spot != null) setState(() => _filter = _filter.withSpot(spot.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catches')),
      body: Consumer<CatchesProvider>(
        builder: (context, catches, _) {
          if (catches.isLoading && catches.catches.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = catches.errorMessage;
          if (error != null) {
            return _LoadError(message: error, onRetry: catches.load);
          }
          if (catches.catches.isEmpty) {
            return const EmptyState(
              icon: Icons.phishing,
              title: 'No catches yet',
              message: 'Log your first catch to start your journal.',
            );
          }
          final spots = context
              .watch<SpotsProvider>()
              .spots
              .where((spot) => catches.countForSpot(spot.id!) > 0)
              .toList();
          final filterSpot = _filter.spotId == null
              ? null
              : context.read<SpotsProvider>().findById(_filter.spotId!);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search species or spot',
                  leading: const Icon(Icons.search),
                  trailing: [
                    if (_filter.query.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                  onChanged: _search,
                  elevation: const WidgetStatePropertyAll(0),
                ),
              ),
              CatchFilterBar(
                filter: _filter,
                spotName: filterSpot?.name,
                onToggleReleased: () =>
                    setState(() => _filter = _filter.toggleReleased()),
                onSpeciesTap: _chooseSpecies,
                onSpotTap: spots.isEmpty ? null : () => _chooseSpot(spots),
              ),
              Expanded(
                child: CatchList(
                  catches: catches.catches,
                  filter: _filter,
                  onTap: _openCatch,
                  onDelete: _deleteCatch,
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _logCatch,
        icon: const Icon(Icons.add),
        label: const Text('Log catch'),
      ),
    );
  }
}

/// Message shown when the catches cannot be loaded, with a retry button.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 8),
          Text(message),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
