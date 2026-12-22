import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Brand + path clay tokens (v3 DESIGN_BRIEF + LingAfriq Gold/Coral).
///
/// Colour conveys state, but every node also uses a distinct shape/icon so
/// colour is never the only cue (a11y upgrade from the reference pack).
abstract final class PathBrandColors {
  static const Color gold = LingAfriqTokens.hexFFFFC53D;
  static const Color coral = LingAfriqTokens.hexFFE5603B;
  static const Color parchment = LingAfriqTokens.hexFFF6EAD3;
  static const Color parchmentDark = LingAfriqTokens.hexFF2A241C;

  /// Recipe: done nodes are gold with a check (not Duo green).
  static const Color done = LingAfriqTokens.hexFFFFC53D;
  static const Color doneLip = LingAfriqTokens.hexFFD4A017;
  /// Offline-saved tick — distinct from done-node gold.
  static const Color savedOk = LingAfriqTokens.hexFF5BC236;
  static const Color current = LingAfriqTokens.hexFFFF9F1C;
  static const Color currentLip = LingAfriqTokens.hexFFD9770A;
  static const Color reviewDue = LingAfriqTokens.hexFF3DB2F0;
  static const Color reviewDueLip = LingAfriqTokens.hexFF1F86C4;
  static const Color locked = LingAfriqTokens.hexFFE6DAC6;
  static const Color lockedLip = LingAfriqTokens.hexFFC7B79C;
  static const Color lockedLabel = LingAfriqTokens.hexFFA08D6E;

  /// Candy Crush-style clay road fill (not a thin Duo dashed hairline).
  static const Color road = LingAfriqTokens.hexFFE2D0A8;
  static const Color roadLip = LingAfriqTokens.hexFFC4AE7E;
  static const Color roadTravelled = LingAfriqTokens.hexFFE5603B;
}

/// Place theme for Candy Crush-style scenery chapters (no sacred objects).
enum PathPlaceTheme { market, village, coast }

/// Recipe geometry for the winding journey map (Mimo units + Candy Crush road).
abstract final class PathLayout {
  /// Node diameter (logical px before ScreenUtil).
  static const double nodeSize = 72;

  /// Vertical gap between consecutive node centres (recipe: 24 px apart).
  static const double nodeGap = 24;

  /// Sticky chrome heights.
  static const double stickyHeaderHeight = 56;
  static const double stickyBannerMinHeight = 72;

  /// Minimum tap target for header chips / Guide / dialect.
  static const double minTapTarget = 44;

  /// Header background fades in after this scroll delta.
  static const double headerFadeScrollPx = 8;

  /// Initial scroll places the current node near this fraction of the viewport.
  static const double currentNodeViewportFraction = 0.40;

  /// Scenery parallax factor relative to path scroll.
  static const double sceneryParallax = 0.3;

  /// Press scale + duration (recipe).
  static const double pressScale = 0.94;
  static const Duration pressDuration = Duration(milliseconds: 80);
  static const Duration popoverDuration = Duration(milliseconds: 200);
  static const Duration bannerSwapDuration = Duration(milliseconds: 250);
  static const Duration reducedMotionCrossfade = Duration(milliseconds: 150);
  static const Duration pulseDuration = Duration(milliseconds: 1400);

  /// Wide clay road stroke (Candy Crush journey, not Duo hairline).
  static const double roadWidth = 28;

  /// Horizontal sine offsets: 0, +48, +72, +48, 0, −48, −72, −48…
  static const List<double> sineOffsets = [
    0,
    48,
    72,
    48,
    0,
    -48,
    -72,
    -48,
  ];

  static double horizontalOffsetForIndex(int index) {
    if (index < 0) return 0;
    return sineOffsets[index % sineOffsets.length];
  }

  /// Checkpoint / chest every 5th lesson (1-based: 5, 10, 15…).
  static bool isCheckpoint(int lessonIndex) =>
      lessonIndex >= 0 && (lessonIndex + 1) % 5 == 0;

  /// Scenery sits on the outer side of the sine swing (Candy Crush map props).
  static bool sceneryOnEndSide(int lessonIndex) {
    final dx = horizontalOffsetForIndex(lessonIndex);
    return dx >= 0;
  }

  /// Row height for list extent math (node + gap + BEGIN pill slack).
  static double get nodeRowExtent => nodeSize + nodeGap + 20;

  static PathPlaceTheme placeThemeForUnit(int unitOrdinal) {
    switch (unitOrdinal % 3) {
      case 0:
        return PathPlaceTheme.market;
      case 1:
        return PathPlaceTheme.village;
      default:
        return PathPlaceTheme.coast;
    }
  }
}

/// Unit ribbon colours — African place themes, not a generic green clone.
const List<Color> kPathUnitRibbonColors = [
  LingAfriqTokens.hexFFC8650C, // market clay
  LingAfriqTokens.hexFF1F7A5C, // coast / mangrove
  LingAfriqTokens.hexFF8B3A2B, // village earth
  LingAfriqTokens.hexFF5B4B8A, // dusk indigo
  LingAfriqTokens.hexFFB45309, // savannah gold-edge
  LingAfriqTokens.hexFF0E7490, // lagoon
];

Color pathUnitRibbonColor(int unitOrdinal) {
  if (unitOrdinal < 0) return kPathUnitRibbonColors.first;
  return kPathUnitRibbonColors[unitOrdinal % kPathUnitRibbonColors.length];
}

String pathPlaceThemeLabel(PathPlaceTheme theme) {
  switch (theme) {
    case PathPlaceTheme.market:
      return 'Market';
    case PathPlaceTheme.village:
      return 'Village';
    case PathPlaceTheme.coast:
      return 'Coast';
  }
}

/// Soft parchment wash tint per place theme (journey atmosphere).
Color pathPlaceWashColor(PathPlaceTheme theme, {required bool isDark}) {
  if (isDark) {
    switch (theme) {
      case PathPlaceTheme.market:
        return LingAfriqTokens.hexFF3A2A18;
      case PathPlaceTheme.village:
        return LingAfriqTokens.hexFF2C241C;
      case PathPlaceTheme.coast:
        return LingAfriqTokens.hexFF1C2A2E;
    }
  }
  switch (theme) {
    case PathPlaceTheme.market:
      return LingAfriqTokens.hexFFF3D9B0;
    case PathPlaceTheme.village:
      return LingAfriqTokens.hexFFE8DCC8;
    case PathPlaceTheme.coast:
      return LingAfriqTokens.hexFFD9E8E2;
  }
}

/// Language → flag emoji for the sticky header chip.
String pathLanguageFlagEmoji(String languageName) {
  final key = languageName.trim().toLowerCase();
  if (key.startsWith('yor') || key == 'yo') return '🇳🇬';
  if (key.startsWith('igb') || key == 'ig' || key == 'ibo') return '🇳🇬';
  if (key.startsWith('hau') || key == 'ha') return '🇳🇬';
  if (key.contains('pidgin') || key == 'pcm') return '🇳🇬';
  if (key.startsWith('zul') || key == 'zu') return '🇿🇦';
  if (key.startsWith('xho') || key == 'xh') return '🇿🇦';
  if (key.startsWith('swa') || key == 'sw') return '🇰🇪';
  if (key.startsWith('amh') || key == 'am') return '🇪🇹';
  if (key.startsWith('twi') || key == 'tw') return '🇬🇭';
  if (key.startsWith('wol')) return '🇸🇳';
  if (key.startsWith('ara') || key == 'ar') return '🇸🇦';
  return '🌍';
}
