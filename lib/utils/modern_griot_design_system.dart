import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/design/tokens.g.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// THE MODERN GRIOT — LingAfriq Canonical Design System
// ═══════════════════════════════════════════════════════════════════════════════
//
// Design Philosophy:
//   The Modern Griot draws from West-African oral tradition — warm, earthy,
//   inviting — translated into Material 3 surface-based visual language.
//
// Design Rules (enforced by this system):
//   1. NO-LINE RULE        — 1px borders are prohibited for sectioning.
//   2. TONAL LAYERING      — Depth via surface levels, not elevation shadows.
//   3. GHOST BORDER        — outline_variant at 15% opacity, inputs ONLY.
//   4. NO PURE BLACK       — Always use on_surface (#322e25).
//   5. CARD RADIUS         — xl (24) minimum for all cards.
//   6. AMBIENT SHADOWS     — Warm-tinted, 30-40px blur, 8% opacity. No grey.
//   7. TYPOGRAPHY           — Plus Jakarta Sans everywhere, with diacritics
//                             fallback chain for African-language support.
// ═══════════════════════════════════════════════════════════════════════════════

// ─────────────────────────────────────────────────────────────────────────────
// LIGHT-MODE COLOR TOKENS
// ─────────────────────────────────────────────────────────────────────────────

/// Canonical light-mode color tokens for The Modern Griot theme.
///
/// Palette inspired by Sahel sunsets, laterite earth, and savanna canopy.
/// Every value is hand-picked to maintain WCAG AA contrast on its paired
/// surface while preserving warmth — no cool greys, no pure black.
@Deprecated('Use LingAfriqTokens. This file is a retired design system.')
class ModernGriotColors {
  ModernGriotColors._();

  // ── Primary ──────────────────────────────────────────────────────────────
  /// Original LingAfriq red-terracotta (#C7463A) — matches mascot body, WCAG AA 4.81:1 with white.
  static const Color primary = LingAfriqTokens.hexFFC7463A;

  /// Soft terracotta tint for selected chips, active pills, and gentle containers.
  static const Color primaryContainer = LingAfriqTokens.hexFFFDECEA;

  /// Text/icons on primary surfaces.
  static const Color onPrimary = LingAfriqTokens.hexFFFFFFFF;

  /// Text/icons on primaryContainer (WCAG AA 8.18:1).
  static const Color onPrimaryContainer = LingAfriqTokens.hexFF7B2D26;

  /// M3-style aliases for surfaces that pair with [primary] / [onPrimary].
  static const Color primaryFixed = primaryContainer;
  static const Color onPrimaryFixed = onPrimaryContainer;

  // ── Secondary ────────────────────────────────────────────────────────────
  /// Deep forest green — knowledge, growth.
  static const Color secondary = LingAfriqTokens.hexFF5C5C5C;

  /// Text/icons on secondary surfaces.
  static const Color onSecondary = LingAfriqTokens.hexFFFFFFFF;

  /// Lighter neutral fill for secondary containers.
  static const Color secondaryContainer = LingAfriqTokens.hexFFE7E7E7;

  /// Text/icons on secondaryContainer.
  static const Color onSecondaryContainer = LingAfriqTokens.hexFF1A1C24;

  // ── Tertiary (accent) ────────────────────────────────────────────────────
  /// Original LingAfriq red (#C4413A, 5.04:1 on white) with warm orange container (#FFE8D9).
  static const Color tertiary = LingAfriqTokens.hexFFC4413A;
  static const Color onTertiary = LingAfriqTokens.hexFFFFFFFF;
  static const Color tertiaryContainer = LingAfriqTokens.hexFFFFE8D9;
  static const Color onTertiaryContainer = LingAfriqTokens.hexFF532200;

  // ── Surface system (tonal layering, lightest → darkest) ──────────────────
  /// Clean neutral canvas (4.61:1 contrast with #C7463A primary).
  static const Color surface = LingAfriqTokens.hexFFFAFAFA;

  /// Default container tint.
  static const Color surfaceContainer = LingAfriqTokens.hexFFF5F7F5;

  /// Cards sitting low (slightly lighter than container).
  static const Color surfaceContainerLow = LingAfriqTokens.hexFFFAFAFA;

