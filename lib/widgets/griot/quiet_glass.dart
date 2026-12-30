import 'dart:ui';

import 'package:flutter/material.dart';

/// Approved "quiet glass" finish for FLOATING elements only (top stats bar,
/// bottom nav, sticky headers, sheets, dialogs, lesson Check bar). Never use
/// it on normal cards that sit in the page.
///
/// 88% warm off-white (light) / warm charcoal (dark) fill, 14px backdrop
/// blur, 1px hairline that is slightly lighter along the top edge, and a
/// soft short shadow. No gradients, glows or shine.
///
/// Falls back to a solid fill (no blur) when [solid] is true, when
/// [QuietGlass.lowEndDevice] is set, or when the platform asks for high
/// contrast (used as the reduce-transparency signal).
class QuietGlass extends StatelessWidget {
  const QuietGlass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.padding,
    this.solid = false,
    this.showShadow = true,
    this.shadowUp = false,
    this.hairline = QuietGlassHairline.all,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool solid;
  final bool showShadow;
  final bool shadowUp;
  final QuietGlassHairline hairline;

  /// Low-end phone flag: set at startup from device capability if known.
  static bool lowEndDevice = false;

  static const double opacity = 0.88;
  static const double blurSigma = 14;
  static const Color lightFill = Color(0xFFFAF6F1);
  static const Color darkFill = Color(0xFF2A2421);

  static bool useSolid(BuildContext context, bool solid) =>
      solid || lowEndDevice || MediaQuery.highContrastOf(context);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fallback = useSolid(context, solid);
    final base = isDark ? darkFill : lightFill;
    final side = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF2B2320).withValues(alpha: 0.08);
    final top = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.9);
    final sideLine = BorderSide(color: side);

    Widget panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fallback ? base : base.withValues(alpha: opacity),
        borderRadius: borderRadius,
        border: hairline == QuietGlassHairline.bottomOnly
            ? Border(bottom: sideLine)
            : Border.all(color: side),
      ),
      child: child,
    );
    if (hairline == QuietGlassHairline.all) {
      // Top edge slightly lighter than the rest of the 1px hairline.
      panel = CustomPaint(
        foregroundPainter: _QuietGlassTopEdge(top, borderRadius),
        child: panel,
      );
    }
    if (!fallback) {
      panel = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: panel,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                  blurRadius: 8,
                  offset: Offset(0, shadowUp ? -2 : 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(borderRadius: borderRadius, child: panel),
    );
  }
}

enum QuietGlassHairline { all, bottomOnly }

class _QuietGlassTopEdge extends CustomPainter {
  const _QuietGlassTopEdge(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size).deflate(0.5);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, rrect.tlRadiusY + 1));
    canvas.drawRRect(rrect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_QuietGlassTopEdge old) =>
      old.color != color || old.radius != radius;
}
