import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart'
    show AppLanguage;
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/screens/tutor/tutor_ai_honesty.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

/// Story Mode — cultural banner, paragraph reveal, tap-for-translation, TTS narration, moral card, save to library, alternate endings.
class TutorStoryModeScreen extends HookConsumerWidget {
  const TutorStoryModeScreen({
    super.key,
    this.generateStoryOverride,
    this.alternateEndingOverride,
  });

  static const String _kSavedStoriesKey = 'polie_saved_stories';

  static const Key alternateErrorKey = ValueKey<String>(
    'tutor-story-alternate-error',
  );

  static const Key alternateRetryKey = ValueKey<String>(
    'tutor-story-alternate-retry',
  );

  static const Key saveErrorKey = ValueKey<String>('tutor-story-save-error');

  /// Test seam. Production leaves this null and calls the gateway.
  final Future<Map<String, dynamic>> Function()? generateStoryOverride;

  /// Test seam. Production leaves this null and calls the gateway.
  final Future<String> Function()? alternateEndingOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeController = useTextEditingController();
    final selectedLanguage = useState<AppLanguage>(AppLanguage.yoruba);
    final userLevel = useState('A1');
    final isLoading = useState(false);
    final storyResult = useState<Map<String, dynamic>?>(null);
    final showTranslation = useState(false);
    final showVocabulary = useState(false);
    final currentQuizIndex = useState<int?>(null);
    final availableLanguages = AppLanguage.values;
    final revealedParagraphs = useState(1);
    final savedToLibrary = useState(false);
    final alternateEnding = useState<String?>(null);
    final isLoadingAlternate = useState(false);
    final alternateError = useState<String?>(null);
    final saveError = useState<String?>(null);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> speakParagraph(String text, String languageCode) async {
      try {
        await ref
            .read(ttsProvider.notifier)
            .speak(text, languageName: languageCode, speed: 0.45);
      } catch (_) {}
    }

    Future<Map<String, dynamic>> generateStoryWithGroq({
      required String theme,
      required String language,
      required String userLevel,
    }) async {
      final prompt =
          '''
You are Polie, an elite African language tutor and storyteller.
Create a culturally authentic short story based on the provided theme.

TARGET_LANGUAGE: $language
CEFR_LEVEL: $userLevel
THEME: $theme

Return STRICT JSON ONLY (no markdown, no code fences) with this exact shape:
{
  "title": "Short, compelling title in $language",
  "story": "Story text in $language. Use correct orthography/diacritics for Yoruba/Igbo/Twi. 4-8 short paragraphs.",
  "translation": "Accurate English translation of the story (same structure).",
  "vocabulary": [
    {"term": "word/phrase in $language", "translation": "English", "partOfSpeech": "noun|verb|adj|adv|phrase", "example": "Example sentence in $language"},
    {"term": "...", "translation": "...", "partOfSpeech": "...", "example": "..."}
  ],
  "comprehension": [
    {"question": "Question in English about the story", "options": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "1 sentence explanation"},
    {"question": "...", "options": ["A", "B", "C", "D"], "correctIndex": 2, "explanation": "..."}
  ],
  "moralOrCulturalContext": "1-2 sentences on the moral or cultural meaning of the story."
}

Quality requirements:
- Include at least 8 vocabulary items.
- Include exactly 5 comprehension questions.
- Keep content age-safe and culturally respectful.
''';

      final resp = await ApiService.post(
        '/api/ai/chat/completion',
        data: {
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
          'systemPrompt':
              'You output only valid JSON. Never include markdown or commentary.',
          'temperature': 0.35,
          'max_tokens': 1400,
          'language': language,
          'languageCode': selectedLanguage.value.code,
          'sourceLanguage': 'en',
          'targetLanguage': selectedLanguage.value.code,
          'cefr': userLevel,
          'mode': 'story',
        },
      );
      if (resp.statusCode != 200 || resp.data == null) {
        throw Exception('AI request failed. Please try again.');
      }
      final content = (resp.data is Map)
          ? (resp.data['content']?.toString() ?? '')
          : '';
      if (content.trim().isEmpty)
        throw Exception('AI returned an empty response. Please try again.');
      return parseTutorJsonOrThrow(content);
    }

