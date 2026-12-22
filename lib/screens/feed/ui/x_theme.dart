import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';

class XUi {
  static Color scaffoldBg(bool isDark) => isDark ? LingAfriqTokens.hexFF000000 : Colors.white;
  static Color cardBg(bool isDark) => isDark ? LingAfriqTokens.hexFF16181C : Colors.white;
  static Color divider(bool isDark) =>
      isDark ? LingAfriqTokens.hexFF2F3336 : LingAfriqTokens.hexFFEFF3F4;
  static Color accent() => LingAfriqTokens.hexFFE05C2A;
  static Color secondaryText(bool isDark) =>
      isDark ? LingAfriqTokens.hexFF71767B : LingAfriqTokens.hexFF536471;
}
