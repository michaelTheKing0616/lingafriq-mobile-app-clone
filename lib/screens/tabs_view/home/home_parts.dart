import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

/// Bundled illustrations for languages that ship with their own art.
const Map<String, String> kLanguageArtAssets = {
  'afrikaans': 'assets/images/lang_afrikaans.png',
  'amharic': 'assets/images/lang_amharic.png',
  'hausa': 'assets/images/lang_hausa.png',
  'igala': 'assets/images/igala.png',
  'igbo': 'assets/images/lang_igbo.png',
  'lingala': 'assets/images/lang_lingala.png',
  'pidgin': 'assets/images/pidgin.png',
  'shona': 'assets/images/lang_shona.png',
  'somali': 'assets/images/lang_somali.png',
  'swahili': 'assets/images/lang_swahili.png',
  'tiv': 'assets/images/tiv.png',
  'twi': 'assets/images/lang_twi.png',
  'wolof': 'assets/images/lang_wolof.png',
  'xhosa': 'assets/images/lang_xhosa.png',
  'yoruba': 'assets/images/lang_yoruba.png',
  'zulu': 'assets/images/lang_zulu.png',
};

/// Geometric motifs drawn in code (no copied artwork); each language gets
/// its own so tiles read apart even in greyscale.
enum LanguageMotif {
  waves,
  circles,
  triangles,
  lozenges,
  chevrons,
  stripes,
  dots,
  steps,
}

/// A language's designed identity: palette, motif, native-script name and
/// a short greeting in the language itself.
@immutable
class LanguageIdentity {
  const LanguageIdentity({
    required this.base,
    required this.accent,
    required this.motif,
    this.native,
    this.greeting,
  });

  /// Tile fill; white text on it clears 4.5:1 (see the contrast test).
  final Color base;

  /// Lighter partner hue used by the motif.
  final Color accent;
  final LanguageMotif motif;
  final String? native;
  final String? greeting;
}

