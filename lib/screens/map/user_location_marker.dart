import 'package:flutter/material.dart';

/// Blue dot with a soft halo that marks the user position on the map.
class UserLocationMarker extends StatelessWidget {
  const UserLocationMarker({super.key});

  static const Color _blue = Color(0xFF1A73E8);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _blue.withValues(alpha: 0.18),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _blue,
          border: Border.all(color: Colors.white, width: 3),
        ),
      ),
    );
  }
}
