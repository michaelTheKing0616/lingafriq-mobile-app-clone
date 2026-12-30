
import 'package:flutter/material.dart';

import 'emblem_catalog.g.dart';
import 'emblem_svg.dart';

/// Looks up an emblem by namespaced catalog key, then by bare id.
/// Catalogs reuse ids (streak_7 is "Hot Streak" in badges but "Week Warrior"
/// in achievements), so callers should pass the catalog when they know it.
String? emblemSourceFor(String id, {String? catalog}) {
  if (catalog != null) {
    final String? s = kEmblemSvg['$catalog:$id'];
    if (s != null) return s;
  }
  final String? direct = kEmblemSvg[id];
  if (direct != null) return direct;
  for (final String c in const <String>[
    'badge',
    'achievement',
    'milestone',
    'competence',
    'server',
    'quality',
  ]) {
    final String? s = kEmblemSvg['$c:$id'];
    if (s != null) return s;
  }
  return null;
}

class _SvgPainter extends CustomPainter {
  _SvgPainter(this.source, {this.locked = false});
  final String source;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    if (locked) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = const Color(0x59000000),
      );
    }
    EmblemSvg.parse(source).paint(canvas, size);
    if (locked) canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SvgPainter old) =>
      old.source != source || old.locked != locked;
}

/// Collectible badge emblem. Falls back to a neutral pendant, never an emoji.
class CollectibleBadgeIcon extends StatelessWidget {
  const CollectibleBadgeIcon({
    super.key,
    required this.id,
    this.catalog,
    this.size = 48,
    this.locked = false,
    this.semanticLabel,
  });

  final String id;
  final String? catalog;
  final double size;
  final bool locked;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final String source =
        emblemSourceFor(id, catalog: catalog) ?? kEmblemSvg['milestone:firstBadge']!;
    final Widget art = CustomPaint(
      size: Size.square(size),
      painter: _SvgPainter(source, locked: locked),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: art);
    return Semantics(label: semanticLabel, image: true, child: art);
  }
}

enum WalletCurrency { cowries, manillas }

/// Currency icon: cowrie for Cowries, manilla for Manillas.
class CurrencyIcon extends StatelessWidget {
  const CurrencyIcon({
    super.key,
    required this.currency,
    this.size = 24,
    this.semanticLabel,
  });

  final WalletCurrency currency;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget art = CustomPaint(
      size: Size.square(size),
      painter: _SvgPainter(
        currency == WalletCurrency.cowries
            ? (size <= 32 ? kCowrieSmallSvg : kCowrieSvg)
            : kManillaSvg,
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: art);
    return Semantics(label: semanticLabel, image: true, child: art);
  }
}