/// Known languages. Hues are spread around the wheel so neighbours differ.
Map<String, LanguageIdentity> kLanguageIdentities() => {
  'swahili': const LanguageIdentity(
    base: LingAfriqTokens.hexFF0B6262,
    accent: LingAfriqTokens.hexFF5FD0C4,
    motif: LanguageMotif.waves,
    native: 'Kiswahili',
    greeting: 'Habari',
  ),
  'yoruba': LanguageIdentity(
    base: ModernGriotColors.primary,
    accent: ModernGriotColors.brandOrange,
    motif: LanguageMotif.circles,
    native: 'Yorùbá',
    greeting: l10nEn().shellKB,
  ),
  'hausa': LanguageIdentity(
    base: LingAfriqTokens.hexFF8A4A10,
    accent: LingAfriqTokens.hexFFF2B35B,
    motif: LanguageMotif.lozenges,
    native: l10nEn().shellHarshenHausa,
    greeting: 'Sannu',
  ),
  'zulu': const LanguageIdentity(
    base: LingAfriqTokens.hexFF8A2D4F,
    accent: LingAfriqTokens.hexFFF59AB8,
    motif: LanguageMotif.triangles,
    native: 'isiZulu',
    greeting: 'Sawubona',
  ),
  'igbo': LanguageIdentity(
    base: LingAfriqTokens.hexFF1F6B3A,
    accent: LingAfriqTokens.hexFF8EE0A6,
    motif: LanguageMotif.lozenges,
    native: l10nEn().shellAsSIgbo,
    greeting: 'Nnọọ',
  ),
  'amharic': const LanguageIdentity(
    base: LingAfriqTokens.hexFF5B3A9A,
    accent: LingAfriqTokens.hexFFC6B2FF,
    motif: LanguageMotif.steps,
    native: 'አማርኛ',
    greeting: 'ሰላም',
  ),
  'twi': const LanguageIdentity(
    base: LingAfriqTokens.hexFF9C3B12,
    accent: LingAfriqTokens.hexFFFFB27A,
    motif: LanguageMotif.chevrons,
    native: 'Twi',
    greeting: 'Akwaaba',
  ),
  'xhosa': const LanguageIdentity(
    base: LingAfriqTokens.hexFF2F4F7A,
    accent: LingAfriqTokens.hexFF9CC3F5,
    motif: LanguageMotif.stripes,
    native: 'isiXhosa',
    greeting: 'Molo',
  ),
  'pidgin': LanguageIdentity(
    base: LingAfriqTokens.hexFF6A5A0A,
    accent: LingAfriqTokens.hexFFF2D65B,
    motif: LanguageMotif.dots,
    native: 'Naijá',
    greeting: l10nEn().shellHowFar,
  ),
  'igala': const LanguageIdentity(
    base: LingAfriqTokens.hexFF7A2E2E,
    accent: LingAfriqTokens.hexFFF0A08A,
    motif: LanguageMotif.chevrons,
    native: 'Igala',
  ),
  'tiv': const LanguageIdentity(
    base: LingAfriqTokens.hexFF3F5E1A,
    accent: LingAfriqTokens.hexFFC4E58A,
    motif: LanguageMotif.stripes,
    native: 'Tiv',
  ),
  'somali': const LanguageIdentity(
    base: LingAfriqTokens.hexFF155A8A,
    accent: LingAfriqTokens.hexFF8CCBF5,
    motif: LanguageMotif.dots,
    native: 'Af-Soomaali',
    greeting: 'Salaan',
  ),
  'shona': const LanguageIdentity(
    base: LingAfriqTokens.hexFF6B4423,
    accent: LingAfriqTokens.hexFFE8B98A,
    motif: LanguageMotif.steps,
    native: 'chiShona',
    greeting: 'Mhoro',
  ),
  'lingala': const LanguageIdentity(
    base: LingAfriqTokens.hexFF0F5E4A,
    accent: LingAfriqTokens.hexFF7FE0C2,
    motif: LanguageMotif.triangles,
    native: 'Lingála',
    greeting: 'Mbote',
  ),
  'kinyarwanda': const LanguageIdentity(
    base: LingAfriqTokens.hexFF3A5A8C,
    accent: LingAfriqTokens.hexFFB5D0FF,
    motif: LanguageMotif.waves,
    native: 'Ikinyarwanda',
    greeting: 'Muraho',
  ),
  'wolof': LanguageIdentity(
    base: LingAfriqTokens.hexFF7A3F6E,
    accent: LingAfriqTokens.hexFFF0B0E0,
    motif: LanguageMotif.circles,
    native: 'Wolof',
    greeting: l10nEn().shellNangaDef,
  ),
};

/// Bundled illustration for [name], if any.
String? languageArtAsset(String name) {
  final n = name.toLowerCase();
  for (final e in kLanguageArtAssets.entries) {
    if (n.contains(e.key)) return e.value;
  }
  return null;
}

