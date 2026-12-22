import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';

class SnapUi {
  static Color scaffoldBg(bool isDark) => isDark ? Colors.black : LingAfriqTokens.hexFFF5F7FA;
  static Color cardBg(bool isDark) => isDark ? LingAfriqTokens.hexFF14181D : Colors.white;
  static Color accent() => LingAfriqTokens.hexFFE05C2A;
  static Color storyRingA() => LingAfriqTokens.hexFFE05C2A;
  static Color storyRingB() => LingAfriqTokens.hexFFF59E0B;
  static Color storySeen() => LingAfriqTokens.hexFF6B7280;
}
