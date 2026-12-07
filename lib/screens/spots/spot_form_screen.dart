import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/spot.dart';
import '../../models/spot_type.dart';
import '../../providers/spots_provider.dart';
import '../../widgets/empty_state.dart';

/// Form to create a new fishing spot or edit an existing one.
class SpotFormScreen extends StatefulWidget {
  const SpotFormScreen.create({super.key, required LatLng this.position})
    : spotId = null;

  const SpotFormScreen.edit({super.key, required int this.spotId})
    : position = null;

  final LatLng? position;
  final int? spotId;

  static const int maxNameLength = 60;
  static const int maxNotesLength = 500;

  @override
  State<SpotFormScreen> createState() => _SpotFormScreenState();
}

class _SpotFormScreenState extends State<SpotFormScreen> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  Spot? _original;
  late LatLng _position;
  SpotType _type = SpotType.beach;
  bool _isFavorite = false;
  bool _isSaving = false;

  bool get _isEditing => widget.spotId != null;

  /// Fills the form with the spot being edited, or with the new position.
  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _original = context.read<SpotsProvider>().findById(widget.spotId!);
    }
    final original = _original;
    if (original != null) {
      _nameController.text = original.name;
      _notesController.text = original.notes ?? '';
      _type = original.type;
      _isFavorite = original.isFavorite;
      _position = LatLng(original.latitude, original.longitude);
    } else {
      _position = widget.position ?? const LatLng(0, 0);
    }
  }

  /// Releases the text controllers.
  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Checks that the name is filled in and not too long.
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Enter a name for the spot.';
    if (name.length > SpotFormScreen.maxNameLength) {
      return 'Use at most ${SpotFormScreen.maxNameLength} characters.';
    }
    return null;
  }

  /// Validates the form, saves the spot and closes the screen on success.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final notes = _notesController.text.trim();
    final spot = Spot(
      id: _original?.id,
      name: _nameController.text.trim(),
      type: _type,
      latitude: _position.latitude,
      longitude: _position.longitude,
      notes: notes.isEmpty ? null : notes,
      isFavorite: _isFavorite,
      createdAt: _original?.createdAt ?? DateTime.now().toUtc(),
    );

    final spots = context.read<SpotsProvider>();
    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await spots.update(spot);
      } else {
        await spots.add(spot);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the spot. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && _original == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.location_off_outlined,
          title: 'Spot not found',
          message: 'This spot may have been deleted.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit spot' : 'New spot'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                prefixIcon: Icon(Icons.place_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: _validateName,
            ),
            const SizedBox(height: 20),
            Text('Type', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            _SpotTypeChips(
              selected: _type,
              onSelected: (type) => setState(() => _type = type),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 5,
              maxLength: SpotFormScreen.maxNotesLength,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Favorite'),
              secondary: const Icon(Icons.star_outline),
              value: _isFavorite,
              onChanged: (value) => setState(() => _isFavorite = value),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.my_location),
              title: const Text('Location'),
              subtitle: Text(
                '${_position.latitude.toStringAsFixed(5)}, '
                '${_position.longitude.toStringAsFixed(5)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Choice chips to pick the type of a spot.
class _SpotTypeChips extends StatelessWidget {
  const _SpotTypeChips({required this.selected, required this.onSelected});

  final SpotType selected;
  final ValueChanged<SpotType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final type in SpotType.values)
          ChoiceChip(
            label: Text(type.label),
            selected: type == selected,
            onSelected: (_) => onSelected(type),
          ),
      ],
    );
  }
}