int _stableHash(String s) {
  var h = 0;
  for (final c in s.toLowerCase().codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// Identity for [name]: the curated one, else a stable generated one
/// (hue from the name, dark enough for white text, motif from the name).
LanguageIdentity languageIdentity(String name) {
  final n = name.toLowerCase();
  for (final e in kLanguageIdentities().entries) {
    if (n.contains(e.key)) return e.value;
  }
  final h = _stableHash(n);
  final hue = (h % 360).toDouble();
  return LanguageIdentity(
    base: HSLColor.fromAHSL(1, hue, 0.55, 0.28).toColor(),
    accent: HSLColor.fromAHSL(1, hue, 0.75, 0.72).toColor(),
    motif: LanguageMotif.values[h % LanguageMotif.values.length],
  );
}

/// Stable per-language tile colour (same name, same colour, every launch).
Color languageTileColor(String name) => languageIdentity(name).base;

/// Monogram from the native-script name when we have it.
String languageMonogram(String name) {
  final t = (languageIdentity(name).native ?? name).trim();
  if (t.isEmpty) return '?';
  // Skip lowercase prefixes like "isi"/"chi"/"Af-" so isiZulu reads "Z".
  final m = RegExp(r'[A-ZÀ-Ý]').firstMatch(t);
  final ch = m == null ? t.characters.first : m.group(0)!;
  return ch.toUpperCase();
}

/// Brand-safe flat editorial colours for Home art cards:
/// #C7463A crimson, #EB8937 warm orange (dark ink), #F7CB46 gold (dark ink),
/// terracotta, plum, espresso, ochre, warm charcoal, burnt sienna.
/// No navy, no #1B7340/green, no gradients. All pairs clear AA contrast.
typedef HomeCardPalette = ({Color bg, Color fg, Color chipBg, Color chipFg});

const List<HomeCardPalette> _kHomeCardPalettes = <HomeCardPalette>[
  (
    bg: Color(0xFFC7463A),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF9F3329),
    chipFg: Color(0xFFFFFFFF),
  ),
  (
    bg: Color(0xFFEB8937),
    fg: Color(0xFF2B2320),
    chipBg: Color(0xFFD57220),
    chipFg: Color(0xFF2B2320),
  ),
  (
    bg: Color(0xFFF7CB46),
    fg: Color(0xFF2B2320),
    chipBg: Color(0xFFDFB026),
    chipFg: Color(0xFF2B2320),
  ),
  (
    bg: Color(0xFF7A342A),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF5E261E),
    chipFg: Color(0xFFFFFFFF),
  ),
  (
    bg: Color(0xFF6B3548),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF502535),
    chipFg: Color(0xFFFFFFFF),
  ),
  (
    bg: Color(0xFF5A3921),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF422917),
    chipFg: Color(0xFFFFFFFF),
  ),
  (
    bg: Color(0xFF8A4A10),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF6B380A),
    chipFg: Color(0xFFFFFFFF),
  ),
  (
    bg: Color(0xFF4A423C),
    fg: Color(0xFFFFFFFF),
    chipBg: Color(0xFF332D29),
    chipFg: Color(0xFFFFFFFF),
  ),
];

const Map<String, int> _kNamedHomePaletteIndex = <String, int>{
  'swahili': 0,
  'yoruba': 1,
  'hausa': 6,
  'zulu': 4,
  'igbo': 2,
  'pidgin': 5,
  'amharic': 3,
  'twi': 7,
  'xhosa': 4,
  'igala': 3,
  'tiv': 1,
  'wolof': 0,
  'shona': 5,
  'somali': 6,
  'darija': 7,
};

HomeCardPalette homeLanguageCardPalette(String name) {
  final lower = name.toLowerCase();
  for (final e in _kNamedHomePaletteIndex.entries) {
    if (lower.contains(e.key)) {
      return _kHomeCardPalettes[e.value];
    }
  }
  return _kHomeCardPalettes[_stableHash(lower) % _kHomeCardPalettes.length];
}

/// A designed tile per language: remote art when the API has it, else the
/// bundled illustration framed in the language's colour, else its palette
/// and native-script monogram. When [flat] is true, renders a flat editorial
/// geometric art poster on the brand-safe palette (no gradients, no outer
/// border frame, no texture noise) with the language's code-drawn motif,
/// monogram badge, and greeting pill.
class LanguageArt extends StatelessWidget {
  const LanguageArt({
    super.key,
    required this.name,
    this.imageUrl,
    this.size,
    this.width,
    this.height,
    this.borderRadius,
    this.flat = false,
    this.showMotif = true,
    this.monogramFontSize,
  });

  final String name;
  final String? imageUrl;
  final double? size;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool flat;
  final bool showMotif;
  final double? monogramFontSize;

