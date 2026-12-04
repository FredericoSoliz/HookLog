import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Small coral dot that marks where a catch was made.
class CatchMarker extends StatelessWidget {
  const CatchMarker({super.key});

  static const double size = 18;
  static const double tapSize = 36;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.coral,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
      ),
    );
  }
}