  /// Elevated cards, modals.
  static const Color surfaceContainerLowest = LingAfriqTokens.hexFFFFFFFF;

  /// Between container and highest — subtle layering.
  static const Color surfaceContainerHigh = LingAfriqTokens.hexFFF0F2F0;

  /// Input backgrounds, recessed areas.
  static const Color surfaceContainerHighest = LingAfriqTokens.hexFFE7E7E7;

  /// Dimmed surface for overlays / scrims.
  static const Color surfaceDim = LingAfriqTokens.hexFFE5E5E5;

  /// Variant surface — same role as highest, semantic alias.
  static const Color surfaceVariant = LingAfriqTokens.hexFFE7E7E7;

  // ── On-surface ───────────────────────────────────────────────────────────
  /// Warm dark — headings, primary text. NEVER pure black.
  static const Color onSurface = LingAfriqTokens.hexFF1A1C24;

  /// Body text, secondary labels.
  static const Color onSurfaceVariant = LingAfriqTokens.hexFF5C5C5C;

  // ── Outline ──────────────────────────────────────────────────────────────
  /// Standard outline.
  static const Color outline = LingAfriqTokens.hexFF71767B;

  /// Neutral border / divider tone.
  static const Color outlineVariant = LingAfriqTokens.hexFFE5E5E5;

  // ── Error ────────────────────────────────────────────────────────────────
  static const Color error = LingAfriqTokens.hexFFB3261E;
  static const Color onError = LingAfriqTokens.hexFFFFFFFF;
  static const Color errorContainer = LingAfriqTokens.hexFFFFDAD6;
  static const Color onErrorContainer = LingAfriqTokens.hexFF410002;

  // ── Inverse ──────────────────────────────────────────────────────────────
  static const Color inverseSurface = LingAfriqTokens.hexFF1A1C24;
  static const Color onInverseSurface = LingAfriqTokens.hexFFFAFAFA;
  static const Color inversePrimary = LingAfriqTokens.hexFFF0A08A;

  // ── Misc ─────────────────────────────────────────────────────────────────
  static const Color shadow = LingAfriqTokens.hexFF1A1C24;
  static const Color scrim = LingAfriqTokens.hexFF1A1C24;
  static const Color surfaceTint = primary;

  // ── Brand kit accents (LingAfriq Gold / Coral) ────────────────────────────
  /// Original LingAfriq warm orange (#EB8937). White text fails (2.57:1); always pair with [onBrandOrange].
  static const Color brandOrange = LingAfriqTokens.hexFFEB8937;

  /// Dark ink for text/icons on [brandOrange] (6.61:1).
  static const Color onBrandOrange = LingAfriqTokens.hexFF1A1C24;

  /// Original LingAfriq gold (#F7CB46). Pair only with [onBrandGold] (AA ≥ 11:1).
  static const Color brandGold = LingAfriqTokens.hexFFF7CB46;

  /// Text/icons on [brandGold].
  static const Color onBrandGold = LingAfriqTokens.hexFF1A1C24;

  /// Selection and text accent. Darkened from #E5603B so body text clears 4.5:1
  /// on parchment and on white.
  static const Color brandCoral = LingAfriqTokens.hexFFC4413A;
}

// ─────────────────────────────────────────────────────────────────────────────
// DARK-MODE COLOR TOKENS
// ─────────────────────────────────────────────────────────────────────────────

/// Dark-mode palette — properly inverted while retaining warmth.
///
/// Surfaces use dark warm browns (never pure black / cool grey).
/// Primary shifts to lighter peach-orange for contrast.
@Deprecated('Use LingAfriqTokens. This file is a retired design system.')
class ModernGriotColorsDark {
  ModernGriotColorsDark._();

  // ── Primary ──────────────────────────────────────────────────────────────
  static const Color primary = LingAfriqTokens.hexFFF0A08A;
  static const Color primaryContainer = LingAfriqTokens.hexFF7B2D26;
  static const Color onPrimary = LingAfriqTokens.hexFF410002;
  static const Color onPrimaryContainer = LingAfriqTokens.hexFFFDECEA;

