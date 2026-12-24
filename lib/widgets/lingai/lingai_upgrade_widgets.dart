import 'package:flutter/material.dart';
import 'package:lingafriq/screens/tabs_view/home/home_parts.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

/// Brand palette and cohesive flat warm surface tokens (restored pre-revamp colours).
/// Always use [ink] on [orange] and [gold].
abstract final class LingAiPalette {
  static const Color red = Color(0xFFC7463A);
  static const Color orange = Color(0xFFEB8937);
  static const Color gold = Color(0xFFF7CB46);
  static const Color ink = Color(0xFF2B2320);
  static const Color mutedInk = Color(0xFF6B5C54);
  static const Color canvas = Color(0xFFF8F4EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color warmTint = Color(0xFFFDF1E6);
  static const Color warmBorder = Color(0xFFEED3B8);
  static const Color redTint = Color(0xFFFBEDEB);
  static const Color redBorder = Color(0xFFE8C4BF);
  static const Color goldTint = Color(0xFFFEF6DA);
  static const Color goldBorder = Color(0xFFEFD270);
  static const Color border = Color(0xFFE7DDD3);

  static Color cardBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surfaceContainerLow
          : surface;

  static Color canvasBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surface
          : canvas;

  static Color hairline(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.outlineVariant
          : border;

  static Color secondaryInk(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : mutedInk;

  static Color tintWarm(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surfaceContainerHigh
          : warmTint;

  static Color tintRed(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4)
          : redTint;

  static Color tintGold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? gold.withValues(alpha: 0.18)
          : goldTint;

  static Color borderRed(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.35)
          : redBorder;
}

/// Reviewed greeting in [language] (a name such as "Yoruba" or a code such
/// as "yo"), taken only from the curated Home language identities.
/// Returns null when that language has no reviewed greeting.
String? lingAiGreetingForLanguage(String? language) {
  final raw = language?.trim() ?? '';
  if (raw.isEmpty) return null;
  final key = SupportedLanguages.getKeyFromCode(raw) ?? raw;
  final lower = key.toLowerCase();
  for (final e in kLanguageIdentities().entries) {
    if (lower.contains(e.key)) {
      final g = e.value.greeting?.trim();
      return (g == null || g.isEmpty) ? null : g;
    }
  }
  return null;
}

/// Target-language text style: bundled Andika.
TextStyle lingAiTargetStyle({
  double fontSize = 16,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
  double? height,
}) =>
    TextStyle(
      fontFamily: 'Andika',
      fontFamilyFallback: LingAfriqFonts.fallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );

/// Small uppercase tracked micro-label used in card headers and sections.
class LingAiMicroLabel extends StatelessWidget {
  const LingAiMicroLabel(
    this.text, {
    super.key,
    this.color,
    this.icon,
  });

  final String text;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color ?? LingAiPalette.secondaryInk(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: c),
          const SizedBox(width: 4),
        ],
        Text(
          text.toUpperCase(),
          style: LingAfriqFonts.roleStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: c,
            letterSpacing: 0.7,
          ),
        ),
      ],
    );
  }
}

/// Flat warm pill badge (e.g., AI draft notice, active tone, mode label).
class LingAiPillBadge extends StatelessWidget {
  const LingAiPillBadge({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? LingAiPalette.tintGold(context);
    final fg = foregroundColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).colorScheme.onSurface
            : LingAiPalette.ink);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: LingAfriqFonts.roleStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty-state / greeting heading: borderless expressive mascot with a
/// subtle flat accent bar, large Andika greeting in the learning language,
/// confident Nunito heading, and concise helper subtitle.
class LingAiGreetingHeading extends StatelessWidget {
  const LingAiGreetingHeading({
    super.key,
    required this.language,
    required this.fallback,
    this.pose = LingAiMascotPose.wave,
    this.mascotSize = 104,
    this.subtitle,
    this.compact = false,
    this.accentColor,
  });

  final String language;
  final String fallback;
  final LingAiMascotPose pose;
  final double mascotSize;
  final String? subtitle;
  final bool compact;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final greeting = lingAiGreetingForLanguage(language);
    final barColor = accentColor ?? LingAiPalette.gold;

