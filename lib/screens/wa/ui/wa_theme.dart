import 'package:flutter/material.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/design/tokens.g.dart';

class WaUi {
  static Color scaffoldBg(bool isDark) =>
      isDark ? LingAfriqTokens.hexFF0F151A : LingAfriqTokens.hexFFF3FBF5;
  static Color cardBg(bool isDark) =>
      isDark ? LingAfriqTokens.hexFF1B2A33 : Colors.white;
  static Color ringSeen(bool isDark) =>
      isDark ? PanAfricanColors.neutralDark : PanAfricanColors.neutralMedium;
  static Color ringUnseenA() => LingAfriqTokens.hexFF16A34A;
  static Color ringUnseenB() => LingAfriqTokens.hexFF059669;
  static Color primary() => LingAfriqTokens.hexFF16A34A;
}