  @override
  Widget build(BuildContext context) {
    final s = size ?? 56.w;
    final w = width ?? s;
    final h = height ?? s;
    final id = languageIdentity(name);
    final local = _local(context, w, h, id);
    final url = imageUrl ?? '';
    final child = url.isEmpty
        ? local
        : CachedNetworkImage(
            imageUrl: url,
            width: w,
            height: h,
            fit: BoxFit.cover,
            placeholder: (_, __) => local,
            errorWidget: (_, __, ___) => local,
          );
    final radius = borderRadius ?? BorderRadius.circular(PanAfricanRadius.md);
    if (flat) {
      return SizedBox(
        width: w,
        height: h,
        child: ClipRRect(borderRadius: radius, child: child),
      );
    }
    return Container(
      width: w,
      height: h,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: id.accent,
        borderRadius: BorderRadius.circular(PanAfricanRadius.md + 2),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: child,
      ),
    );
  }

  Widget _local(
    BuildContext context,
    double w,
    double h,
    LanguageIdentity id,
  ) {
    final asset = languageArtAsset(name);
    final shortest = w < h ? w : h;
    final pal = homeLanguageCardPalette(name);
    final fgColor = flat ? pal.fg : Colors.white;
    final bgColor = flat ? pal.bg : id.base;
    final mono = Text(
      languageMonogram(name),
      textScaler: TextScaler.noScaling,
      style: PanAfricanTypography.headlineLarge(context).copyWith(
        fontWeight: FontWeight.w900,
        fontSize: monogramFontSize ?? shortest * 0.44,
        height: 1,
        color: fgColor,
        shadows: flat
            ? null
            : const [Shadow(blurRadius: 4, color: LingAfriqTokens.hex66000000)],
      ),
    );
    Widget flatBadges() {
      final greeting = id.greeting?.trim();
      return Align(
        alignment: AlignmentDirectional.bottomStart,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: pal.chipBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  languageMonogram(name),
                  textScaler: TextScaler.noScaling,
                  style: PanAfricanTypography.labelLarge(context).copyWith(
                    color: pal.chipFg,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
              if (greeting != null && greeting.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      greeting,
                      textScaler: TextScaler.noScaling,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PanAfricanTypography.labelSmall(context).copyWith(
                        color: const Color(0xFF2B2320),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    Widget scenicGreetingPill() {
      final greeting = id.greeting?.trim();
      if (greeting == null || greeting.isEmpty) {
        return const SizedBox.shrink();
      }
      return Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xF2FFFFFF),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0x14000000)),
            ),
            child: Text(
              greeting,
              textScaler: TextScaler.noScaling,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PanAfricanTypography.labelSmall(context).copyWith(
                color: const Color(0xFF1C1917),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            ),
          ),
        ),
      );
    }

    if (asset != null) {
      return Stack(
        key: const ValueKey('lang-art-image'),
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover),
          if (flat)
            scenicGreetingPill()
          else ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: id.base.withValues(alpha: 0.45),
              ),
            ),
            Align(alignment: const Alignment(0, 0.55), child: mono),
          ],
        ],
      );
    }
    return Stack(
      key: const ValueKey('lang-art-monogram'),
      fit: StackFit.expand,
      children: [
        ColoredBox(color: bgColor),
        if (showMotif)
          CustomPaint(
            key: ValueKey('motif-${id.motif.name}'),
            painter: flat
                ? _FlatPosterMotifPainter(
                    motif: id.motif,
                    base: pal.bg,
                    shade: pal.chipBg,
                    ink: pal.fg,
                  )
                : MotifPainter(id.motif, id.accent),
          ),
        if (flat) flatBadges() else Center(child: mono),
      ],
    );
  }
}

