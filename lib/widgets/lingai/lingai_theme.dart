import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

/// LingAI component themes built with FlexColorScheme's sub-themes from the
/// active colour scheme, so chips, cards and inputs share one shape, border
/// and colour language across all six modes. Colours stay the app palette.
ThemeData lingAiTheme(ThemeData base) {
  final cs = base.colorScheme;
  final chip = FlexSubThemes.chipTheme(
    colorScheme: cs,
    baseSchemeColor: SchemeColor.surfaceContainerLowest,
    selectedSchemeColor: SchemeColor.primary,
    radius: 18,
    useMaterial3: true,
  );
  return base.copyWith(
    chipTheme: chip.copyWith(
      side: BorderSide(color: cs.outlineVariant),
      labelStyle: base.chipTheme.labelStyle?.copyWith(color: cs.onSurface) ??
          TextStyle(color: cs.onSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    cardTheme: FlexSubThemes.cardTheme(
      colorScheme: cs,
      radius: 16,
      elevation: 0,
    ).copyWith(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant),
      ),
    ),
    inputDecorationTheme: FlexSubThemes.inputDecorationTheme(
      colorScheme: cs,
      radius: 22,
      borderType: FlexInputBorderType.outline,
      filled: true,
    ).copyWith(
      fillColor: cs.surfaceContainerLowest,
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
