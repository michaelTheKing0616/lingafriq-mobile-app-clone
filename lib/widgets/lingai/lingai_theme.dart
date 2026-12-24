import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

/// LingAI component themes built with FlexColorScheme's sub-themes from the
/// active colour scheme, so chips, cards and inputs share one shape, border
/// and warm flat colour language across all six modes.
ThemeData lingAiTheme(ThemeData base) {
  final cs = base.colorScheme;
  final isDark = cs.brightness == Brightness.dark;
  final border = isDark ? cs.outlineVariant : LingAiPalette.border;
  final cardBg = isDark ? cs.surfaceContainerLow : LingAiPalette.surface;
  final canvasBg = isDark ? cs.surface : LingAiPalette.canvas;

  final chip = FlexSubThemes.chipTheme(
    colorScheme: cs,
    baseSchemeColor: SchemeColor.surfaceContainerLowest,
    selectedSchemeColor: SchemeColor.primary,
    radius: 18,
    useMaterial3: true,
  );
  return base.copyWith(
    scaffoldBackgroundColor: canvasBg,
    chipTheme: chip.copyWith(
      side: BorderSide(color: border),
      labelStyle: base.chipTheme.labelStyle?.copyWith(color: cs.onSurface) ??
          TextStyle(color: cs.onSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    cardTheme: FlexSubThemes.cardTheme(
      colorScheme: cs,
      radius: 18,
      elevation: 0,
    ).copyWith(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: FlexSubThemes.inputDecorationTheme(
      colorScheme: cs,
      radius: 22,
      borderType: FlexInputBorderType.outline,
      filled: true,
    ).copyWith(
      fillColor: cardBg,
    ),
  );
}

/// Applies [lingAiTheme] to the LingAI workspace subtree only.
class LingAiTheme extends StatelessWidget {
  const LingAiTheme({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Theme(data: lingAiTheme(Theme.of(context)), child: child);
}