/// Paints [motif] in [color] at low alpha, kept to the tile edges so the
/// monogram in the centre stays clean.
class MotifPainter extends CustomPainter {
  const MotifPainter(this.motif, this.color);
  final LanguageMotif motif;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035;
    final f = Paint()..color = color.withValues(alpha: 0.6);
    switch (motif) {
      case LanguageMotif.waves:
        for (final y in [0.14, 0.86]) {
          final path = Path()..moveTo(0, h * y);
          for (var i = 0; i < 4; i++) {
            final x0 = w * i / 4;
            path.quadraticBezierTo(
              x0 + w / 8,
              h * y + (i.isEven ? -h * 0.07 : h * 0.07),
              x0 + w / 4,
              h * y,
            );
          }
          canvas.drawPath(path, p);
        }
      case LanguageMotif.circles:
        for (final c in [const Offset(0, 0), Offset(w, h)]) {
          for (var r = 0.18; r <= 0.42; r += 0.12) {
            canvas.drawCircle(c, w * r, p);
          }
        }
      case LanguageMotif.triangles:
        for (var i = 0; i < 5; i++) {
          final x = w * i / 4;
          canvas.drawPath(
            Path()
              ..moveTo(x - w * 0.1, h)
              ..lineTo(x, h * 0.84)
              ..lineTo(x + w * 0.1, h)
              ..close(),
            f,
          );
          canvas.drawPath(
            Path()
              ..moveTo(x - w * 0.1, 0)
              ..lineTo(x, h * 0.16)
              ..lineTo(x + w * 0.1, 0)
              ..close(),
            f,
          );
        }
      case LanguageMotif.lozenges:
        for (final y in [0.12, 0.88]) {
          for (var i = 0; i < 5; i++) {
            final cx = w * (i + 0.5) / 5, cy = h * y, d = w * 0.07;
            canvas.drawPath(
              Path()
                ..moveTo(cx, cy - d)
                ..lineTo(cx + d, cy)
                ..lineTo(cx, cy + d)
                ..lineTo(cx - d, cy)
                ..close(),
              f,
            );
          }
        }
      case LanguageMotif.chevrons:
        for (final y in [0.1, 0.82]) {
          final path = Path()..moveTo(0, h * (y + 0.06));
          for (var i = 0; i < 5; i++) {
            path
              ..lineTo(w * (i + 0.5) / 5, h * y)
              ..lineTo(w * (i + 1) / 5, h * (y + 0.06));
          }
          canvas.drawPath(path, p);
        }
      case LanguageMotif.stripes:
        for (var i = -2; i < 8; i++) {
          final x = w * i / 5;
          canvas.save();
          canvas.clipRect(Rect.fromLTWH(0, 0, w * 0.22, h));
          canvas.drawLine(Offset(x, h), Offset(x + w * 0.4, 0), p);
          canvas.restore();
          canvas.save();
          canvas.clipRect(Rect.fromLTWH(w * 0.78, 0, w * 0.22, h));
          canvas.drawLine(Offset(x, h), Offset(x + w * 0.4, 0), p);
          canvas.restore();
        }
      case LanguageMotif.dots:
        for (var i = 0; i < 6; i++) {
          for (final y in [0.1, 0.9]) {
            canvas.drawCircle(Offset(w * (i + 0.5) / 6, h * y), w * 0.03, f);
          }
        }
      case LanguageMotif.steps:
        for (final flip in [false, true]) {
          final path = Path();
          final y0 = flip ? h : 0.0, dir = flip ? -1 : 1;
          path.moveTo(0, y0 + dir * h * 0.2);
          for (var i = 0; i < 4; i++) {
            final x = w * i / 4;
            path
              ..lineTo(x + w / 8, y0 + dir * h * 0.2)
              ..lineTo(x + w / 8, y0 + dir * h * 0.08)
              ..lineTo(x + w / 4, y0 + dir * h * 0.08)
              ..lineTo(x + w / 4, y0 + dir * h * 0.2);
          }
          canvas.drawPath(path, p);
        }
    }
  }

  @override
  bool shouldRepaint(MotifPainter old) =>
      old.motif != motif || old.color != color;
}

/// Expressive full-bleed flat geometric illustration for Home art cards.
/// Uses strictly solid flat vector shapes on the brand-safe palette
/// (no gradients, no glows, no sparkles, no adire/kente textures, no green/navy).
class _FlatPosterMotifPainter extends CustomPainter {
  const _FlatPosterMotifPainter({
    required this.motif,
    required this.base,
    required this.shade,
    required this.ink,
  });

  final LanguageMotif motif;
  final Color base;
  final Color shade;
  final Color ink;