  // ── Secondary ────────────────────────────────────────────────────────────
  static const Color secondary = LingAfriqTokens.hexFFB9C0D1;
  static const Color onSecondary = LingAfriqTokens.hexFF121318;
  static const Color secondaryContainer = LingAfriqTokens.hexFF2F3336;
  static const Color onSecondaryContainer = LingAfriqTokens.hexFFE7E7E7;

  // ── Tertiary ─────────────────────────────────────────────────────────────
  static const Color tertiary = LingAfriqTokens.hexFFEB8937;
  static const Color onTertiary = LingAfriqTokens.hexFF1A1C24;
  static const Color tertiaryContainer = LingAfriqTokens.hexFF5C2100;
  static const Color onTertiaryContainer = LingAfriqTokens.hexFFFFE4D9;

  // ── Surface system (darkest → lightest) ──────────────────────────────────
  static const Color surface = LingAfriqTokens.hexFF121318;
  static const Color surfaceContainer = LingAfriqTokens.hexFF1A1C24;
  static const Color surfaceContainerLow = LingAfriqTokens.hexFF16181C;
  static const Color surfaceContainerLowest = LingAfriqTokens.hexFF0A0A0A;
  static const Color surfaceContainerHigh = LingAfriqTokens.hexFF2F3336;
  static const Color surfaceContainerHighest = LingAfriqTokens.hexFF2F3336;
  static const Color surfaceDim = LingAfriqTokens.hexFF121318;
  static const Color surfaceVariant = LingAfriqTokens.hexFF2F3336;

  // ── On-surface ───────────────────────────────────────────────────────────
  static const Color onSurface = LingAfriqTokens.hexFFE7E7E7;
  static const Color onSurfaceVariant = LingAfriqTokens.hexFFB9C0D1;

  // ── Outline ──────────────────────────────────────────────────────────────
  static const Color outline = LingAfriqTokens.hexFF71767B;
  static const Color outlineVariant = LingAfriqTokens.hexFF2F3336;

  // ── Error ────────────────────────────────────────────────────────────────
  static const Color error = LingAfriqTokens.hexFFFFB4AB;
  static const Color onError = LingAfriqTokens.hexFF690005;
  static const Color errorContainer = LingAfriqTokens.hexFF93000A;
  static const Color onErrorContainer = LingAfriqTokens.hexFFFFDAD6;

  // ── Inverse ──────────────────────────────────────────────────────────────
  static const Color inverseSurface = LingAfriqTokens.hexFFE7E7E7;
  static const Color onInverseSurface = LingAfriqTokens.hexFF1A1C24;
  static const Color inversePrimary = LingAfriqTokens.hexFFC7463A;

  // ── Misc ─────────────────────────────────────────────────────────────────
  static const Color shadow = LingAfriqTokens.hexFF000000;
  static const Color scrim = LingAfriqTokens.hexFF000000;
  static const Color surfaceTint = primary;
}

// ─────────────────────────────────────────────────────────────────────────────
// MATERIAL 3 COLOR-SCHEME BUILDERS
// ─────────────────────────────────────────────────────────────────────────────

/// Builds Material 3 [ColorScheme] instances from Modern Griot tokens.
class ModernGriotColorScheme {
  ModernGriotColorScheme._();

  static ColorScheme get light => const ColorScheme(
    brightness: Brightness.light,
    primary: ModernGriotColors.primary,
    onPrimary: ModernGriotColors.onPrimary,
    primaryContainer: ModernGriotColors.primaryContainer,
    onPrimaryContainer: ModernGriotColors.onPrimaryContainer,
    secondary: ModernGriotColors.secondary,
    onSecondary: ModernGriotColors.onSecondary,
    secondaryContainer: ModernGriotColors.secondaryContainer,
    onSecondaryContainer: ModernGriotColors.onSecondaryContainer,
    tertiary: ModernGriotColors.tertiary,
    onTertiary: ModernGriotColors.onTertiary,
    tertiaryContainer: ModernGriotColors.tertiaryContainer,
    onTertiaryContainer: ModernGriotColors.onTertiaryContainer,
    error: ModernGriotColors.error,
    onError: ModernGriotColors.onError,
    errorContainer: ModernGriotColors.errorContainer,
    onErrorContainer: ModernGriotColors.onErrorContainer,
    surface: ModernGriotColors.surface,
    onSurface: ModernGriotColors.onSurface,
    surfaceContainerHighest: ModernGriotColors.surfaceContainerHighest,
    surfaceContainerHigh: ModernGriotColors.surfaceContainerHigh,
    surfaceContainer: ModernGriotColors.surfaceContainer,
    surfaceContainerLow: ModernGriotColors.surfaceContainerLow,
    surfaceContainerLowest: ModernGriotColors.surfaceContainerLowest,
    onSurfaceVariant: ModernGriotColors.onSurfaceVariant,
    outline: ModernGriotColors.outline,
    outlineVariant: ModernGriotColors.outlineVariant,
    shadow: ModernGriotColors.shadow,
    scrim: ModernGriotColors.scrim,
    inverseSurface: ModernGriotColors.inverseSurface,
    onInverseSurface: ModernGriotColors.onInverseSurface,
    inversePrimary: ModernGriotColors.inversePrimary,
    surfaceTint: ModernGriotColors.surfaceTint,
  );

