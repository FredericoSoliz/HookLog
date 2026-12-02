import 'package:flutter/material.dart';

/// Bottom sheet that lists the species logged so far and returns the one
/// tapped.
class SpeciesPickerSheet extends StatelessWidget {
  const SpeciesPickerSheet({super.key, required this.species});

  final List<String> species;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Choose a species',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: species.length,
              itemBuilder: (context, index) => ListTile(
                leading: const Icon(Icons.phishing),
                title: Text(species[index]),
                onTap: () => Navigator.of(context).pop(species[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