  static const Color _cream = Color(0xFFFFF8F2);
  static const Color _gold = Color(0xFFF7CB46);
  static const Color _orange = Color(0xFFEB8937);
  static const Color _espresso = Color(0xFF2B2320);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shadePaint = Paint()..color = shade;
    final inkSoft = Paint()..color = ink.withValues(alpha: 0.18);
    final inkMid = Paint()..color = ink.withValues(alpha: 0.34);
    final inkLine = Paint()
      ..color = ink.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.022).clamp(2.2, 4.0)
      ..strokeCap = StrokeCap.round;

    switch (motif) {
      case LanguageMotif.waves:
        // Coastal horizon: flat gold sun disc + layered flat wave bands.
        canvas.drawCircle(Offset(w * 0.76, h * 0.28), h * 0.22, Paint()..color = _gold);
        canvas.drawCircle(Offset(w * 0.76, h * 0.28), h * 0.14, Paint()..color = _cream);
        final back = Path()
          ..moveTo(0, h * 0.54)
          ..quadraticBezierTo(w * 0.24, h * 0.36, w * 0.50, h * 0.52)
          ..quadraticBezierTo(w * 0.76, h * 0.68, w, h * 0.46)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(back, shadePaint);
        final front = Path()
          ..moveTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.28, h * 0.56, w * 0.56, h * 0.70)
          ..quadraticBezierTo(w * 0.80, h * 0.82, w, h * 0.66)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(front, Paint()..color = _espresso.withValues(alpha: 0.24));
        final crest = Path()
          ..moveTo(0, h * 0.46)
          ..quadraticBezierTo(w * 0.22, h * 0.30, w * 0.48, h * 0.44)
          ..quadraticBezierTo(w * 0.72, h * 0.58, w, h * 0.38);
        canvas.drawPath(crest, Paint()
          ..color = _cream.withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round);
        canvas.drawCircle(Offset(w * 0.18, h * 0.24), h * 0.045, Paint()..color = _cream.withValues(alpha: 0.72));

      case LanguageMotif.circles:
        // Modern editorial concentric discs & bold quarter-arcs.
        canvas.drawCircle(Offset(w * 0.88, h * 0.14), w * 0.42, shadePaint);
        canvas.drawCircle(Offset(w * 0.88, h * 0.14), w * 0.28, Paint()..color = _gold);
        canvas.drawCircle(Offset(w * 0.16, h * 0.82), w * 0.34, Paint()..color = _cream.withValues(alpha: 0.75));
        canvas.drawCircle(Offset(w * 0.16, h * 0.82), w * 0.19, Paint()..color = _espresso);
        canvas.drawCircle(Offset(w * 0.52, h * 0.42), w * 0.16, inkSoft);
        canvas.drawCircle(Offset(w * 0.52, h * 0.42), w * 0.21, inkLine);
        canvas.drawCircle(Offset(w * 0.24, h * 0.26), w * 0.055, Paint()..color = _espresso);

      case LanguageMotif.triangles:
        // Layered geometric mountain peaks + sun disc.
        canvas.drawCircle(Offset(w * 0.22, h * 0.28), h * 0.16, Paint()..color = _gold);
        final far = Path()
          ..moveTo(-w * 0.05, h)
          ..lineTo(w * 0.30, h * 0.30)
          ..lineTo(w * 0.66, h)
          ..close();
        canvas.drawPath(far, shadePaint);
        final rightPeak = Path()
          ..moveTo(w * 0.42, h)
          ..lineTo(w * 0.78, h * 0.18)
          ..lineTo(w * 1.08, h)
          ..close();
        canvas.drawPath(rightPeak, Paint()..color = _orange);
        final cap = Path()
          ..moveTo(w * 0.70, h * 0.36)
          ..lineTo(w * 0.78, h * 0.18)
          ..lineTo(w * 0.86, h * 0.36)
          ..close();
        canvas.drawPath(cap, Paint()..color = _cream);
        final mid = Path()
          ..moveTo(w * 0.14, h)
          ..lineTo(w * 0.50, h * 0.46)
          ..lineTo(w * 0.88, h)
          ..close();
        canvas.drawPath(mid, Paint()..color = _espresso.withValues(alpha: 0.42));
        final stripe = Path()
          ..moveTo(w * 0.12, h * 0.88)
          ..lineTo(w * 0.90, h * 0.88);
        canvas.drawPath(stripe, inkLine);

      case LanguageMotif.lozenges:
        // Bold nested editorial diamond tiles.
        final cx = w * 0.54;
        final cy = h * 0.44;
        Path diamond(double x, double y, double rx, double ry) => Path()
          ..moveTo(x, y - ry)
          ..lineTo(x + rx, y)
          ..lineTo(x, y + ry)
          ..lineTo(x - rx, y)
          ..close();
        canvas.drawPath(diamond(w * 0.16, h * 0.24, w * 0.22, h * 0.30), shadePaint);
        canvas.drawPath(diamond(w * 0.88, h * 0.62, w * 0.22, h * 0.32), shadePaint);
        canvas.drawPath(diamond(cx, cy, w * 0.28, h * 0.38), Paint()..color = _orange);
        canvas.drawPath(diamond(cx, cy, w * 0.17, h * 0.24), Paint()..color = _cream);
        canvas.drawPath(diamond(cx, cy, w * 0.08, h * 0.11), Paint()..color = _espresso);
        canvas.drawCircle(Offset(w * 0.82, h * 0.20), h * 0.06, Paint()..color = _espresso);

      case LanguageMotif.chevrons:
        // Rising angled editorial chevron bands.
        for (var i = 0; i < 4; i++) {
          final dy = h * (0.16 + i * 0.22);
          final path = Path()
            ..moveTo(-w * 0.05, dy + h * 0.16)
            ..lineTo(w * 0.36, dy - h * 0.06)
            ..lineTo(w * 0.72, dy + h * 0.14)
            ..lineTo(w * 1.05, dy - h * 0.08);
          canvas.drawPath(
            path,
            Paint()
              ..color = i.isEven ? shade : (i == 1 ? _gold : _cream.withValues(alpha: 0.75))
              ..style = PaintingStyle.stroke
              ..strokeWidth = h * 0.11
              ..strokeJoin = StrokeJoin.miter,
          );
        }

      case LanguageMotif.stripes:
        // Diagonal modern poster ribbons + offset disc.
        canvas.save();
        canvas.translate(w * 0.10, 0);
        for (var i = -1; i < 5; i++) {
          final x = w * i * 0.24;
          final ribbon = Path()
            ..moveTo(x, h)
            ..lineTo(x + w * 0.12, h)
            ..lineTo(x + w * 0.42, 0)
            ..lineTo(x + w * 0.30, 0)
            ..close();
          canvas.drawPath(ribbon, i.isEven ? shadePaint : inkSoft);
        }
        canvas.restore();
        canvas.drawCircle(Offset(w * 0.76, h * 0.36), h * 0.22, Paint()..color = _cream);
        canvas.drawCircle(Offset(w * 0.76, h * 0.36), h * 0.12, Paint()..color = _gold);

      case LanguageMotif.dots:
        // Asymmetric curated dot & ring constellation.
        final pts = [
          (0.18, 0.24, 0.11, _gold),
          (0.42, 0.38, 0.16, _cream),
          (0.68, 0.22, 0.08, _espresso),
          (0.84, 0.42, 0.14, shade),
          (0.28, 0.62, 0.09, shade),
          (0.60, 0.68, 0.12, _orange),
          (0.76, 0.80, 0.06, _cream),
        ];
        for (final (px, py, r, c) in pts) {
          canvas.drawCircle(Offset(w * px, h * py), h * r, Paint()..color = c);
        }
        canvas.drawCircle(Offset(w * 0.42, h * 0.38), h * 0.22, inkLine);

      case LanguageMotif.steps:
        // Architectural stepped terraces in flat layers.
        canvas.drawCircle(Offset(w * 0.24, h * 0.24), h * 0.13, Paint()..color = _gold);
        canvas.drawRect(Rect.fromLTWH(w * 0.48, h * 0.16, w * 0.52, h * 0.84), shadePaint);
        canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.38, w * 0.50, h * 0.62), inkMid);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.60, w * 0.48, h * 0.40), Paint()..color = _cream.withValues(alpha: 0.70));
        canvas.drawRect(Rect.fromLTWH(w * 0.60, h * 0.28, w * 0.12, h * 0.18), Paint()..color = _cream);
        canvas.drawRect(Rect.fromLTWH(w * 0.78, h * 0.28, w * 0.12, h * 0.18), Paint()..color = _cream);
    }
  }

  @override
  bool shouldRepaint(_FlatPosterMotifPainter old) =>
      old.motif != motif ||
      old.base != base ||
      old.shade != shade ||
      old.ink != ink;
}

