import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

class WaUi {
  static Color scaffoldBg(bool isDark) =>
      isDark ? ModernGriotColorScheme.dark.surface : ModernGriotColorScheme.light.surface;
  static Color cardBg(bool isDark) => isDark
      ? ModernGriotColorScheme.dark.surfaceContainerLowest
      : ModernGriotColorScheme.light.surfaceContainerLowest;
  static Color ringSeen(bool isDark) =>
      isDark ? PanAfricanColors.neutralDark : PanAfricanColors.neutralMedium;
  static Color ringUnseenA() => LingAfriqTokens.navy;
  static Color ringUnseenB() => LingAfriqTokens.hexFFB9C1F2;
  static Color primary() => LingAfriqTokens.navy;
}
