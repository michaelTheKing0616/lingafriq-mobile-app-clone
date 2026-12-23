import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_providers.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';

Widget polieBuildAnimatedWordFlow(String text, TextStyle style) {
  final reduceMotion = false;
  final words = text
      .split(RegExp(r'\s+'))
      .where((w) => w.trim().isNotEmpty)
      .toList();
  return Wrap(
    spacing: 4,
    runSpacing: 2,
    children: [
      for (var i = 0; i < words.length; i++)
        reduceMotion
            ? Text(words[i], style: style)
            : TweenAnimationBuilder<double>(
                key: ValueKey('${words[i]}-$i-$text'),
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 100 + (i * 15).clamp(0, 320)),
                builder: (context, value, child) =>
                    Opacity(opacity: value, child: child),
                child: Text(words[i], style: style),
              ),
    ],
  );
}

InputDecoration polieInputDecoration(ModeTheme theme, String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: theme.body.withValues(alpha: 0.7)),
    filled: true,
    fillColor: theme.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: theme.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: theme.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: theme.accent, width: 1.5),
    ),
  );
}

Widget poliePeriodChip({
  required BuildContext context,
  required String label,
  required bool selected,
  required VoidCallback onTap,
}) {
  final cs = Theme.of(context).colorScheme;
  final compact = MediaQuery.sizeOf(context).width < 360;
  return Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: selected ? cs.primary : cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: LingAfriqFonts.roleStyle(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: compact ? 12.5 : 13.5,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Returns ONE unified calm neutral + single brand accent theme across all
/// LingAI modes (no per-mode dark screens, cream/orange splits, or textile
/// accent palettes).
ModeTheme polieThemeForMode(PolieMode mode, {ColorScheme? colorScheme}) {
  if (colorScheme != null) {
    return ModeTheme(
      background: colorScheme.surface,
      card: colorScheme.surfaceContainerLowest,
      title: colorScheme.onSurface,
      body: colorScheme.onSurfaceVariant,
      border: colorScheme.outlineVariant,
      accent: colorScheme.primary,
    );
  }
  return const ModeTheme(
    background: LingAfriqTokens.hexFFF5F7FA,
    card: LingAfriqTokens.hexFFFFFFFF,
    title: LingAfriqTokens.hexFF1A1C24,
    body: LingAfriqTokens.hexFF5C5C5C,
    border: LingAfriqTokens.hexFFDADDEB,
    accent: LingAfriqTokens.navy,
  );
}

Widget polieSrsButton(
  BuildContext context,
  String label,
  Color color,
  VoidCallback? onTap, {
  String? intervalLabel,
  Color? foregroundColor,
}) {
  final cs = Theme.of(context).colorScheme;
  final compact = MediaQuery.sizeOf(context).width < 360;
  final disabled = onTap == null;
  final fg = foregroundColor ??
      (color.computeLuminance() > 0.45 ? cs.onSurface : LingAfriqTokens.hexFFFFFFFF);
  return Semantics(
    button: true,
    enabled: !disabled,
    label: intervalLabel == null ? label : '$label, $intervalLabel',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Opacity(
        opacity: disabled ? 0.45 : 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 8 : 10,
              horizontal: 6,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color == cs.surfaceContainerLowest
                    ? cs.outlineVariant
                    : color,
              ),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LingAfriqFonts.roleStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 12 : 13,
                  ),
                ),
                if (intervalLabel != null && intervalLabel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    intervalLabel,
                    maxLines: 1,
                    style: LingAfriqFonts.roleStyle(
                      color: fg.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget polieStatCard(
  BuildContext context,
  String label,
  String value,
  Color stripe,
) {
  final cs = Theme.of(context).colorScheme;
  final compact = MediaQuery.sizeOf(context).width < 360;
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(polieStatIcon(label), size: 16, color: cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LingAfriqFonts.roleStyle(
                  fontSize: compact ? 11.5 : 12.5,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            fontSize: compact ? 20 : 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
      ],
    ),
  );
}

IconData polieStatIcon(String label) {
  final normalized = label.toLowerCase();
  if (normalized.contains('word')) return Icons.menu_book_rounded;
  if (normalized.contains('accuracy')) return Icons.track_changes_rounded;
  if (normalized.contains('streak')) return Icons.local_fire_department_rounded;
  if (normalized.contains('lesson')) return Icons.school_outlined;
  if (normalized.contains('review')) return Icons.replay_rounded;
  return Icons.insights_rounded;
}

Color polieSkillColor(String skill) {
  return LingAfriqTokens.navy;
}