    Future<void> generateStory() async {
      if (themeController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a story theme')),
        );
        return;
      }

      isLoading.value = true;
      await safeAsync(
        context: context,
        operation: () async {
          final result = generateStoryOverride != null
              ? await generateStoryOverride!()
              : await generateStoryWithGroq(
                  theme: themeController.text.trim(),
                  language: selectedLanguage.value.name,
                  userLevel: userLevel.value,
                );

          storyResult.value = result;
          revealedParagraphs.value = 1;
          savedToLibrary.value = false;
          alternateEnding.value = null;
          alternateError.value = null;
          saveError.value = null;
        },
        errorContext: 'generateStory',
        showError: true,
      );
      isLoading.value = false;
    }

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Generating story...',
      child: Scaffold(
        backgroundColor: LqColors.canvas,
        // AI disclosure stays reachable from the header "AI" info button.
        body: SafeArea(
          child: Container(
            color: LqColors.canvas,
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(
                    context,
                    showTranslation.value,
                    showVocabulary.value,
                    (show) => showTranslation.value = show,
                    (show) => showVocabulary.value = show,
                    isDark,
                  ),
                  Expanded(
                    child: storyResult.value != null
                        ? _buildStoryContent(
                            context,
                            storyResult.value!,
                            showTranslation.value,
                            showVocabulary.value,
                            currentQuizIndex.value,
                            (index) => currentQuizIndex.value = index,
                            isDark,
                            revealedParagraphs.value,
                            () => revealedParagraphs.value =
                                revealedParagraphs.value + 1,
                            savedToLibrary.value,
                            () async {
                              if (savedToLibrary.value) return;
                              saveError.value = null;
                              try {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                final saved =
                                    prefs.getStringList(_kSavedStoriesKey) ??
                                    [];
                                final story = storyResult.value!;
                                final entry = jsonEncode({
                                  'title': story['title'],
                                  'story': story['story'],
                                  'translation': story['translation'],
                                  'ts': DateTime.now().toIso8601String(),
                                });
                                saved.add(entry);
                                await prefs.setStringList(
                                  _kSavedStoriesKey,
                                  saved,
                                );
                                savedToLibrary.value = true;
                                HapticFeedback.mediumImpact();
                                if (context.mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Saved to library'),
                                    ),
                                  );
                              } catch (_) {
                                saveError.value =
                                    'The story was not saved. Try again.';
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'The story was not saved. Try again.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            alternateEnding.value,
                            isLoadingAlternate.value,
                            alternateError.value,
                            saveError.value,
                            () async {
                              if (storyResult.value == null) return;
                              isLoadingAlternate.value = true;
                              alternateError.value = null;
                              try {
                                final String content;
                                if (alternateEndingOverride != null) {
                                  content = (await alternateEndingOverride!())
                                      .trim();
                                } else {
                                  final theme =
                                      storyResult.value!['title'] ?? 'Story';
                                  final storyText =
                                      storyResult.value!['story'] ?? '';
                                  final resp = await ApiService.post(
                                    '/api/ai/chat/completion',
                                    data: {
                                      'messages': [
                                        {
                                          'role': 'user',
                                          'content':
                                              'Write a short alternate ending (2-4 sentences) for this story. Story title: $theme. Story text (end): ${storyText.length > 200 ? storyText.substring(storyText.length - 200) : storyText}. Return only the alternate ending text, no JSON.',
                                        },
                                      ],
                                      'temperature': 0.4,
                                      'max_tokens': 200,
                                      'language': selectedLanguage.value.name,
                                      'languageCode':
                                          selectedLanguage.value.code,
                                      'sourceLanguage': 'en',
                                      'targetLanguage':
                                          selectedLanguage.value.code,
                                      'cefr': userLevel.value,
                                      'mode': 'story',
                                    },
                                  );
                                  if (resp.statusCode != 200 ||
                                      resp.data == null) {
                                    throw Exception(
                                      'AI request failed. Please try again.',
                                    );
                                  }
                                  content = ((resp.data is Map)
                                          ? (resp.data['content']?.toString() ??
                                                '')
                                          : resp.data.toString())
                                      .trim();
                                }
                                if (content.isEmpty) {
                                  throw Exception(
                                    'No reply came back. The tutor cannot answer right now. Try again later. Polie did not speak for you.',
                                  );
                                }
                                alternateEnding.value = content;
                              } catch (_) {
                                alternateEnding.value = null;
                                alternateError.value =
                                    'No reply came back. The tutor cannot answer right now. Try again later. Polie did not speak for you.';
                              }
                              isLoadingAlternate.value = false;
                            },
                            (String text) => speakParagraph(
                              text,
                              selectedLanguage.value.code,
                            ),
                          )
                        : _buildStoryInput(
                            context,
                            themeController,
                            selectedLanguage,
                            availableLanguages,
                            userLevel.value,
                            (level) => userLevel.value = level,
                            isLoading.value,
                            generateStory,
                            isDark,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool showTranslation,
    bool showVocabulary,
    Function(bool) onTranslationToggle,
    Function(bool) onVocabularyToggle,
    bool isDark,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: PolieSpacing.sm,
        vertical: PolieSpacing.xs,
      ),
      child: Row(
        children: [
          Semantics(
            label: 'Go back',
            button: true,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: LqColors.ink,
                semanticLabel: 'Back',
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Expanded(
            child: Text(
              'Cultural Stories',
              style: lqText(22, weight: FontWeight.w800),
            ),
          ),
          Semantics(
            label: showTranslation
                ? 'Translation on. Tap to hide'
                : 'Translation off. Tap to show',
            button: true,
            child: IconButton(
              icon: Icon(
                showTranslation
                    ? Icons.translate_rounded
                    : Icons.translate_outlined,
                color: showTranslation ? LqColors.accent : LqColors.muted,
                semanticLabel: 'Toggle translation',
              ),
              onPressed: () => onTranslationToggle(!showTranslation),
              tooltip: 'Toggle Translation',
            ),
          ),
          Semantics(
            label: showVocabulary
                ? 'Vocabulary on. Tap to hide'
                : 'Vocabulary off. Tap to show',
            button: true,
            child: IconButton(
              icon: Icon(
                showVocabulary
                    ? Icons.menu_book_rounded
                    : Icons.menu_book_outlined,
                color: showVocabulary ? LqColors.accent : LqColors.muted,
                semanticLabel: 'Vocabulary',
              ),
              onPressed: () => onVocabularyToggle(!showVocabulary),
              tooltip: 'Vocabulary',
            ),
          ),
          const _StoryAiInfoButton(),
        ],
      ),
    );
  }

  Widget _buildStoryInput(
    BuildContext context,
    TextEditingController themeController,
    ValueNotifier<AppLanguage> selectedLanguage,
    List<AppLanguage> availableLanguages,
    String userLevel,
    Function(String) onLevelChanged,
    bool isLoading,
    VoidCallback onGenerate,
    bool isDark,
  ) {
    const themes = [
      ('Market day', Icons.storefront_outlined),
      ('Family', Icons.family_restroom_outlined),
      ('Festival', Icons.celebration_outlined),
      ('Travel', Icons.luggage_outlined),
      ('Folktale', Icons.auto_stories_outlined),
      ('School', Icons.school_outlined),
    ];
    Widget chip({
      required String label,
      required bool selected,
      required VoidCallback onTap,
      IconData? icon,
    }) => LqTactile(
      expand: false,
      selected: selected,
      radius: 999,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 18,
              color: selected ? LqColors.accent : LqColors.muted,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: lqText(
              15,
              weight: FontWeight.w700,
              color: selected ? LqColors.accent : LqColors.ink,
            ).copyWith(fontFamilyFallback: LingAfriqFonts.fallback),
          ),
        ],
      ),
    );
    Widget label(String t) => Padding(
      padding: EdgeInsets.only(bottom: PolieSpacing.sm),
      child: Text(t, style: lqText(15, weight: FontWeight.w800)),
    );
    return SingleChildScrollView(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const LingAiMascot(pose: LingAiMascotPose.pointRight, size: 80),
              SizedBox(width: PolieSpacing.sm),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(PolieSpacing.md),
                  decoration: BoxDecoration(
                    color: LqColors.canvas,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: LqColors.border, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pick a story',
                        style: lqText(20, weight: FontWeight.w800),
                      ),
                      SizedBox(height: PolieSpacing.xs),
                      Text(
                        'Choose a theme and I will tell you a short story to read and listen to.',
                        style: lqText(14, color: LqColors.muted, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.lg),
          label('Story theme'),
          Wrap(
            spacing: PolieSpacing.sm,
            runSpacing: PolieSpacing.xs,
            children: [
              for (final t in themes)
                chip(
                  label: t.$1,
                  icon: t.$2,
                  selected:
                      themeController.text.trim().toLowerCase() ==
                      t.$1.toLowerCase(),
                  onTap: () => themeController.text = t.$1,
                ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          Semantics(
            label: 'Story theme',
            child: TextField(
              controller: themeController,
              decoration: InputDecoration(
                hintText: 'Or type your own theme',
                filled: true,
                fillColor: LqColors.canvas,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: PolieSpacing.md,
                  vertical: PolieSpacing.md,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: LqColors.border,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: LqColors.accent,
                    width: 2,
                  ),
                ),
              ),
              style: PolieTypography.body(context),
            ),
          ),
          SizedBox(height: PolieSpacing.md),
          label('Language'),
          Builder(
            builder: (context) {
              final chips = [
                for (final lang in availableLanguages)
                  chip(
                    // Ethiopic names have no bundled font, so show the English name.
                    label: lang == AppLanguage.amharic
                        ? 'Amharic'
                        : (lang == AppLanguage.tigrinya
                              ? 'Tigrinya'
                              : lang.displayName),
                    selected: lang == selectedLanguage.value,
                    onTap: () => selectedLanguage.value = lang,
                  ),
              ];
              final half = (chips.length + 1) ~/ 2;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final row in [chips.take(half), chips.skip(half)])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          children: [
                            for (final c in row)
                              Padding(
                                padding: EdgeInsets.only(right: PolieSpacing.xs),
                                child: c,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: PolieSpacing.lg),
          label('Level'),
          Wrap(
            spacing: PolieSpacing.sm,
            runSpacing: PolieSpacing.xs,
            children: [
              for (final level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'])
                chip(
                  label: level,
                  selected: level == userLevel,
                  onTap: () => onLevelChanged(level),
                ),
            ],
          ),
          SizedBox(height: PolieSpacing.xl),
          Semantics(
            label: 'Generate story',
            button: true,
            child: PoliePrimaryButton(
              label: 'Generate Story',
              onPressed: isLoading ? null : onGenerate,
              loading: isLoading,
              icon: Icons.auto_stories_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryContent(
    BuildContext context,
    Map<String, dynamic> result,
    bool showTranslation,
    bool showVocabulary,
    int? currentQuizIndex,
    Function(int?) onQuizIndexChanged,
    bool isDark,
    int revealedParagraphs,
    VoidCallback onRevealNext,
    bool savedToLibrary,
    VoidCallback onSaveToLibrary,
    String? alternateEnding,
    bool isLoadingAlternate,
    String? alternateError,
    String? saveError,
    VoidCallback onGenerateAlternateEnding,
    void Function(String)? onSpeakParagraph,
  ) {
    final storyText = (result['story'] ?? '') as String;
    final translationText = (result['translation'] ?? '') as String;
    final paragraphs = storyText
        .split(RegExp(r'\n\s*\n'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    final translationParagraphs = translationText
        .split(RegExp(r'\n\s*\n'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    final toShow = paragraphs.take(revealedParagraphs).toList();
    final hasMore = revealedParagraphs < paragraphs.length;
    final vocab = (result['vocabulary'] as List?) ?? [];
    final moral = result['moralOrCulturalContext']?.toString();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PolieSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cultural story banner with animated art
                _CulturalStoryBanner(
                  title: result['title'] ?? 'Story',
                  isDark: isDark,
                ),
                SizedBox(height: PolieSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: LqProgress(
                        value: paragraphs.isEmpty
                            ? 0
                            : toShow.length / paragraphs.length,
                        height: 10,
                      ),
                    ),
                    SizedBox(width: PolieSpacing.sm),
                    Text(
                      'Paragraph ${toShow.length} of ${paragraphs.length}',
                      style: lqText(
                        13,
                        weight: FontWeight.w800,
                        color: LqColors.muted,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: PolieSpacing.md),
                // Paragraph-by-paragraph reveal
                ...toShow.asMap().entries.map((entry) {
                  final i = entry.key;
                  final para = entry.value;
                  final transPara = i < translationParagraphs.length
                      ? translationParagraphs[i]
                      : '';
                  return Padding(
                    padding: EdgeInsets.only(bottom: PolieSpacing.md),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        PolieSpacing.md,
                        PolieSpacing.md,
                        PolieSpacing.xs,
                        PolieSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: LqColors.canvas,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: LqColors.border, width: 1.5),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _TapToTranslateParagraph(
                              text: para,
                              translation: transPara,
                              showTranslation: showTranslation,
                              vocabulary: vocab,
                            ),
                          ),
                          if (onSpeakParagraph != null)
                            Semantics(
                              label: 'Listen to paragraph',
                              button: true,
                              child: IconButton(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  onSpeakParagraph(para);
                                },
                                icon: Icon(
                                  Icons.record_voice_over_rounded,
                                  color: LqColors.accent,
                                  size: 22.sp,
                                  semanticLabel: 'Listen',
                                ),
                                tooltip: 'Listen',
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                if (hasMore)
                  Center(
                    child: Semantics(
                      label: 'Reveal next paragraph',
                      button: true,
                      child: PoliePrimaryButton(
                        label: 'Reveal next paragraph',
                        icon: Icons.keyboard_arrow_down_rounded,
                        onPressed: onRevealNext,
                      ),
                    ),
                  ),
                if (hasMore) ...[
                  SizedBox(height: PolieSpacing.md),
                  for (var k = toShow.length; k < paragraphs.length; k++)
                    Padding(
                      padding: EdgeInsets.only(bottom: PolieSpacing.sm),
                      child: Semantics(
                        label: 'Paragraph ${k + 1} is still hidden',
                        child: Container(
                          padding: EdgeInsets.all(PolieSpacing.md),
                          decoration: BoxDecoration(
                            color: LqColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: LqColors.border,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 20.sp,
                                color: LqColors.muted,
                              ),
                              SizedBox(width: PolieSpacing.sm),
                              Text(
                                'Paragraph ${k + 1}',
                                style: lqText(
                                  15,
                                  weight: FontWeight.w700,
                                  color: LqColors.muted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Coming up',
                                style: lqText(13, color: LqColors.muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (vocab.isNotEmpty) ...[
                    SizedBox(height: PolieSpacing.sm),
                    Text(
                      'Words in this story',
                      style: lqText(15, weight: FontWeight.w800),
                    ),
                    SizedBox(height: PolieSpacing.sm),
                    Wrap(
                      spacing: PolieSpacing.sm,
                      runSpacing: PolieSpacing.sm,
                      children: [
                        for (final v in vocab.whereType<Map>())
                          if ((v['word'] ?? v['term'] ?? '')
                              .toString()
                              .trim()
                              .isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: LqColors.goldTint,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: LqColors.gold,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                (v['meaning'] ?? '').toString().trim().isEmpty
                                    ? (v['word'] ?? v['term']).toString()
                                    : '${v['word'] ?? v['term']} · ${v['meaning']}',
                                style: lqText(14, weight: FontWeight.w700),
                              ),
                            ),
                      ],
                    ),
                  ],
                ],
                if (!hasMore && moral != null && moral.isNotEmpty) ...[
                  SizedBox(height: PolieSpacing.lg),
                  Container(
                    padding: EdgeInsets.all(PolieSpacing.md),
                    decoration: BoxDecoration(
                      color: LqColors.goldTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: LqColors.gold, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.volunteer_activism_rounded,
                              color: LqColors.warm,
                              size: 20.sp,
                            ),
                            SizedBox(width: PolieSpacing.xs),
                            Text(
                              'Moral & cultural context',
                              style: PolieTypography.label(context),
                            ),
                          ],
                        ),
                        SizedBox(height: PolieSpacing.sm),
                        Text(moral, style: PolieTypography.body(context)),
                      ],
                    ),
                  ),
                ],
                if (!hasMore)
                Semantics(
                  label: savedToLibrary
                      ? 'Saved to library'
                      : 'Save to library',
                  button: true,
                  child: PoliePrimaryButton(
                    label: savedToLibrary ? 'Saved' : 'Save to library',
                    icon: savedToLibrary
                        ? Icons.check_circle
                        : Icons.bookmark_add_rounded,
                    onPressed: savedToLibrary ? null : onSaveToLibrary,
                    enabled: !savedToLibrary,
                  ),
                ),
                if (!hasMore &&
                    result['comprehension'] != null &&
                    (result['comprehension'] as List).isNotEmpty) ...[
                  SizedBox(height: PolieSpacing.md),
                  _ComprehensionQuiz(
                    questions: result['comprehension'] as List,
                    currentIndex: currentQuizIndex,
                    onIndexChanged: onQuizIndexChanged,
                    isDark: isDark,
                  ),
                ],
                if (!hasMore) ...[
                SizedBox(height: PolieSpacing.sm),
                Semantics(
                  label: 'Generate alternate ending',
                  button: true,
                  child: PoliePrimaryButton(
                    label: 'Alternate ending',
                    icon: Icons.lightbulb_outline_rounded,
                    loading: isLoadingAlternate,
                    onPressed: isLoadingAlternate
                        ? null
                        : onGenerateAlternateEnding,
                  ),
                ),
                if (saveError != null && saveError.isNotEmpty) ...[
                  SizedBox(height: PolieSpacing.md),
                  Text(
                    saveError,
                    key: TutorStoryModeScreen.saveErrorKey,
                    style: PolieTypography.body(context),
                  ),
                ],
                if (alternateError != null && alternateError.isNotEmpty) ...[
                  SizedBox(height: PolieSpacing.md),
                  Text(
                    alternateError,
                    key: TutorStoryModeScreen.alternateErrorKey,
                    style: PolieTypography.body(context),
                  ),
                  SizedBox(height: PolieSpacing.sm),
                  PoliePrimaryButton(
                    key: TutorStoryModeScreen.alternateRetryKey,
                    label: 'Retry',
                    onPressed: isLoadingAlternate
                        ? null
                        : onGenerateAlternateEnding,
                  ),
                ],
                if (alternateEnding != null && alternateEnding.isNotEmpty) ...[
                  SizedBox(height: PolieSpacing.md),
                  PolieGlassCard(
                    padding: EdgeInsets.all(PolieSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alternate ending',
                          style: PolieTypography.label(context),
                        ),
                        SizedBox(height: PolieSpacing.sm),
                        Text(
                          alternateEnding,
                          style: PolieTypography.body(context),
                        ),
                      ],
                    ),
                  ),
                ],
                ],
              ],
            ),
          ),
        ),
        if (showVocabulary && vocab.isNotEmpty)
          _VocabularyDrawer(vocabulary: vocab, isDark: isDark),
      ],
    );
  }
}

/// Cultural story banner with gradient and geometric pattern (animated cultural art).
class _CulturalStoryBanner extends StatelessWidget {
  final String title;
  final bool isDark;

  const _CulturalStoryBanner({required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 170,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/lang_yoruba.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: PolieSpacing.md,
                  vertical: PolieSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: LqColors.canvas,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LqColors.border, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: lqText(22, weight: FontWeight.w800),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Cultural Story',
                      style: lqText(
                        13,
                        weight: FontWeight.w600,
                        color: LqColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

/// Paragraph text with tap-for-translation on words (from vocabulary or show translation line).
class _TapToTranslateParagraph extends StatelessWidget {
  final String text;
  final String translation;
  final bool showTranslation;
  final List vocabulary;

  const _TapToTranslateParagraph({
    required this.text,
    required this.translation,
    required this.showTranslation,
    required this.vocabulary,
  });

  @override
  Widget build(BuildContext context) {
    final sameText =
        translation.trim().toLowerCase() == text.trim().toLowerCase();
    if (showTranslation && translation.isNotEmpty && !sameText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: PolieTypography.body(context)),
          SizedBox(height: PolieSpacing.sm),
          Text(
            translation,
            style: PolieTypography.bodySmall(context).copyWith(
              color: LqColors.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }
    final words = text.split(RegExp(r'\s+'));
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: words.map((word) {
        final clean = word.replaceAll(RegExp(r'[^\w\s]'), '');
        final vocabMatch = vocabulary
            .cast<Map<String, dynamic>>()
            .where(
              (v) =>
                  (v['term'] ?? v['word'] ?? '')
                      .toString()
                      .toLowerCase()
                      .contains(clean.toLowerCase()) ||
                  clean.toLowerCase().contains(
                    (v['term'] ?? v['word'] ?? '').toString().toLowerCase(),
                  ),
            )
            .toList();
        return GestureDetector(
          onTap: () {
            if (vocabMatch.isEmpty) return;
            HapticFeedback.lightImpact();
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: LqColors.canvas,
                title: Text(
                  vocabMatch.first['term'] ?? word,
                  style: PolieTypography.label(ctx),
                ),
                content: Text(
                  (vocabMatch.first['translation'] ??
                          vocabMatch.first['meaning'] ??
                          translation)
                      .toString(),
                  style: PolieTypography.body(ctx),
                ),
              ),
            );
          },
          child: Text(
            '$word ',
            style: PolieTypography.body(context).copyWith(
              decoration: vocabMatch.isNotEmpty
                  ? TextDecoration.underline
                  : null,
              decorationColor: LqColors.accent,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _VocabularyDrawer extends StatelessWidget {
  final List vocabulary;
  final bool isDark;

  const _VocabularyDrawer({required this.vocabulary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200.h,
      decoration: const BoxDecoration(
        color: LqColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: LqColors.border, width: 1.5)),
      ),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.symmetric(vertical: PolieSpacing.sm),
            decoration: BoxDecoration(
              color: LqColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(PolieSpacing.md),
              itemCount: vocabulary.length,
              itemBuilder: (context, index) {
                final vocab = vocabulary[index] as Map<String, dynamic>;
                return Container(
                  margin: EdgeInsets.only(bottom: PolieSpacing.sm),
                  padding: EdgeInsets.symmetric(vertical: PolieSpacing.xs),
                  decoration: BoxDecoration(
                    color: LqColors.warmTint,
                    borderRadius: BorderRadius.circular(PolieRadius.md),
                  ),
                  child: ListTile(
                    title: Text(
                      (vocab['word'] ?? vocab['term'] ?? '').toString(),
                      style: PolieTypography.body(context),
                    ),
                    subtitle: Text(
                      (vocab['meaning'] ?? vocab['translation'] ?? '')
                          .toString(),
                      style: PolieTypography.bodySmall(context),
                    ),
                    trailing: vocab['example'] != null
                        ? IconButton(
                            icon: const Icon(
                              Icons.info_outline_rounded,
                              color: LqColors.accent,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: LqColors.canvas,
                                  title: Text(
                                    'Example',
                                    style: PolieTypography.label(context),
                                  ),
                                  content: Text(
                                    vocab['example'].toString(),
                                    style: PolieTypography.body(context),
                                  ),
                                ),
                              );
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ComprehensionQuiz extends StatefulWidget {
  final List questions;
  final int? currentIndex;
  final Function(int?) onIndexChanged;
  final bool isDark;

  const _ComprehensionQuiz({
    required this.questions,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.isDark,
  });

  @override
  State<_ComprehensionQuiz> createState() => _ComprehensionQuizState();
}

class _ComprehensionQuizState extends State<_ComprehensionQuiz> {
  int? selectedAnswer;

  @override
  Widget build(BuildContext context) {
    if (widget.currentIndex == null ||
        widget.currentIndex! >= widget.questions.length) {
      return Container(
        padding: EdgeInsets.all(PolieSpacing.md),
        decoration: BoxDecoration(
          color: LqColors.canvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: LqColors.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const LingAiMascot(
                  pose: LingAiMascotPose.determined,
                  size: 56,
                ),
                SizedBox(width: PolieSpacing.sm),
                Expanded(
                  child: Text(
                    'Check your understanding with ${widget.questions.length} quick ${widget.questions.length == 1 ? 'question' : 'questions'}.',
                    style: lqText(15, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            SizedBox(height: PolieSpacing.sm),
            Center(
              child: Semantics(
                label: 'Start quiz',
                button: true,
                child: PoliePrimaryButton(
                  label: 'Start Quiz',
                  onPressed: () => widget.onIndexChanged(0),
                  icon: Icons.quiz_rounded,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final question =
        widget.questions[widget.currentIndex!] as Map<String, dynamic>;

    return Padding(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: PolieGlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${widget.currentIndex! + 1} of ${widget.questions.length}',
              style: PolieTypography.label(context),
            ),
            SizedBox(height: PolieSpacing.md),
            Text(
              question['question'] ?? '',
              style: PolieTypography.body(context),
            ),
            SizedBox(height: PolieSpacing.lg),
            ...(question['options'] as List? ?? []).asMap().entries.map((
              entry,
            ) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = selectedAnswer == index;
              final rawCorrect = question['correctIndex'] ?? question['answer'];
              final correctIdx = rawCorrect is int
                  ? rawCorrect
                  : (rawCorrect is num ? rawCorrect.toInt() : null);
              final isCorrect = correctIdx != null && index == correctIdx;

              return Container(
                margin: EdgeInsets.only(bottom: PolieSpacing.sm),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isCorrect ? LqColors.goldTint : LqColors.accentTint)
                      : LqColors.canvas,
                  borderRadius: BorderRadius.circular(PolieRadius.md),
                  border: Border.all(
                    color: isSelected
                        ? (isCorrect ? LqColors.gold : LqColors.accent)
                        : LqColors.border,
                    width: 1.5,
                  ),
                ),
                child: Semantics(
                  label:
                      'Answer option: $option. ${isSelected ? (isCorrect ? 'Correct' : 'Incorrect') : ''}',
                  button: true,
                  child: ListTile(
                    title: Text(
                      option.toString(),
                      style: PolieTypography.body(context),
                    ),
                    trailing: isSelected
                        ? Icon(
                            isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: isCorrect
                                ? LqColors.ink
                                : LqColors.accent,
                            semanticLabel: isCorrect ? 'Correct' : 'Incorrect',
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        selectedAnswer = index;
                      });
                      Future.delayed(const Duration(seconds: 1), () {
                        if (widget.currentIndex! <
                            widget.questions.length - 1) {
                          widget.onIndexChanged(widget.currentIndex! + 1);
                          setState(() {
                            selectedAnswer = null;
                          });
                        } else {
                          widget.onIndexChanged(null);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Quiz completed!')),
                          );
                        }
                      });
                    },
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Small "AI" info button: opens the AI disclosure and the curriculum note.
class _StoryAiInfoButton extends StatelessWidget {
  const _StoryAiInfoButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'About AI in this mode',
      child: InkWell(
        key: const ValueKey('tutor-ai-info'),
        borderRadius: BorderRadius.circular(999),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: LqColors.canvas,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            side: BorderSide(color: LqColors.border),
          ),
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Text(
                    'About AI in LingAfriq',
                    style: lqText(18, weight: FontWeight.w800),
                  ),
                ),
                const AiDisclosureBar(),
                const TutorCurriculumNotice(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: LqButton(
                    label: 'Got it',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: Container(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          alignment: Alignment.center,
          margin: const EdgeInsetsDirectional.only(end: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: LqColors.muted,
              ),
              const SizedBox(width: 4),
              Text(
                'AI',
                style: lqText(13, weight: FontWeight.w800, color: LqColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

