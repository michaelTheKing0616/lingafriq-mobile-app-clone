import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class XUi {
  static Color scaffoldBg(bool isDark) =>
      isDark ? ModernGriotColorScheme.dark.surface : ModernGriotColorScheme.light.surface;
  static Color cardBg(bool isDark) => isDark
      ? ModernGriotColorScheme.dark.surfaceContainerLowest
      : ModernGriotColorScheme.light.surfaceContainerLowest;
  static Color divider(bool isDark) => isDark
      ? ModernGriotColorScheme.dark.outlineVariant
      : ModernGriotColorScheme.light.outlineVariant;
  static Color accent() => ModernGriotColors.primary;
  static Color secondaryText(bool isDark) => isDark
      ? ModernGriotColorScheme.dark.onSurfaceVariant
      : ModernGriotColorScheme.light.onSurfaceVariant;
}
