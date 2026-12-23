import 'package:flutter/material.dart';

/// Legacy background wrapper kept for API compatibility.
///
/// Renders [child] directly on the shared neutral theme surface without
/// decorative kente, triangle, diamond, or dot textures.
class GriotSvgPatternBackground extends StatelessWidget {
  const GriotSvgPatternBackground({
    super.key,
    required this.child,
    this.pattern = GriotPattern.dots,
    this.opacity = 0.0,
    this.color,
    this.cellSize = 32,
  });

  final Widget child;
  final GriotPattern pattern;
  final double opacity;
  final Color? color;
  final double cellSize;

  @override
  Widget build(BuildContext context) => child;
}

/// Kept for source compatibility; decorative textures are disabled app-wide.
enum GriotPattern { triangles, diamonds, dots, kente }
