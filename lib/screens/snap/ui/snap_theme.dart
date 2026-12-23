import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class SnapUi {
  static Color scaffoldBg(bool isDark) =>
      isDark ? ModernGriotColorScheme.dark.surface : ModernGriotColorScheme.light.surface;
  static Color cardBg(bool isDark) => isDark
      ? ModernGriotColorScheme.dark.surfaceContainerLowest
      : ModernGriotColorScheme.light.surfaceContainerLowest;
  static Color accent() => ModernGriotColors.primary;
  static Color storyRingA() => ModernGriotColors.primary;
  static Color storyRingB() => ModernGriotColors.brandOrange;
  static Color storySeen() => LingAfriqTokens.hexFF6B7280;
}
