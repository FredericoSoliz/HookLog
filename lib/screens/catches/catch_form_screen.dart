import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/router.dart';
import '../../core/utils/catch_validation.dart';
import '../../core/utils/formatting.dart';
import '../../data/services/location_service.dart';
import '../../data/services/photo_storage.dart';
import '../../models/app_settings.dart';
import '../../models/catch_entry.dart';
import '../../models/fishing_technique.dart';
import '../../models/spot.dart';
import '../../models/weather_snapshot.dart';
import '../../providers/catches_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/spots_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/empty_state.dart';
import 'catch_location_field.dart';
import 'catch_photo_field.dart';
import 'catch_time_tile.dart';
import 'species_field.dart';
import 'spot_picker_sheet.dart';

/// Form to log a new catch or edit an existing one.
class CatchFormScreen extends StatefulWidget {
  const CatchFormScreen.create({super.key, this.position, this.spotId})
    : catchId = null;

  const CatchFormScreen.edit({super.key, required int this.catchId})
    : position = null,
      spotId = null;

  final LatLng? position;
  final int? spotId;
  final int? catchId;

  static const double maxWeight = 1000;
  static const double maxLength = 1000;
  static const int maxNotesLength = 500;

  @override
  State<CatchFormScreen> createState() => _CatchFormScreenState();
}

