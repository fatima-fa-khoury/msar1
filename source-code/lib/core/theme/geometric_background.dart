import 'package:flutter/material.dart';

/// The exact approved ornament asset, shared by every page shell and filter panel.
class GeometricBackground extends StatelessWidget {
  const GeometricBackground({
    super.key,
    required this.child,
    this.dark = false,
  });
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(
        image: const ExactAssetImage(
          'assets/branding/geometric-pattern.png',
          scale: 4,
        ),
        repeat: ImageRepeat.repeat,
        opacity: dark ? 0.13 : 0.10,
        colorFilter: const ColorFilter.mode(Color(0xFFB9A779), BlendMode.srcIn),
      ),
    ),
    child: child,
  );
}