/// One designed panel for Home's empty / offline / error states: a calm flat
/// tinted card with Tope's borderless mascot (or medallion icon fallback),
/// a clear title, one sentence, and one high-contrast action button.
class HomeStatePanel extends StatelessWidget {
  const HomeStatePanel({
    super.key,
    required this.icon,
    required this.tint,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon,
    this.mascotPose,
    this.surfaceColor,
    this.buttonColor,
    this.buttonForegroundColor,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String body;
  final String actionLabel;
  final IconData? actionIcon;
  final VoidCallback onAction;
  final LingAiMascotPose? mascotPose;
  final Color? surfaceColor;
  final Color? buttonColor;
  final Color? buttonForegroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = surfaceColor ??
        (isDark
            ? Theme.of(context).colorScheme.surfaceContainerLow
            : tint.withValues(alpha: 0.08));
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF2B2320);
    final muted = isDark
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : const Color(0xFF6B5C54);
    final btnBg = buttonColor ?? const Color(0xFFC7463A);
    final btnFg = buttonForegroundColor ?? Colors.white;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        PanAfricanSpacing.md,
        PanAfricanSpacing.lg,
        PanAfricanSpacing.md,
        PanAfricanSpacing.lg,
      ),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: PanAfricanSpacing.lg,
            vertical: PanAfricanSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              if (mascotPose != null)
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 10, bottom: 4),
                      child: LingAiMascot(
                        pose: mascotPose!,
                        size: 96,
                        decorative: true,
                      ),
                    ),
                    ExcludeSemantics(
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2B2320) : Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 18, color: tint),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: 96.w,
                  height: 96.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tint.withValues(alpha: 0.14),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Icon(icon, size: 40.w, color: tint),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: PanAfricanSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: PanAfricanTypography.titleLarge(context).copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.xs),
              Text(
                body,
                textAlign: TextAlign.center,
                style: PanAfricanTypography.bodyMedium(context).copyWith(
                  color: muted,
                  height: 1.4,
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 180),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: btnBg,
                    foregroundColor: btnFg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onAction,
                  icon: Icon(actionIcon ?? Icons.refresh_rounded, size: 20),
                  label: Text(
                    actionLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton shaped like the redesigned Home: quick-actions row, unit header
/// band, dominant Continue card, phrase card, and 2-column Featured Languages
/// art cards. Soft flat pulse (static under reduced motion).
class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key, required this.caption});
  final String caption;

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 0.5;
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHigh
        : const Color(0xFFEDE5DC);
    final hi = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : const Color(0xFFF6F1EB);
    Widget block(double h, {double? w, double r = 14}) => AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        height: h,
        width: w,
        decoration: BoxDecoration(
          color: Color.lerp(base, hi, _c.value),
          borderRadius: BorderRadius.circular(r),
        ),
      ),
    );
    final side = PanAfricanSpacing.md;
    return Semantics(
      key: const Key('home-skeleton'),
      liveRegion: true,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(side, side, side, side),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Expanded(
                      child: Column(
                        children: [
                          block(52, r: 16),
                          const SizedBox(height: 6),
                          block(10, w: 42, r: 5),
                        ],
                      ),
                    ),
                    if (i < 3) const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            ExcludeSemantics(child: block(46, r: 14)),
            const SizedBox(height: 10),
            ExcludeSemantics(child: block(158, r: 22)),
            SizedBox(height: PanAfricanSpacing.md),
            ExcludeSemantics(child: block(86, r: 20)),
            SizedBox(height: PanAfricanSpacing.lg),
            ExcludeSemantics(child: block(22, w: 180, r: 8)),
            SizedBox(height: PanAfricanSpacing.sm),
            ExcludeSemantics(
              child: Row(
                children: [
                  Expanded(child: block(168, r: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: block(168, r: 20)),
                ],
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            Center(
              child: Text(
                widget.caption,
                textAlign: TextAlign.center,
                style: PanAfricanTypography.bodySmall(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
