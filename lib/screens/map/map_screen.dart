import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/router.dart';
import '../../data/services/location_service.dart';
import '../../providers/catches_provider.dart';
import '../../models/spot.dart';
import '../../providers/spots_provider.dart';
import 'catch_marker.dart';
import 'map_filter.dart';
import 'map_layer_chips.dart';
import 'spot_marker.dart';
import 'spot_sheet.dart';
import 'user_location_marker.dart';

/// Home screen with a full-screen map of the user's spots and catches.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  MapFilter _filter = const MapFilter();
  LatLng? _userPosition;
  bool _isLocating = false;

  /// Releases the map controller when the screen is removed.
  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Shows a short message at the bottom of the screen.
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Opens the details sheet of a spot and runs the action picked there.
  Future<void> _openSpot(Spot spot) async {
    final action = await showModalBottomSheet<SpotSheetAction>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SpotSheet(spotId: spot.id!, userPosition: _userPosition),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case SpotSheetAction.edit:
        await _editSpot(spot.id!);
      case SpotSheetAction.delete:
        await _deleteSpot(spot);
      case SpotSheetAction.forecast:
        await context.push<void>(AppRoutes.spotWeather(spot.id!));
      case SpotSheetAction.logCatch:
        await _logCatchAt(spot);
    }
  }

  /// Opens the catch form at a spot and confirms when the catch is saved.
  Future<void> _logCatchAt(Spot spot) async {
    final saved = await context.push<bool>(
      AppRoutes.newCatch(
        position: LatLng(spot.latitude, spot.longitude),
        spotId: spot.id,
      ),
    );
    if (saved == true && mounted) _showMessage('Catch saved');
  }

  /// Opens the edit form of a spot and confirms when the changes are saved.
  Future<void> _editSpot(int spotId) async {
    final saved = await context.push<bool>(AppRoutes.editSpot(spotId));
    if (saved == true && mounted) _showMessage('Spot updated');
  }

  /// Asks for confirmation, deletes the spot and reloads its catches.
  Future<void> _deleteSpot(Spot spot) async {
    final spots = context.read<SpotsProvider>();
    final catches = context.read<CatchesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete spot?'),
        content: Text('"${spot.name}" will be deleted. Its catches are kept.'),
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
    if (confirmed != true) return;
    try {
      await spots.delete(spot.id!);
      await catches.load();
      if (mounted) _showMessage('Spot deleted');
    } catch (_) {
      if (mounted) _showMessage('Could not delete the spot. Try again.');
    }
  }

  /// Opens the new spot form at the pressed point and confirms when saved.
  Future<void> _addSpotAt(LatLng point) async {
    final saved = await context.push<bool>(AppRoutes.newSpot(point));
    if (saved == true && mounted) _showMessage('Spot saved');
  }

  /// Finds the user and centers the map, showing errors only if they asked.
  Future<void> _locateUser({required bool userRequested}) async {
    final locationService = context.read<LocationService>();
    setState(() => _isLocating = true);
    try {
      final position = await locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() => _userPosition = position);
      _mapController.move(position, MapConstants.userZoom);
    } on LocationException catch (error) {
      if (mounted && userRequested) _showLocationError(error.failure);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Shows why the location failed, with a shortcut to settings if blocked.
  void _showLocationError(LocationFailure failure) {
    final locationService = context.read<LocationService>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure.message),
        action: failure == LocationFailure.deniedForever
            ? SnackBarAction(
                label: 'Settings',
                onPressed: locationService.openAppSettings,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: MapConstants.defaultCenter,
                initialZoom: MapConstants.defaultZoom,
                minZoom: MapConstants.minZoom,
                maxZoom: MapConstants.maxZoom,
                onMapReady: () => _locateUser(userRequested: false),
                onLongPress: (tapPosition, point) => _addSpotAt(point),
              ),
              children: [
                TileLayer(
                  urlTemplate: MapConstants.tileUrl,
                  userAgentPackageName: AppConstants.packageId,
                ),
                Consumer<CatchesProvider>(
                  builder: (context, catches, child) => MarkerLayer(
                    markers: [
                      for (final entry in _filter.visibleCatches(
                        catches.catches,
                      ))
                        Marker(
                          point: LatLng(entry.latitude, entry.longitude),
                          width: CatchMarker.tapSize,
                          height: CatchMarker.tapSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push<void>(
                              AppRoutes.catchDetail(entry.id!),
                            ),
                            child: const Center(
                              child: SizedBox.square(
                                dimension: CatchMarker.size,
                                child: CatchMarker(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Consumer<SpotsProvider>(
                  builder: (context, spots, child) => MarkerLayer(
                    markers: [
                      for (final spot in _filter.visibleSpots(spots.spots))
                        Marker(
                          point: LatLng(spot.latitude, spot.longitude),
                          width: SpotMarker.size,
                          height: SpotMarker.size,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () => _openSpot(spot),
                            child: SpotMarker(isFavorite: spot.isFavorite),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_userPosition != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _userPosition!,
                        width: 44,
                        height: 44,
                        child: const UserLocationMarker(),
                      ),
                    ],
                  ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(MapConstants.attribution),
                  ],
                ),
              ],
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: MapLayerChips(
                  filter: _filter,
                  onChanged: (filter) => setState(() => _filter = filter),
                ),
              ),
            ),
            Consumer<SpotsProvider>(
              builder: (context, spots, child) =>
                  spots.spots.isEmpty && !spots.isLoading
                  ? child!
                  : const SizedBox.shrink(),
              child: const Positioned(
                left: 16,
                right: 88,
                bottom: 16,
                child: _AddSpotHint(),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'My location',
          onPressed: _isLocating
              ? null
              : () => _locateUser(userRequested: true),
          child: _isLocating
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Icon(Icons.my_location),
        ),
      ),
    );
  }
}

/// Floating tip that tells the user how to add their first spot.
class _AddSpotHint extends StatelessWidget {
  const _AddSpotHint();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.touch_app_outlined),
            SizedBox(width: 12),
            Expanded(child: Text('Long-press the map to add a spot')),
          ],
        ),
      ),
    );
  }
}
