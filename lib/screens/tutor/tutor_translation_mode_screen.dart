import 'package:flutter/material.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart'
    show groqChatProvider, PolieMode;
import 'package:lingafriq/services/hybrid_polie/hybrid_polie_orchestrator.dart';
import 'package:lingafriq/services/telemetry_service.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart'
    show AppLanguage, DynamicLocalizationService;
import 'package:lingafriq/services/vocabulary/vocabulary_service.dart';
import 'package:lingafriq/screens/tutor/tutor_ai_honesty.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/// Stored tutor translation language. Missing, blank, or unknown stays unlabeled.
/// Does not invent English, Yoruba, or `yo`.
AppLanguage? storedTutorTranslationLanguage(String? raw) {
  return DynamicLocalizationService.languageFromStoredValue(
    honestLearnerLanguage(raw),
  );
}

/// Unlabeled pill text when no language is stored or chosen.
String tutorTranslationLanguagePillLabel(AppLanguage? language) {
  return language?.name ?? '';
}

/// Translation Mode — Afro-futurist UI. Dual language pills, glass canvas, Adaptive/Literal tabs.
class TutorTranslationModeScreen extends HookConsumerWidget {
  const TutorTranslationModeScreen({
    super.key,
    this.sourceLanguage,
    this.targetLanguage,
    this.loadStoredLanguage,
  });

  /// Stored source language. Missing or blank stays unlabeled.
  final String? sourceLanguage;

  /// Stored target language. Missing or blank may use the stored learner language.
  final String? targetLanguage;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadStoredLanguage;

  static String _displayName(AppLanguage? lang) =>
      tutorTranslationLanguagePillLabel(lang);
  static String? _regionTag(AppLanguage? lang) =>
      lang == null ? null : SupportedLanguages.getCountry(lang.code);

  static String _sttLocaleFor(String code) {
    const map = {
      'en': 'en-US',
      'yo': 'yo-NG',
      'ha': 'ha-NG',
      'ig': 'ig-NG',
      'sw': 'sw-KE',
      'zu': 'zu-ZA',
      'xh': 'xh-ZA',
      'am': 'am-ET',
      'af': 'af-ZA',
      'so': 'so-SO',
      'wo': 'wo-SN',
      'tw': 'tw-GH',
      'pcm': 'en-NG',
      'fr': 'fr-FR',
      'es': 'es-ES',
      'pt': 'pt-BR',
      'ar': 'ar-SA',
      'de': 'de-DE',
      'ti': 'ti-ET',
      'sn': 'sn-ZW',
      'ln': 'ln-CD',
      'rw': 'rw-RW',
      'st': 'st-ZA',
      'tn': 'tn-ZA',
      'mg': 'mg-MG',
    };
    return map[code.toLowerCase()] ?? code;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textController = useTextEditingController();
    final sourceLanguageState = useState<AppLanguage?>(
      storedTutorTranslationLanguage(sourceLanguage),
    );
    final targetLanguageState = useState<AppLanguage?>(
      storedTutorTranslationLanguage(targetLanguage),
    );
    final languageLoadFailed = useState(false);
    final languageLoading = useState(
      honestLearnerLanguage(targetLanguage) == null,
    );
    final languageReloadToken = useState(0);
    final translationType = useState<String>('adaptive');
    final isLoading = useState(false);
    final translationResult = useState<Map<String, dynamic>?>(null);
    final availableLanguages = AppLanguage.values;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isListening = useState(false);
    final resultViewMode = useState<String>('stacked');
    final speech = useMemoized(() => stt.SpeechToText(), []);

    useEffect(() {
      final String? explicitTarget = honestLearnerLanguage(targetLanguage);
      if (explicitTarget != null) {
        targetLanguageState.value = storedTutorTranslationLanguage(
          explicitTarget,
        );
        languageLoading.value = false;
        languageLoadFailed.value = false;
        return null;
      }

      var cancelled = false;
      languageLoading.value = true;
      languageLoadFailed.value = false;
      () async {
        try {
          final Future<String?> Function() loader =
              loadStoredLanguage ?? resolveNamedRouteStoredLearnerLanguage;
          final AppLanguage? stored = storedTutorTranslationLanguage(
            await loader(),
          );
          if (cancelled) return;
          targetLanguageState.value = stored;
          languageLoading.value = false;
          languageLoadFailed.value = false;
        } catch (_) {
          if (cancelled) return;
          targetLanguageState.value = null;
          languageLoading.value = false;
          languageLoadFailed.value = true;
        }
      }();
      return () {
        cancelled = true;
      };
    }, [targetLanguage, loadStoredLanguage, languageReloadToken.value]);

    Future<void> translate() async {
      final AppLanguage? source = sourceLanguageState.value;
      final AppLanguage? target = targetLanguageState.value;
      if (source == null || target == null) {
        return;
      }
      if (textController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter text to translate')),
        );
        return;
      }
      isLoading.value = true;
      try {
        final groqProvider = ref.read(groqChatProvider.notifier);
        final orchestrator = HybridPolieOrchestrator();
        final response = await orchestrator.orchestrate(
          userMessage: textController.text,
          mode: PolieMode.translation,
          targetLanguage: target.name,
          sourceLanguage: source.name,
          groqProvider: groqProvider,
          onTelemetry: (hybridResponse, {required elapsedMs}) async {
            await ref
                .read(telemetryServiceProvider)
                .trackHybridPolieResponse(
                  mode: PolieMode.translation.name,
                  language: target.name,
                  modelUsed: hybridResponse.model,
                  responseTimeMs: elapsedMs,
                  confidence: hybridResponse.confidence,
                  diacriticsCorrected: hybridResponse.diacriticsCorrected,
                  needsNativeReview: hybridResponse.needsNativeReview,
                );
          },
        );

        if (response.model != 'fallback' && response.output.trim().isNotEmpty) {
          translationResult.value = {
            'translation': response.output,
            'confidence': response.confidence,
            'model': response.model,
            'diacriticsCorrected': response.diacriticsCorrected,
            'metadata': response.metadata,
          };
          return;
        }

        throw Exception(
          'No reply came back. The tutor cannot answer right now. Try again later. Polie did not speak for you.',
        );
      } catch (e) {
        if (context.mounted) ErrorHandler.showError(context, e);
        translationResult.value = null;
      } finally {
        isLoading.value = false;
      }
    }