    if (compact) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          LingAiMascot(pose: pose, size: mascotSize, decorative: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (greeting != null)
                  Semantics(
                    header: true,
                    label: '$greeting, greeting in $language',
                    excludeSemantics: true,
                    child: Text(
                      greeting,
                      style: lingAiTargetStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                        height: 1.12,
                      ),
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  fallback,
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontSize: greeting != null ? 16 : 20,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13.5,
                      color: LingAiPalette.secondaryInk(context),
                      height: 1.38,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LingAiMascot(pose: pose, size: mascotSize, decorative: true),
        const SizedBox(height: 10),
        if (greeting != null) ...[
          Semantics(
            header: true,
            label: '$greeting, greeting in $language',
            excludeSemantics: true,
            child: Text(
              greeting,
              textAlign: TextAlign.center,
              style: lingAiTargetStyle(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: cs.primary,
                height: 1.12,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          fallback,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            fontSize: greeting != null ? 18 : 22,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
            height: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: LingAfriqFonts.roleStyle(
                fontSize: 14,
                color: LingAiPalette.secondaryInk(context),
                height: 1.42,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Tactile flat stat tile used on end-of-session scorecards.
class LingAiScorecardMetric extends StatelessWidget {
  const LingAiScorecardMetric({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = highlight
        ? LingAiPalette.gold
        : LingAiPalette.tintWarm(context);
    final border = highlight
        ? LingAiPalette.gold
        : LingAiPalette.hairline(context);
    final valueColor = highlight ? LingAiPalette.ink : cs.onSurface;
    final labelColor = highlight
        ? LingAiPalette.ink.withValues(alpha: 0.78)
        : LingAiPalette.secondaryInk(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: valueColor,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LingAfriqFonts.roleStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Numbered ELSA/Speak-style checklist card for Roleplay objectives.
class LingAiRoleplayObjectiveCard extends StatelessWidget {
  const LingAiRoleplayObjectiveCard({
    super.key,
    required this.goals,
    required this.checkedGoals,
    required this.onToggle,
    this.title = 'Your goals',
  });

  final List<String> goals;
  final Set<String> checkedGoals;
  final ValueChanged<String> onToggle;
  final String title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final doneCount = goals.where(checkedGoals.contains).length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LingAiPalette.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LingAiPalette.hairline(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              LingAiMicroLabel(title, icon: Icons.flag_outlined),
              const Spacer(),
              LingAiPillBadge(
                label: '$doneCount/${goals.length}',
                backgroundColor: doneCount > 0
                    ? LingAiPalette.gold
                    : LingAiPalette.tintWarm(context),
                foregroundColor: LingAiPalette.ink,
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (i, goal) in goals.indexed) ...[
            if (i > 0) const SizedBox(height: 6),
            _ObjectiveRow(
              number: i + 1,
              goal: goal,
              done: checkedGoals.contains(goal),
              onTap: () => onToggle(goal),
              primary: cs.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _ObjectiveRow extends StatelessWidget {
  const _ObjectiveRow({
    required this.number,
    required this.goal,
    required this.done,
    required this.onTap,
    required this.primary,
  });

  final int number;
  final String goal;
  final bool done;
  final VoidCallback onTap;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: done
              ? LingAiPalette.tintRed(context)
              : LingAiPalette.canvasBg(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: done
                ? LingAiPalette.borderRed(context)
                : LingAiPalette.hairline(context),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? primary : LingAiPalette.cardBg(context),
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? primary : LingAiPalette.orange,
                  width: 1.5,
                ),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : Text(
                      '$number',
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                goal,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 14,
                  fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                  color: cs.onSurface,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Starter prompt row for Claude/ChatGPT-style empty Conversation screen.
class LingAiStarterPromptRow extends StatelessWidget {
  const LingAiStarterPromptRow({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: LingAiPalette.cardBg(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: LingAiPalette.hairline(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: LingAiPalette.tintWarm(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: cs.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: LingAiPalette.secondaryInk(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Session cache of Living Dictionary lemmas already saved, keyed by
/// "language|lemma" (lower-cased). The server also merges duplicates by
/// user + language + lemma, so a repeat save never creates a second entry.
class LingAiSavedWords {
  LingAiSavedWords._();
  static final ValueNotifier<Set<String>> saved =
      ValueNotifier<Set<String>>(<String>{});

  static String key(String language, String lemma) =>
      '${language.trim().toLowerCase()}|${lemma.trim().toLowerCase()}';

  static bool isSaved(String language, String lemma) =>
      saved.value.contains(key(language, lemma));

  static void mark(String language, String lemma) {
    saved.value = {...saved.value, key(language, lemma)};
  }
}

/// "Save to Review" words from a LingAI reply, stored in the Living Dictionary
/// (the Review saved-phrases deck reads from there). Shows saved state and
/// never saves twice.
class LingAiNewVocabSaver extends StatelessWidget {
  const LingAiNewVocabSaver({
    super.key,
    required this.language,
    required this.words,
    this.entrySource = 'conversation',
    this.service,
  });

  final String language;
  final List<({String word, String meaning})> words;
  final String entrySource;
  final LivingDictionaryService? service;

  Future<void> _save(BuildContext context, String word, String meaning) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (LingAiSavedWords.isSaved(language, word)) return;
    try {
      await (service ?? LivingDictionaryService()).addEntry(
        language: language,
        lemma: word.trim(),
        translation: meaning.trim().isEmpty ? null : meaning.trim(),
        entrySource: entrySource,
        reviewStatus: 'unreviewed',
      );
      LingAiSavedWords.mark(language, word);
      messenger?.showSnackBar(
        const SnackBar(content: Text('Saved to Review (Living Dictionary)')),
      );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not save right now')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = words.where((w) => w.word.trim().isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return ValueListenableBuilder<Set<String>>(
      valueListenable: LingAiSavedWords.saved,
      builder: (context, _, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const LingAiMicroLabel(
            'Save to Review',
            icon: Icons.bookmark_outline_rounded,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final w in items)
                _VocabSaveChip(
                  word: w.word.trim(),
                  meaning: w.meaning.trim(),
                  saved: LingAiSavedWords.isSaved(language, w.word),
                  onSave: () => _save(context, w.word, w.meaning),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VocabSaveChip extends StatelessWidget {
  const _VocabSaveChip({
    required this.word,
    required this.meaning,
    required this.saved,
    required this.onSave,
  });

  final String word;
  final String meaning;
  final bool saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: !saved,
      label: saved ? '$word saved to Review' : 'Save $word to Review',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: saved ? null : onSave,
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: saved
                ? LingAiPalette.goldTint
                : LingAiPalette.tintWarm(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: saved ? LingAiPalette.orange : LingAiPalette.warmBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      word,
                      style: lingAiTargetStyle(
                        fontSize: 14,
                        color: cs.onSurface,
                        height: 1.15,
                      ),
                    ),
                    if (meaning.isNotEmpty)
                      Text(
                        meaning,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 11,
                          color: LingAiPalette.secondaryInk(context),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: saved ? LingAiPalette.gold : LingAiPalette.cardBg(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  saved ? Icons.check_rounded : Icons.add_rounded,
                  size: 15,
                  color: saved ? LingAiPalette.ink : cs.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Suggested reply phrases shown just above the composer (ELSA pattern).
/// Only real model-provided phrases are shown; renders nothing when empty.
class LingAiSuggestedRepliesBar extends StatelessWidget {
  const LingAiSuggestedRepliesBar({
    super.key,
    required this.replies,
    required this.onPick,
    this.enabled = true,
    this.label = 'Try saying',
  });

  final List<String> replies;
  final ValueChanged<String> onPick;
  final bool enabled;
  final String label;

  @override
  Widget build(BuildContext context) {
    final items = replies
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty && r != '-')
        .take(3)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
      decoration: BoxDecoration(
        color: LingAiPalette.cardBg(context),
        border: Border(
          top: BorderSide(color: LingAiPalette.hairline(context)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LingAiMicroLabel(label, icon: Icons.chat_bubble_outline_rounded),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final r in items) ...[
                  Material(
                    color: LingAiPalette.tintWarm(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: LingAiPalette.warmBorder),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: enabled ? () => onPick(r) : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          r,
                          style: lingAiTargetStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps a reply bubble so tapping it shows or hides the reply's
/// translations (ELSA: tap a bubble to see the translation beneath it).
/// When [alwaysShown] is true (the learner turned translations on in
/// Settings) the translations stay visible and taps do nothing.
class LingAiTapToTranslate extends StatefulWidget {
  const LingAiTapToTranslate({
    super.key,
    required this.child,
    required this.alwaysShown,
    required this.hasTranslations,
  });

  final Widget Function(BuildContext context, bool showTranslations) child;
  final bool alwaysShown;
  final bool hasTranslations;

  @override
  State<LingAiTapToTranslate> createState() => _LingAiTapToTranslateState();
}

class _LingAiTapToTranslateState extends State<LingAiTapToTranslate> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final show = widget.alwaysShown || _shown;
    final content = widget.child(context, show);
    if (widget.alwaysShown || !widget.hasTranslations) return content;
    return Semantics(
      hint: _shown ? 'Hide translation' : 'Show translation',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _shown = !_shown),
        child: content,
      ),
    );
  }
}

/// Shared flat rounded composer pill container matching Gemini/ChatGPT bars.
class LingAiComposerFieldBox extends StatelessWidget {
  const LingAiComposerFieldBox({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: LingAiPalette.canvasBg(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: LingAiPalette.hairline(context)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: child,
    );
  }
}
