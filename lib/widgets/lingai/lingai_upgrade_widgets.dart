import 'package:flutter/material.dart';
import 'package:lingafriq/screens/tabs_view/home/home_parts.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

/// Brand palette (restored pre-revamp colours).
abstract final class LingAiPalette {
  static const Color red = Color(0xFFC7463A);
  static const Color orange = Color(0xFFEB8937);
  static const Color gold = Color(0xFFF7CB46);
  static const Color ink = Color(0xFF2B2320);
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

/// Empty-state / greeting heading: the reviewed greeting in the learner's
/// language (Andika, display size) with the existing English heading under
/// it. Falls back to the English heading alone when no greeting exists.
class LingAiGreetingHeading extends StatelessWidget {
  const LingAiGreetingHeading({
    super.key,
    required this.language,
    required this.fallback,
    this.pose = LingAiMascotPose.wave,
    this.mascotSize = 104,
    this.subtitle,
  });

  final String language;
  final String fallback;
  final LingAiMascotPose pose;
  final double mascotSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final greeting = lingAiGreetingForLanguage(language);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: mascotSize + 28,
          height: mascotSize + 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.55),
            shape: BoxShape.circle,
          ),
          child: LingAiMascot(pose: pose, size: mascotSize, decorative: true),
        ),
        const SizedBox(height: 14),
        if (greeting != null) ...[
          Semantics(
            header: true,
            label: '$greeting, greeting in $language',
            excludeSemantics: true,
            child: Text(
              greeting,
              textAlign: TextAlign.center,
              style: lingAiTargetStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: cs.primary,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          fallback,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            fontSize: greeting != null ? 16 : 20,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: LingAfriqFonts.roleStyle(
              fontSize: 14,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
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

/// "New words" from a LingAI reply, each with a Save to Review action that
/// stores the word in the Living Dictionary (the Review saved-phrases deck
/// reads from there). Shows the saved state and never saves twice.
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
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: LingAiSavedWords.saved,
      builder: (context, _, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'New words',
            style: LingAfriqFonts.roleStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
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
      label: saved
          ? '$word saved to Review'
          : 'Save $word to Review',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: saved ? null : onSave,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          decoration: BoxDecoration(
            color: saved
                ? LingAiPalette.gold.withValues(alpha: 0.35)
                : cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: saved ? LingAiPalette.orange : cs.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                saved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined,
                size: 16,
                color: saved ? LingAiPalette.ink : cs.primary,
              ),
              const SizedBox(width: 6),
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
                      ),
                    ),
                    if (meaning.isNotEmpty)
                      Text(
                        meaning,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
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
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      color: cs.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: LingAfriqFonts.roleStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final r in items) ...[
                  ActionChip(
                    avatar: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 15,
                      color: cs.primary,
                    ),
                    label: Text(
                      r,
                      style: lingAiTargetStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: cs.onSurface,
                      ),
                    ),
                    backgroundColor: cs.surfaceContainerLowest,
                    side: BorderSide(color: cs.primary.withValues(alpha: 0.35)),
                    onPressed: enabled ? () => onPick(r) : null,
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