  static ColorScheme get dark => const ColorScheme(
    brightness: Brightness.dark,
    primary: ModernGriotColorsDark.primary,
    onPrimary: ModernGriotColorsDark.onPrimary,
    primaryContainer: ModernGriotColorsDark.primaryContainer,
    onPrimaryContainer: ModernGriotColorsDark.onPrimaryContainer,
    secondary: ModernGriotColorsDark.secondary,
    onSecondary: ModernGriotColorsDark.onSecondary,
    secondaryContainer: ModernGriotColorsDark.secondaryContainer,
    onSecondaryContainer: ModernGriotColorsDark.onSecondaryContainer,
    tertiary: ModernGriotColorsDark.tertiary,
    onTertiary: ModernGriotColorsDark.onTertiary,
    tertiaryContainer: ModernGriotColorsDark.tertiaryContainer,
    onTertiaryContainer: ModernGriotColorsDark.onTertiaryContainer,
    error: ModernGriotColorsDark.error,
    onError: ModernGriotColorsDark.onError,
    errorContainer: ModernGriotColorsDark.errorContainer,
    onErrorContainer: ModernGriotColorsDark.onErrorContainer,
    surface: ModernGriotColorsDark.surface,
    onSurface: ModernGriotColorsDark.onSurface,
    surfaceContainerHighest: ModernGriotColorsDark.surfaceContainerHighest,
    surfaceContainerHigh: ModernGriotColorsDark.surfaceContainerHigh,
    surfaceContainer: ModernGriotColorsDark.surfaceContainer,
    surfaceContainerLow: ModernGriotColorsDark.surfaceContainerLow,
    surfaceContainerLowest: ModernGriotColorsDark.surfaceContainerLowest,
    onSurfaceVariant: ModernGriotColorsDark.onSurfaceVariant,
    outline: ModernGriotColorsDark.outline,
    outlineVariant: ModernGriotColorsDark.outlineVariant,
    shadow: ModernGriotColorsDark.shadow,
    scrim: ModernGriotColorsDark.scrim,
    inverseSurface: ModernGriotColorsDark.inverseSurface,
    onInverseSurface: ModernGriotColorsDark.onInverseSurface,
    inversePrimary: ModernGriotColorsDark.inversePrimary,
    surfaceTint: ModernGriotColorsDark.surfaceTint,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// TYPOGRAPHY
// ─────────────────────────────────────────────────────────────────────────────

/// Plus Jakarta Sans type scale with diacritics/emoji fallback chain.
///
/// Body text defaults to [ModernGriotColors.onSurfaceVariant] for comfortable
/// reading; headings default to [ModernGriotColors.onSurface] for emphasis.
/// Labels use wider letter-spacing to support uppercase chip styling.
class ModernGriotTypography {
  ModernGriotTypography._();

  static const List<String> _fontFallback = LingAfriqFonts.fallback;

  static TextStyle _base(TextStyle style, {Color? color}) =>
      style.copyWith(fontFamilyFallback: _fontFallback, color: color);

  // ── Display ────────────────────────────────────────────────────────────

  static TextStyle displayLarge({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 57.sp,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
      height: 1.12,
    ),
    color: color ?? _headingColor(context),
  );

  static TextStyle displayMedium({BuildContext? context, Color? color}) =>
      _base(
        LingAfriqFonts.displayStyle(
          fontSize: 45.sp,
          fontWeight: FontWeight.w700,
          height: 1.16,
        ),
        color: color ?? _headingColor(context),
      );

  static TextStyle displaySmall({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 36.sp,
      fontWeight: FontWeight.w600,
      height: 1.22,
    ),
    color: color ?? _headingColor(context),
  );

  // ── Headline ───────────────────────────────────────────────────────────

  static TextStyle headlineLarge({BuildContext? context, Color? color}) =>
      _base(
        LingAfriqFonts.displayStyle(
          fontSize: 32.sp,
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
        color: color ?? _headingColor(context),
      );

  static TextStyle headlineMedium({BuildContext? context, Color? color}) =>
      _base(
        LingAfriqFonts.displayStyle(
          fontSize: 28.sp,
          fontWeight: FontWeight.w500,
          height: 1.29,
        ),
        color: color ?? _headingColor(context),
      );

  static TextStyle headlineSmall({BuildContext? context, Color? color}) =>
      _base(
        LingAfriqFonts.displayStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.w500,
          height: 1.33,
        ),
        color: color ?? _headingColor(context),
      );

  // ── Title ──────────────────────────────────────────────────────────────

  static TextStyle titleLarge({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      height: 1.27,
    ),
    color: color ?? _headingColor(context),
  );

  static TextStyle titleMedium({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.5,
    ),
    color: color ?? _headingColor(context),
  );

  static TextStyle titleSmall({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    color: color ?? _headingColor(context),
  );

  // ── Body ───────────────────────────────────────────────────────────────

  static TextStyle bodyLarge({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.textStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    color: color ?? _bodyColor(context),
  );

  static TextStyle bodyMedium({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.textStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.45,
    ),
    color: color ?? _bodyColor(context),
  );

  static TextStyle bodySmall({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.textStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.45,
    ),
    color: color ?? _bodyColor(context),
  );

  // ── Label (wider spacing for uppercase chip / badge styling) ───────────

  static TextStyle labelLarge({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.displayStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    color: color ?? _headingColor(context),
  );

  static TextStyle labelMedium({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.textStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.33,
    ),
    color: color ?? _headingColor(context),
  );

  static TextStyle labelSmall({BuildContext? context, Color? color}) => _base(
    LingAfriqFonts.textStyle(
      fontSize: 11.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
    ),
    color: color ?? _bodyColor(context),
  );

  // ── Internal helpers ──────────────────────────────────────────────────

  static Color _headingColor(BuildContext? context) {
    if (context == null) return ModernGriotColors.onSurface;
    return Theme.of(context).brightness == Brightness.dark
        ? ModernGriotColorsDark.onSurface
        : ModernGriotColors.onSurface;
  }

  static Color _bodyColor(BuildContext? context) {
    if (context == null) return ModernGriotColors.onSurfaceVariant;
    return Theme.of(context).brightness == Brightness.dark
        ? ModernGriotColorsDark.onSurfaceVariant
        : ModernGriotColors.onSurfaceVariant;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GRADIENTS
// ─────────────────────────────────────────────────────────────────────────────

/// Pre-built gradients rooted in the Modern Griot palette.
class ModernGriotGradients {
  ModernGriotGradients._();

  /// Flat brand accent (gradients retired per app-wide design rule).
  static const LinearGradient signatureGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ModernGriotColors.primary, ModernGriotColors.primary],
  );

  /// Secondary range — success states, progress indicators.
  static const LinearGradient forestGrowth = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ModernGriotColors.secondary, LingAfriqTokens.hexFF7A8C3A],
  );

  /// Dark surface gradient — dark-mode hero / app-bar backgrounds.
  static const LinearGradient darkSurface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      ModernGriotColorsDark.surfaceContainerHigh,
      ModernGriotColorsDark.surface,
    ],
  );

  /// Warm sunset — light-mode hero sections and onboarding.
  static const LinearGradient sunsetWarm = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ModernGriotColors.surface, LingAfriqTokens.hexFFFDE8D0],
  );

  /// Surface at 80% opacity — glassmorphism panels.
  static LinearGradient glassSurface({bool isDark = false}) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDark
        ? [
            ModernGriotColorsDark.surfaceContainer.withAlpha(204),
            ModernGriotColorsDark.surfaceContainerHigh.withAlpha(204),
          ]
        : [
            ModernGriotColors.surfaceContainerLowest.withAlpha(204),
            ModernGriotColors.surfaceContainerLow.withAlpha(204),
          ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// SHADOWS
// ─────────────────────────────────────────────────────────────────────────────

/// Warm ambient shadows — tinted with [ModernGriotColors.onSurface] at 8%
/// opacity, 30-40 px blur. No traditional grey drop-shadows.
class ModernGriotShadows {
  ModernGriotShadows._();

  static final Color _ambient = ModernGriotColors.onSurface.withAlpha(20);

  /// Subtle elevation — lighter than [sm].
  static List<BoxShadow> get xs => [
    BoxShadow(color: _ambient, blurRadius: 4, offset: const Offset(0, 1)),
  ];

  static List<BoxShadow> get sm => [
    BoxShadow(color: _ambient, blurRadius: 8, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get md => [
    BoxShadow(color: _ambient, blurRadius: 20, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> get lg => [
    BoxShadow(color: _ambient, blurRadius: 30, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> get xl => [
    BoxShadow(color: _ambient, blurRadius: 40, offset: const Offset(0, 12)),
  ];

  /// FAB shadow — tinted with primary at 15% opacity for brand warmth.
  static List<BoxShadow> get fab => [
    BoxShadow(
      color: ModernGriotColors.primary.withAlpha(38),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  /// Colored glow (e.g. success badge, warning).
  static List<BoxShadow> glow(Color color) => [
    BoxShadow(color: color.withAlpha(38), blurRadius: 24, spreadRadius: 2),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// SPACING — 4/8 grid (canonical; prefer over ad-hoc .h/.w literals)
// ─────────────────────────────────────────────────────────────────────────────

/// Spacing tokens on a strict 4/8 grid.
///
/// Apply with ScreenUtil at the call site: `ModernGriotSpacing.md.h` (vertical)
/// or `ModernGriotSpacing.md.w` (horizontal). Do not invent off-grid values
/// (6, 10, 14, 20, 28) in feature UI.
class ModernGriotSpacing {
  ModernGriotSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Layout constants that pair with [ModernGriotSpacing] / [ModernGriotRadius].
class ModernGriotLayout {
  ModernGriotLayout._();

  /// Minimum tappable target (WCAG 2.5.5 / Material).
  static const double minTouchTarget = 48;

  /// Language / goal selection row height range (reference pack: 56–64).
  static const double selectRowMin = 56;
  static const double selectRowComfortable = 64;
}

// ─────────────────────────────────────────────────────────────────────────────
// RADIUS
// ─────────────────────────────────────────────────────────────────────────────

/// Border-radius tokens. Cards use [xl] (24) minimum per design rules.
class ModernGriotRadius {
  ModernGriotRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  /// The signature "organic" radius — 24dp / 1.5rem.
  static const double xl = 24;
  static const double xxl = 32;

  /// Full pill / stadium shape.
  static const double full = 999;
  static const double pill = 999;

  // ── BorderRadius getters ─────────────────────────────────────────────

  static BorderRadius get borderXs => BorderRadius.circular(xs);
  static BorderRadius get borderSm => BorderRadius.circular(sm);
  static BorderRadius get borderMd => BorderRadius.circular(md);
  static BorderRadius get borderLg => BorderRadius.circular(lg);
  static BorderRadius get borderXl => BorderRadius.circular(xl);
  static BorderRadius get borderXxl => BorderRadius.circular(xxl);
  static BorderRadius get borderFull => BorderRadius.circular(full);
  static BorderRadius get borderPill => BorderRadius.circular(pill);
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME EXTENSION
// ─────────────────────────────────────────────────────────────────────────────

/// Custom theme extension carrying Modern Griot design tokens that don't map
/// cleanly into the standard [ColorScheme] / [TextTheme].
///
/// Access via `Theme.of(context).extension<ModernGriotThemeExtension>()`.
class ModernGriotThemeExtension
    extends ThemeExtension<ModernGriotThemeExtension> {
  const ModernGriotThemeExtension({
    required this.signatureGradient,
    required this.glassColor,
    required this.glassBlur,
    required this.ambientShadowColor,
    required this.patternOpacity,
  });

  /// CTAs and hero gradient.
  final LinearGradient signatureGradient;

  /// Glassmorphism surface tint.
  final Color glassColor;

  /// Blur sigma for glassmorphism.
  final double glassBlur;

  /// Base color for ambient box-shadows (apply at 8% alpha).
  final Color ambientShadowColor;

  /// Opacity for decorative SVG patterns (background textures).
  final double patternOpacity;

  // ── Presets ────────────────────────────────────────────────────────────

  static const ModernGriotThemeExtension light = ModernGriotThemeExtension(
    signatureGradient: ModernGriotGradients.signatureGradient,
    glassColor: LingAfriqTokens.hexCCFFFFFF,
    glassBlur: 24.0,
    ambientShadowColor: ModernGriotColors.onSurface,
    patternOpacity: 0.03,
  );

  static const ModernGriotThemeExtension dark = ModernGriotThemeExtension(
    signatureGradient: ModernGriotGradients.signatureGradient,
    glassColor: LingAfriqTokens.hexCC252219,
    glassBlur: 24.0,
    ambientShadowColor: LingAfriqTokens.hexFF000000,
    patternOpacity: 0.05,
  );

  // ── ThemeExtension contract ────────────────────────────────────────────

  @override
  ModernGriotThemeExtension copyWith({
    LinearGradient? signatureGradient,
    Color? glassColor,
    double? glassBlur,
    Color? ambientShadowColor,
    double? patternOpacity,
  }) => ModernGriotThemeExtension(
    signatureGradient: signatureGradient ?? this.signatureGradient,
    glassColor: glassColor ?? this.glassColor,
    glassBlur: glassBlur ?? this.glassBlur,
    ambientShadowColor: ambientShadowColor ?? this.ambientShadowColor,
    patternOpacity: patternOpacity ?? this.patternOpacity,
  );

  @override
  ModernGriotThemeExtension lerp(
    covariant ModernGriotThemeExtension? other,
    double t,
  ) {
    if (other is! ModernGriotThemeExtension) return this;
    return ModernGriotThemeExtension(
      signatureGradient: LinearGradient.lerp(
        signatureGradient,
        other.signatureGradient,
        t,
      )!,
      glassColor: Color.lerp(glassColor, other.glassColor, t)!,
      glassBlur: lerpDouble(glassBlur, other.glassBlur, t)!,
      ambientShadowColor: Color.lerp(
        ambientShadowColor,
        other.ambientShadowColor,
        t,
      )!,
      patternOpacity: lerpDouble(patternOpacity, other.patternOpacity, t)!,
    );
  }
}

/// Interpolates between two doubles (mirrors [dart:ui.lerpDouble]).
double? lerpDouble(double? a, double? b, double t) {
  if (a == null && b == null) return null;
  a ??= 0.0;
  b ??= 0.0;
  return a + (b - a) * t;
}

// ─────────────────────────────────────────────────────────────────────────────
// CONVENIENCE EXTENSION ON BuildContext
// ─────────────────────────────────────────────────────────────────────────────

/// Quick access to Modern Griot tokens from any widget tree.
extension ModernGriotContext on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;

  Color get griotPrimary =>
      _isDark ? ModernGriotColorsDark.primary : ModernGriotColors.primary;
  Color get griotOnSurface =>
      _isDark ? ModernGriotColorsDark.onSurface : ModernGriotColors.onSurface;
  Color get griotOnSurfaceVariant => _isDark
      ? ModernGriotColorsDark.onSurfaceVariant
      : ModernGriotColors.onSurfaceVariant;
  Color get griotSurface =>
      _isDark ? ModernGriotColorsDark.surface : ModernGriotColors.surface;
  Color get griotSurfaceContainer => _isDark
      ? ModernGriotColorsDark.surfaceContainer
      : ModernGriotColors.surfaceContainer;

  ModernGriotThemeExtension? get griotExt =>
      Theme.of(this).extension<ModernGriotThemeExtension>();
}
