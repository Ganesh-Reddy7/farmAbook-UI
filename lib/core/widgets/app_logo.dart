import 'package:flutter/material.dart';

/// The app icon as a rounded square.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      // The image has a wide empty margin, so zoom in on the drawing
      child: Transform.scale(
        scale: 1.25,
        child: Image.asset(
          'assets/icon/Upgraded_Icon.png',
          width: size,
          height: size,
          cacheWidth: 256,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
