import 'package:flutter/material.dart';

import '../../core/utils/catch_validation.dart';

/// Species text field that suggests the species already logged.
class SpeciesField extends StatelessWidget {
  const SpeciesField({
    super.key,
    required this.initialValue,
    required this.knownSpecies,
    required this.onChanged,
  });

  final String initialValue;
  final List<String> knownSpecies;
  final ValueChanged<String> onChanged;

  /// Returns the known species that contain the typed text.
  Iterable<String> _suggestions(TextEditingValue value) {
    final query = value.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return knownSpecies.where(
      (species) =>
          species.toLowerCase().contains(query) &&
          species.toLowerCase() != query,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: initialValue),
      optionsBuilder: _suggestions,
      onSelected: onChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: const InputDecoration(
            labelText: 'Species *',
            prefixIcon: Icon(Icons.phishing),
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.sentences,
          validator: validateSpecies,
          onChanged: onChanged,
          onFieldSubmitted: (_) => onSubmitted(),
        );
      },
    );
  }
}