class _CatchFormScreenState extends State<CatchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final _weightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _baitController = TextEditingController();
  final _notesController = TextEditingController();

  CatchEntry? _original;
  late final AppSettings _settings;
  late final PhotoStorage _photos;
  String? _photoFile;
  bool _isPickingPhoto = false;
  bool _saved = false;
  LatLng? _position;
  int? _spotId;
  bool _isLocating = false;
  String? _locationError;
  String _species = '';
  FishingTechnique? _technique;
  DateTime _caughtAt = DateTime.now();
  String? _timeError;
  bool _released = false;
  bool _isSaving = false;

  bool get _isEditing => widget.catchId != null;

  /// Fills the form with the catch being edited, or with the new place.
  @override
  void initState() {
    super.initState();
    _settings = context.read<SettingsProvider>().settings;
    _photos = context.read<PhotoStorage>();
    if (_isEditing) {
      _original = context.read<CatchesProvider>().findById(widget.catchId!);
    }
    final original = _original;
    if (original == null) {
      _startNewCatch();
      return;
    }
    _species = original.species;
    _technique = original.technique;
    _caughtAt = original.caughtAt.toLocal();
    _released = original.released;
    _position = LatLng(original.latitude, original.longitude);
    _spotId = original.spotId;
    _photoFile = original.photoFile;
    _baitController.text = original.bait ?? '';
    _notesController.text = original.notes ?? '';
    if (original.weightKg != null) {
      final weight = _settings.weightUnit.fromKg(original.weightKg!);
      _weightController.text = formatDecimal(weight, 2);
    }
    if (original.lengthCm != null) {
      final length = _settings.lengthUnit.fromCm(original.lengthCm!);
      _lengthController.text = formatDecimal(length, 1);
    }
  }

  /// Uses the given spot or position, or looks for the user if there is none.
  void _startNewCatch() {
    final spotId = widget.spotId;
    final spot = spotId == null
        ? null
        : context.read<SpotsProvider>().findById(spotId);
    _spotId = spot?.id;
    _position =
        widget.position ??
        (spot == null ? null : LatLng(spot.latitude, spot.longitude));
    if (_position == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _useMyLocation(automatic: true);
      });
    }
  }

  /// Releases the text controllers and drops a photo that was not saved.
  @override
  void dispose() {
    if (!_saved) _discardNewPhoto();
    _weightController.dispose();
    _lengthController.dispose();
    _baitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Sets the place of the catch, linked to a spot or not.
  void _setLocation(LatLng position, {int? spotId}) {
    setState(() {
      _position = position;
      _spotId = spotId;
      _locationError = null;
    });
  }

  /// Opens the list of spots and uses the one picked.
  Future<void> _chooseSpot() async {
    final spots = context.read<SpotsProvider>().spots;
    final spot = await showModalBottomSheet<Spot>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SpotPickerSheet(spots: spots, selectedId: _spotId),
    );
    if (spot == null) return;
    _setLocation(LatLng(spot.latitude, spot.longitude), spotId: spot.id);
  }

  /// Uses the GPS position; an automatic lookup never replaces a chosen place.
  Future<void> _useMyLocation({bool automatic = false}) async {
    final locationService = context.read<LocationService>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isLocating = true);
    try {
      final position = await locationService.getCurrentPosition();
      if (!mounted || (automatic && _position != null)) return;
      _setLocation(position);
    } on LocationException catch (error) {
      if (!automatic) {
        messenger.showSnackBar(SnackBar(content: Text(error.failure.message)));
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Opens the map picker and uses the point chosen there.
  Future<void> _pickOnMap() async {
    final start = _position ?? MapConstants.defaultCenter;
    final point = await context.push<LatLng>(AppRoutes.pickLocation(start));
    if (point != null && mounted) _setLocation(point);
  }

  /// Deletes the current photo if it was added in this form.
  void _discardNewPhoto() {
    final photo = _photoFile;
    if (photo != null && photo != _original?.photoFile) _photos.delete(photo);
  }

  /// Takes or chooses a photo, warning when it cannot be obtained.
  Future<void> _pickPhoto(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isPickingPhoto = true);
    try {
      final photo = await _photos.pick(source);
      if (photo == null) return;
      if (!mounted) {
        _photos.delete(photo);
        return;
      }
      _discardNewPhoto();
      setState(() => _photoFile = photo);
    } on PhotoException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  /// Removes the photo from the catch.
  void _removePhoto() {
    _discardNewPhoto();
    setState(() => _photoFile = null);
  }

  /// Keeps the saved weather unless the time or place of the catch changed.
  Future<WeatherSnapshot?> _weatherFor(LatLng position) {
    final original = _original;
    final unchanged =
        original != null &&
        original.caughtAt.isAtSameMomentAs(_caughtAt) &&
        original.latitude == position.latitude &&
        original.longitude == position.longitude;
    if (unchanged) return Future.value(original.weather);
    return context.read<WeatherProvider>().snapshotAt(
      position.latitude,
      position.longitude,
      _caughtAt,
    );
  }

  /// Returns the trimmed text of a field, or null when it is empty.
  String? _textOrNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  /// Builds the catch from the form, storing weight and length in metric.
  CatchEntry _buildCatch(LatLng position, WeatherSnapshot? weather) {
    final weight = parseDecimal(_weightController.text);
    final length = parseDecimal(_lengthController.text);
    return CatchEntry(
      id: _original?.id,
      species: _species.trim(),
      weightKg: weight == null ? null : _settings.weightUnit.toKg(weight),
      lengthCm: length == null ? null : _settings.lengthUnit.toCm(length),
      bait: _textOrNull(_baitController),
      technique: _technique,
      caughtAt: _caughtAt.toUtc(),
      latitude: position.latitude,
      longitude: position.longitude,
      spotId: _spotId,
      photoFile: _photoFile,
      released: _released,
      notes: _textOrNull(_notesController),
      weather: weather,
    );
  }

  /// Validates the form, adds the weather, saves the catch and closes.
  Future<void> _save() async {
    final timeError = validateCatchTime(_caughtAt, DateTime.now());
    final locationError = _position == null
        ? 'Choose where you caught it.'
        : null;
    final fieldsValid = _formKey.currentState!.validate();
    setState(() {
      if (!fieldsValid) _autovalidate = AutovalidateMode.onUserInteraction;
      _timeError = timeError;
      _locationError = locationError;
    });
    if (!fieldsValid || timeError != null || locationError != null) return;

    final position = _position!;
    final catches = context.read<CatchesProvider>();
    setState(() => _isSaving = true);
    try {
      final entry = _buildCatch(position, await _weatherFor(position));
      if (_isEditing) {
        await catches.update(entry);
      } else {
        await catches.add(entry);
      }
      _saved = true;
      final oldPhoto = _original?.photoFile;
      if (oldPhoto != null && oldPhoto != _photoFile) _photos.delete(oldPhoto);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the catch. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && _original == null) {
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
        title: Text(_isEditing ? 'Edit catch' : 'New catch'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CatchPhotoField(
              photo: _photoFile == null ? null : _photos.fileFor(_photoFile!),
              isPicking: _isPickingPhoto,
              onPick: _pickPhoto,
              onRemove: _removePhoto,
            ),
            const SizedBox(height: 8),
            SpeciesField(
              initialValue: _species,
              knownSpecies: context.read<CatchesProvider>().knownSpecies,
              onChanged: (value) => _species = value,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _NumberField(
                    controller: _weightController,
                    label: 'Weight',
                    unit: _settings.weightUnit.symbol,
                    icon: Icons.scale_outlined,
                    max: CatchFormScreen.maxWeight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NumberField(
                    controller: _lengthController,
                    label: 'Length',
                    unit: _settings.lengthUnit.symbol,
                    icon: Icons.straighten,
                    max: CatchFormScreen.maxLength,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _baitController,
              decoration: const InputDecoration(
                labelText: 'Bait',
                prefixIcon: Icon(Icons.bug_report_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            _TechniqueField(
              value: _technique,
              onChanged: (value) => setState(() => _technique = value),
            ),
            const SizedBox(height: 8),
            CatchTimeTile(
              time: _caughtAt,
              errorText: _timeError,
              onChanged: (time) => setState(() {
                _caughtAt = time;
                _timeError = null;
              }),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Released'),
              subtitle: const Text('Put back in the water'),
              secondary: const Icon(Icons.water),
              value: _released,
              onChanged: (value) => setState(() => _released = value),
            ),
            CatchLocationField(
              position: _position,
              spot: _spotId == null
                  ? null
                  : context.read<SpotsProvider>().findById(_spotId!),
              isLocating: _isLocating,
              hasSpots: context.read<SpotsProvider>().spots.isNotEmpty,
              errorText: _locationError,
              onChooseSpot: _chooseSpot,
              onUseMyLocation: _useMyLocation,
              onPickOnMap: _pickOnMap,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 5,
              maxLength: CatchFormScreen.maxNotesLength,
            ),
          ],
        ),
      ),
    );
  }
}

/// Drop-down to pick the fishing technique, which may be left unset.
class _TechniqueField extends StatelessWidget {
  const _TechniqueField({required this.value, required this.onChanged});

  final FishingTechnique? value;
  final ValueChanged<FishingTechnique?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<FishingTechnique?>(
      initialValue: value,
      decoration: const InputDecoration(
        labelText: 'Technique',
        prefixIcon: Icon(Icons.sports_handball_outlined),
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem(child: Text('Not set')),
        for (final technique in FishingTechnique.values)
          DropdownMenuItem(value: technique, child: Text(technique.label)),
      ],
      onChanged: onChanged,
    );
  }
}

/// Optional decimal field with the unit shown after the value.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
    required this.max,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final double max;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: '$label ($unit)',
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) => validatePositiveNumber(value, max: max),
    );
  }
}