    void swapLanguages() {
      HapticFeedback.lightImpact();
      final AppLanguage? from = sourceLanguageState.value;
      sourceLanguageState.value = targetLanguageState.value;
      targetLanguageState.value = from;
    }

    Future<void> toggleVoiceInput() async {
      if (isListening.value) {
        await speech.stop();
        isListening.value = false;
        return;
      }
      final AppLanguage? source = sourceLanguageState.value;
      if (source == null) {
        return;
      }
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission is needed for voice input'),
            ),
          );
        }
        return;
      }
      final available = await speech.initialize(
        onStatus: (s) => isListening.value = s == 'listening',
        onError: (_) => isListening.value = false,
      );
      if (!available) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Speech recognition is not available on this device',
              ),
            ),
          );
        }
        return;
      }
      HapticFeedback.lightImpact();
      await speech.listen(
        onResult: (result) {
          final words = result.recognizedWords;
          if (words.isNotEmpty) {
            final current = textController.text;
            final newText = current.isEmpty ? words : '$current $words';
            textController.text = newText;
            textController.selection = TextSelection.collapsed(
              offset: newText.length,
            );
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: _sttLocaleFor(source.code),
      );
      isListening.value = true;
    }

    if (languageLoadFailed.value) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'The stored language could not be loaded.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () {
                    languageReloadToken.value = languageReloadToken.value + 1;
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (languageLoading.value) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool languagesReady =
        sourceLanguageState.value != null && targetLanguageState.value != null;

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Translating...',
      child: Scaffold(
        body: AiDisclosed(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  PolieColors.primary,
                  PolieColors.primaryDark,
                  PolieColors.obsidian,
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(PolieSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const TutorCurriculumNotice(),
                    _buildTranslationTypeToggle(
                      context,
                      translationType.value,
                      (type) {
                        HapticFeedback.selectionClick();
                        translationType.value = type;
                      },
                      isDark,
                    ),
                    SizedBox(height: PolieSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: PolieLanguagePill(
                            label: _displayName(sourceLanguageState.value),
                            regionTag: _regionTag(sourceLanguageState.value),
                            isSelected: sourceLanguageState.value != null,
                            accentColor: sourceLanguageState.value == null
                                ? null
                                : polieAccentForLanguage(
                                    sourceLanguageState.value!.name,
                                  ),
                            onTap: () => _showLanguagePicker(
                              context,
                              availableLanguages,
                              sourceLanguageState.value,
                              (lang) => sourceLanguageState.value = lang,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: swapLanguages,
                          icon: const Icon(
                            Icons.swap_horiz_rounded,
                            color: PolieColors.royalAmethyst,
                          ),
                          tooltip: 'Swap languages',
                        ),
                        Expanded(
                          child: PolieLanguagePill(
                            label: _displayName(targetLanguageState.value),
                            regionTag: _regionTag(targetLanguageState.value),
                            isSelected: targetLanguageState.value != null,
                            accentColor: targetLanguageState.value == null
                                ? null
                                : polieAccentForLanguage(
                                    SupportedLanguages.getKeyFromCode(
                                          targetLanguageState.value!.code,
                                        ) ??
                                        targetLanguageState.value!.name
                                            .toLowerCase(),
                                  ),
                            onTap: () => _showLanguagePicker(
                              context,
                              availableLanguages,
                              targetLanguageState.value,
                              (lang) => targetLanguageState.value = lang,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PolieSpacing.lg),
                    PolieGlassCard(
                      padding: EdgeInsets.all(PolieSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Semantics(
                                  label: 'Text to translate',
                                  textField: true,
                                  child: TextField(
                                    controller: textController,
                                    maxLines: 5,
                                    decoration: InputDecoration(
                                      hintText: 'Type or use voice input...',
                                      hintStyle: PolieTypography.body(context)
                                          .copyWith(
                                            color: PolieColors.textSecondary,
                                          ),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    style: PolieTypography.body(context),
                                  ),
                                ),
                              ),
                              Semantics(
                                label: isListening.value
                                    ? 'Stop voice input'
                                    : 'Start voice input',
                                button: true,
                                child: IconButton(
                                  onPressed: sourceLanguageState.value == null
                                      ? null
                                      : () => toggleVoiceInput(),
                                  icon: Icon(
                                    isListening.value
                                        ? Icons.mic_rounded
                                        : Icons.mic_none_rounded,
                                    color: isListening.value
                                        ? PolieColors.error
                                        : PolieColors.electricTeal,
                                    size: 28,
                                  ),
                                  tooltip: isListening.value
                                      ? 'Stop listening'
                                      : 'Voice input',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: PolieSpacing.lg),
                    Center(
                      child: Semantics(
                        label: 'Translate',
                        button: true,
                        child: PoliePrimaryButton(
                          label: 'Translate',
                          loading: isLoading.value,
                          enabled: languagesReady && !isLoading.value,
                          icon: Icons.translate_rounded,
                          onPressed: languagesReady ? translate : null,
                        ),
                      ),
                    ),
                    if (translationResult.value != null) ...[
                      SizedBox(height: PolieSpacing.xl),
                      _buildResultViewToggle(context, resultViewMode.value, (
                        mode,
                      ) {
                        HapticFeedback.selectionClick();
                        resultViewMode.value = mode;
                      }),
                      SizedBox(height: PolieSpacing.sm),
                      _buildTranslationResult(
                            context,
                            ref,
                            textController.text.trim(),
                            targetLanguageState.value,
                            translationResult.value!,
                            isDark,
                            resultViewMode.value,
                          )
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: 0.1, end: 0),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTranslationTypeToggle(
    BuildContext context,
    String currentType,
    void Function(String) onChanged,
    bool isDark,
  ) {
    return PolieGlassCard(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: _PolieToggleChip(
              label: 'Adaptive',
              isSelected: currentType == 'adaptive',
              onTap: () => onChanged('adaptive'),
            ),
          ),
          Expanded(
            child: _PolieToggleChip(
              label: 'Literal',
              isSelected: currentType == 'literal',
              onTap: () => onChanged('literal'),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(
    BuildContext context,
    List<AppLanguage> languages,
    AppLanguage? current,
    void Function(AppLanguage) onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(ctx).brightness == Brightness.dark
              ? PolieColors.surfaceContainer
              : Theme.of(ctx).colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(PolieRadius.xl),
          ),
        ),
        padding: EdgeInsets.symmetric(vertical: PolieSpacing.lg),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select language', style: PolieTypography.h2(ctx)),
              SizedBox(height: PolieSpacing.md),
              ...languages.map((lang) {
                final isSelected = lang == current;
                return ListTile(
                  title: Text(
                    lang.name,
                    style: PolieTypography.body(ctx).copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected ? PolieColors.royalAmethyst : null,
                    ),
                  ),
                  subtitle: SupportedLanguages.getCountry(lang.code) != null
                      ? Text(
                          SupportedLanguages.getCountry(lang.code)!,
                          style: PolieTypography.bodySmall(ctx),
                        )
                      : null,
                  onTap: () {
                    onSelected(lang);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultViewToggle(
    BuildContext context,
    String currentMode,
    void Function(String) onChanged,
  ) {
    return PolieGlassCard(
      padding: EdgeInsets.symmetric(vertical: PolieSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: _PolieToggleChip(
              label: 'Stacked',
              isSelected: currentMode == 'stacked',
              onTap: () => onChanged('stacked'),
            ),
          ),
          Expanded(
            child: _PolieToggleChip(
              label: 'Side by side',
              isSelected: currentMode == 'sideBySide',
              onTap: () => onChanged('sideBySide'),
            ),
          ),
        ],
      ),
    );
  }

  static List<Map<String, String>> _getPhraseBreakdowns(
    Map<String, dynamic> result,
  ) {
    final meta = result['metadata'];
    if (meta is! Map) return [];
    final list = meta['phraseBreakdowns'];
    if (list is! List || list.isEmpty) return [];
    return list
        .map(
          (e) => e is Map
              ? Map<String, String>.from(
                  e.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')),
                )
              : null,
        )
        .whereType<Map<String, String>>()
        .toList();
  }

  Widget _buildTranslationResult(
    BuildContext context,
    WidgetRef ref,
    String sourceText,
    AppLanguage? targetLang,
    Map<String, dynamic> result,
    bool isDark,
    String viewMode,
  ) {
    final translatedText =
        result['translation'] ?? result['adaptiveTranslation'] ?? '';
    final isSideBySide = viewMode == 'sideBySide';
    return PolieGlassCard(
      hasGlow: true,
      glowColor: PolieColors.electricTeal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Translation', style: PolieTypography.h2(context)),
          SizedBox(height: PolieSpacing.md),
          if (isSideBySide && sourceText.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Source', style: PolieTypography.label(context)),
                      SizedBox(height: PolieSpacing.xs),
                      Text(sourceText, style: PolieTypography.body(context)),
                    ],
                  ),
                ),
                SizedBox(width: PolieSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Translation',
                        style: PolieTypography.label(context),
                      ),
                      SizedBox(height: PolieSpacing.xs),
                      Text(
                        translatedText,
                        style: PolieTypography.body(context),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            if (!isSideBySide)
              Text(translatedText, style: PolieTypography.body(context)),
          ],
          if (_getPhraseBreakdowns(result).isNotEmpty) ...[
            SizedBox(height: PolieSpacing.lg),
            Divider(color: PolieColors.textSecondary.withValues(alpha: 0.3)),
            SizedBox(height: PolieSpacing.sm),
            Text(
              'Tap a phrase for breakdown',
              style: PolieTypography.label(context),
            ),
            SizedBox(height: PolieSpacing.xs),
            _TapToHighlightPhraseBreakdown(
              phrases: _getPhraseBreakdowns(result),
            ),
          ],
          if (result['grammarNotes'] != null) ...[
            SizedBox(height: PolieSpacing.lg),
            Divider(color: PolieColors.textSecondary.withValues(alpha: 0.3)),
            SizedBox(height: PolieSpacing.md),
            Text('Grammar notes', style: PolieTypography.label(context)),
            SizedBox(height: PolieSpacing.sm),
            Text(
              result['grammarNotes'],
              style: PolieTypography.bodySmall(context),
            ),
          ],
          if (result['examples'] != null &&
              (result['examples'] as List).isNotEmpty) ...[
            SizedBox(height: PolieSpacing.lg),
            Divider(color: PolieColors.textSecondary.withValues(alpha: 0.3)),
            SizedBox(height: PolieSpacing.md),
            Text('Examples', style: PolieTypography.label(context)),
            SizedBox(height: PolieSpacing.sm),
            ...(result['examples'] as List).map(
              (e) => Padding(
                padding: EdgeInsets.only(bottom: PolieSpacing.xs),
                child: Text('• $e', style: PolieTypography.bodySmall(context)),
              ),
            ),
          ],
          if (sourceText.isNotEmpty &&
              translatedText.isNotEmpty &&
              targetLang != null) ...[
            SizedBox(height: PolieSpacing.lg),
            Divider(color: PolieColors.textSecondary.withValues(alpha: 0.3)),
            SizedBox(height: PolieSpacing.sm),
            _SaveToVocabularyButton(
              sourceText: sourceText,
              translatedText: translatedText,
              targetLanguage: targetLang.name,
              vocabularyService: ref.read(vocabularyServiceProvider),
            ),
          ],
        ],
      ),
    );
  }
}

class _SaveToVocabularyButton extends StatefulWidget {
  final String sourceText;
  final String translatedText;
  final String targetLanguage;
  final VocabularyService vocabularyService;

  const _SaveToVocabularyButton({
    required this.sourceText,
    required this.translatedText,
    required this.targetLanguage,
    required this.vocabularyService,
  });

  @override
  State<_SaveToVocabularyButton> createState() =>
      _SaveToVocabularyButtonState();
}

class _SaveToVocabularyButtonState extends State<_SaveToVocabularyButton> {
  bool _saving = false;
  bool _saved = false;

  Future<void> _saveToVocabularyBank() async {
    if (_saved || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.vocabularyService.addWord(
        word: widget.sourceText,
        language: widget.targetLanguage,
        translation: widget.translatedText,
        enrichWithAI: false,
      );
      if (mounted) {
        HapticFeedback.mediumImpact();
        setState(() => _saved = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to Vocabulary Bank')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save to vocabulary')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: PoliePrimaryButton(
        label: _saved ? 'Saved to Vocabulary Bank' : 'Save to Vocabulary Bank',
        icon: _saved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
        loading: _saving,
        enabled: !_saved && !_saving,
        onPressed: _saveToVocabularyBank,
      ),
    );
  }
}

/// Tap-to-highlight phrase breakdown: shows target phrases; tap reveals source + note.
class _TapToHighlightPhraseBreakdown extends StatefulWidget {
  final List<Map<String, String>> phrases;

  const _TapToHighlightPhraseBreakdown({required this.phrases});

  @override
  State<_TapToHighlightPhraseBreakdown> createState() =>
      _TapToHighlightPhraseBreakdownState();
}

class _TapToHighlightPhraseBreakdownState
    extends State<_TapToHighlightPhraseBreakdown> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PolieSpacing.xs,
      runSpacing: PolieSpacing.xs,
      children: [
        for (int i = 0; i < widget.phrases.length; i++) ...[
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedIndex = _selectedIndex == i ? null : i);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: PolieSpacing.sm,
                vertical: PolieSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: _selectedIndex == i
                    ? PolieColors.royalAmethyst.withValues(alpha: 0.25)
                    : PolieColors.surfaceContainer,
                borderRadius: BorderRadius.circular(PolieRadius.sm),
                border: _selectedIndex == i
                    ? Border.all(color: PolieColors.royalAmethyst, width: 1)
                    : null,
              ),
              child: Text(
                widget.phrases[i]['targetPhrase'] ?? '',
                style: PolieTypography.bodySmall(context).copyWith(
                  color: _selectedIndex == i
                      ? PolieColors.electricTealLight
                      : null,
                ),
              ),
            ),
          ),
        ],
        if (_selectedIndex != null &&
            _selectedIndex! < widget.phrases.length) ...[
          SizedBox(width: double.infinity, height: PolieSpacing.sm),
          PolieGlassCard(
            padding: EdgeInsets.all(PolieSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Source: ${widget.phrases[_selectedIndex!]['sourcePhrase'] ?? ''}',
                  style: PolieTypography.bodySmall(context),
                ),
                if ((widget.phrases[_selectedIndex!]['note'] ?? '').isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: PolieSpacing.xs),
                    child: Text(
                      widget.phrases[_selectedIndex!]['note']!,
                      style: PolieTypography.bodySmall(
                        context,
                      ).copyWith(color: PolieColors.goldEmber),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PolieToggleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PolieToggleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PolieRadius.md),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: PolieSpacing.md),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: PolieTypography.label(context).copyWith(
              color: isSelected
                  ? PolieColors.royalAmethyst
                  : PolieColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
