import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Map pin for a fishing spot, with a star when it is a favorite.
class SpotMarker extends StatelessWidget {
  const SpotMarker({super.key, required this.isFavorite});

  static const double size = 44;

  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Icon(
          Icons.location_on,
          size: size,
          color: AppTheme.seed,
          shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Icon(
            isFavorite ? Icons.star : Icons.circle,
            size: isFavorite ? 16 : 12,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
