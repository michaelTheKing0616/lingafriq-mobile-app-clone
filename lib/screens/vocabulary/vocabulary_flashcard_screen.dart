import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/models/vocabulary_progress_model.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

String _wordMeaningForLabel(WordMastery word) {
  if (word.metadata != null && word.metadata!['meaning'] != null) {
    return word.metadata!['meaning'] as String;
  }
  if (word.metadata != null && word.metadata!['translation'] != null) {
    return word.metadata!['translation'] as String;
  }
  return 'Meaning not available';
}

/// Visual Flashcard Screen for Vocabulary
/// Interactive flashcards with swipe gestures, animations, and progress tracking
class VocabularyFlashcardScreen extends HookConsumerWidget {
  final String language;
  final String languageName;
  final String? category;

  const VocabularyFlashcardScreen({
    super.key,
    required this.language,
    required this.languageName,
    this.category,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocabStore = VocabularyStore();
    final words = useState<List<WordMastery>>([]);
    final currentIndex = useState(0);
    final isFlipped = useState(false);
    final showAnswer = useState(false);
    final isLoading = useState(true);
    final loadError = useState<String?>(null);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Load words
    useEffect(() {
      _loadWords(vocabStore, words, isLoading, loadError);
      return null;
    }, []);

    if (isLoading.value) {
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Flashcards', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
          leading: IconButton(
            icon: const Icon(PanAfricanIcons.back),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
        body: const Center(child: CircularProgressIndicator(color: ModernGriotColors.primary)),
      );
    }

    if (loadError.value != null) {
      final l10n = l10nOf(context);
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Flashcards', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LingErrorState(
              whatHappened: l10n.revRvLearnReviewFailWhat,
              why: l10n.revRvLearnReviewFailWhy,
              whatToDo: l10n.revRvLearnReviewFailNext,
              actionLabel: l10n.tryAgain,
              onAction: () => _loadWords(vocabStore, words, isLoading, loadError),
            ),
          ),
        ),
      );
    }

    if (words.value.isEmpty) {
      final l10n = l10nOf(context);
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Flashcards', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
          leading: IconButton(
            icon: const Icon(PanAfricanIcons.back),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LingEmptyState(
              title: l10n.revRvLearnVocabEmptyWhat,
              whatHappened: l10n.revRvLearnVocabEmptyWhat,
              why: l10n.revRvLearnVocabEmptyWhy,
              whatToDo: l10n.revRvLearnVocabEmptyNext,
              actionLabel: l10n.tryAgain,
              onAction: () => _loadWords(vocabStore, words, isLoading, loadError),
            ),
          ),
        ),
      );
    }

    final currentWord = words.value[currentIndex.value];
    final progress = (currentIndex.value + 1) / words.value.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Flashcards', style: PanAfricanTypography.titleLarge(context)),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(PanAfricanIcons.back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () async {
                HapticFeedback.lightImpact();
                await _showCategoryFilter(context, vocabStore, words, isLoading);
              },
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    PanAfricanColors.surfaceLight,
                    PanAfricanColors.surfaceContainerLight,
                  ],
                ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress Bar
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${currentIndex.value + 1} / ${words.value.length}',
                          style: PanAfricanTypography.bodyMedium(context),
                        ),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: PanAfricanTypography.bodyMedium(context),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.xs),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: PanAfricanColors.neutralLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(ModernGriotColors.primary),
                      minHeight: 4.h,
                    ),
                  ],
                ),
              ),

              // Flashcard
              Expanded(
                child: Semantics(
                  label: showAnswer.value ? '${currentWord.word}: ${_wordMeaningForLabel(currentWord)}. Tap to flip back.' : '${currentWord.word}. Tap to flip and see translation.',
                  button: true,
                  child: GestureDetector(
                    onTap: () {
                      isFlipped.value = !isFlipped.value;
                      showAnswer.value = !showAnswer.value;
                      HapticFeedback.lightImpact();
                    },
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: _Flashcard(
                          key: ValueKey('${currentWord.word}_${currentWord.language}'),
                          word: currentWord,
                          isFlipped: isFlipped.value,
                          showAnswer: showAnswer.value,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Action Buttons
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Incorrect
                    _ActionButton(
                      icon: Icons.close,
                      label: 'Incorrect',
                      color: context.panError,
                      onPressed: () {
                        _handleAnswer(vocabStore, currentWord, false);
                        _nextCard(currentIndex, words.value.length, isFlipped, showAnswer);
                      },
                    ),
                    // Flip
                    _ActionButton(
                      icon: Icons.flip,
                      label: 'Flip',
                      color: ModernGriotColors.primary,
                      onPressed: () {
                        isFlipped.value = !isFlipped.value;
                        showAnswer.value = !showAnswer.value;
                        HapticFeedback.mediumImpact();
                      },
                    ),
                    // Correct
                    _ActionButton(
                      icon: Icons.check,
                      label: 'Correct',
                      color: context.panSuccess,
                      onPressed: () {
                        _handleAnswer(vocabStore, currentWord, true);
                        _nextCard(currentIndex, words.value.length, isFlipped, showAnswer);
                      },
                    ),
                  ],
                ),
              ),

              // Navigation
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: currentIndex.value > 0
                          ? () {
                              HapticFeedback.lightImpact();
                              currentIndex.value--;
                              isFlipped.value = false;
                              showAnswer.value = false;
                            }
                          : null,
                    ),
                    SizedBox(width: PanAfricanSpacing.lg),
                    Text(
                      'Swipe or tap to flip',
                      style: PanAfricanTypography.bodySmall(context),
                    ),
                    SizedBox(width: PanAfricanSpacing.lg),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      onPressed: currentIndex.value < words.value.length - 1
                          ? () {
                              HapticFeedback.lightImpact();
                              currentIndex.value++;
                              isFlipped.value = false;
                              showAnswer.value = false;
                            }
                          : null,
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

  WordMastery _masteryFromLocal(LocalVocabulary item) {
    return WordMastery(
      word: item.word,
      language: item.language,
      timesSeen: item.totalReviews,
      timesCorrect: item.correctReviews,
      masteryLevel: item.isMastered ? 1.0 : (item.repetitions / 5).clamp(0.0, 1.0),
      lastSeen: item.lastReviewedAt,
      nextReview: item.nextReviewDate,
      intervalDays: item.interval,
      easeFactor: item.easeFactor,
      category: storedVocabularyProgressCategory(item.category),
      metadata: <String, dynamic>{
        'id': item.id,
        'meaning': item.translation,
        'translation': item.translation,
        if (item.exampleSentence != null) 'example': item.exampleSentence,
        if (item.pronunciation != null) 'pronunciation': item.pronunciation,
      },
    );
  }

  Future<void> _loadWords(
    VocabularyStore store,
    ValueNotifier<List<WordMastery>> words,
    ValueNotifier<bool> isLoading,
    ValueNotifier<String?> loadError,
  ) async {
    isLoading.value = true;
    loadError.value = null;
    try {
      await LocalDatabaseService().init();
      final allWords = store
          .getVocabularyByLanguage(language)
          .map(_masteryFromLocal)
          .toList();
      words.value = category != null
          ? allWords.where((w) => w.category == category).toList()
          : allWords;
    } catch (e) {
      StructuredLogger().error('Error loading vocabulary words', error: e, context: {'language': language, 'category': category});
      loadError.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _showCategoryFilter(
    BuildContext context,
    VocabularyStore store,
    ValueNotifier<List<WordMastery>> words,
    ValueNotifier<bool> isLoading,
  ) async {
    try {
      await LocalDatabaseService().init();
      final allWords = store
          .getVocabularyByLanguage(language)
          .map(_masteryFromLocal)
          .toList();
      final categories = allWords
          .map((w) => storedVocabularyProgressCategory(w.category))
          .whereType<String>()
          .toSet()
          .toList()
        ..sort();
      
      if (!context.mounted) return;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final selectedCategory = await showModalBottomSheet<String?>(
        context: context,
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: PanAfricanRadius.xlBR.topLeft),
        ),
        builder: (context) => Container(
          padding: EdgeInsets.all(PanAfricanSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: PanAfricanSpacing.md),
                decoration: BoxDecoration(
                  color: PanAfricanColors.neutralMedium,
                  borderRadius: PanAfricanRadius.roundBR,
                ),
              ),
              Text(
                'Filter by Category',
                style: PanAfricanTypography.titleLarge(context),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              ListTile(
                title: Text('All Categories', style: PanAfricanTypography.bodyLarge(context)),
                leading: const Icon(Icons.all_inclusive, color: ModernGriotColors.primary),
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context, null);
                },
              ),
              const Divider(),
              ...categories.map((cat) => ListTile(
                title: Text(cat, style: PanAfricanTypography.bodyLarge(context)),
                leading: const Icon(Icons.category, color: ModernGriotColors.primary),
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context, cat);
                },
              )),
              SizedBox(height: PanAfricanSpacing.md),
            ],
          ),
        ),
      );
      
      if (selectedCategory != null || category != null) {
        // Reload words with new category filter
        isLoading.value = true;
        words.value = selectedCategory == null
            ? allWords
            : allWords.where((w) => w.category == selectedCategory).toList();
        isLoading.value = false;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading categories: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleAnswer(
    VocabularyStore store,
    WordMastery word,
    bool isCorrect,
  ) async {
    try {
      final String id = (word.metadata?['id'] ?? '').toString();
      if (id.isEmpty) {
        throw StateError('Review card has no vocabulary id');
      }
      await store.reviewWord(id, isCorrect ? 5 : 0);
      HapticFeedback.mediumImpact();
    } catch (e) {
      StructuredLogger().error('Error recording vocabulary review', error: e, context: {'word': word.word, 'language': word.language, 'isCorrect': isCorrect});
    }
  }

  void _nextCard(
    ValueNotifier<int> currentIndex,
    int totalWords,
    ValueNotifier<bool> isFlipped,
    ValueNotifier<bool> showAnswer,
  ) {
    if (currentIndex.value < totalWords - 1) {
      currentIndex.value++;
      isFlipped.value = false;
      showAnswer.value = false;
    } else {
      // Completed all cards
      // Could show completion screen
    }
  }
}

class _Flashcard extends StatelessWidget {
  final WordMastery word;
  final bool isFlipped;
  final bool showAnswer;
  final bool isDark;

  const _Flashcard({
    super.key,
    required this.word,
    required this.isFlipped,
    required this.showAnswer,
    required this.isDark,
  });

  String _getWordMeaning(WordMastery word) {
    // Try to get meaning from metadata
    if (word.metadata != null && word.metadata!['meaning'] != null) {
      return word.metadata!['meaning'] as String;
    }
    if (word.metadata != null && word.metadata!['translation'] != null) {
      return word.metadata!['translation'] as String;
    }
    return 'Meaning not available';
  }

  String? _getWordExample(WordMastery word) {
    // Try to get example from metadata
    if (word.metadata != null && word.metadata!['example'] != null) {
      return word.metadata!['example'] as String;
    }
    return null;
  }

  String? _getWordPronunciation(WordMastery word) {
    // Try to get pronunciation from metadata
    if (word.metadata != null && word.metadata!['pronunciation'] != null) {
      return word.metadata!['pronunciation'] as String;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          borderRadius: PanAfricanRadius.xlBR,
          boxShadow: PanAfricanShadows.md,
        ),
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Category Badge
              if (storedVocabularyProgressCategory(word.category) != null)
                Chip(
                  label: Text(storedVocabularyProgressCategory(word.category)!),
                  backgroundColor: ModernGriotColors.primary.withValues(alpha: 0.1),
                  labelStyle: PanAfricanTypography.labelSmall(context).copyWith(
                    color: ModernGriotColors.primary,
                  ),
                ),
              SizedBox(height: PanAfricanSpacing.lg),

              // Word or Translation
              if (!showAnswer) ...[
                // Show word
                Text(
                  word.word,
                  style: PanAfricanTypography.displayMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: ModernGriotColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Text(
                  'Tap to reveal translation',
                  style: PanAfricanTypography.bodySmall(context),
                ),
              ] else ...[
                // Show meaning/translation from metadata or service
                Text(
                  _getWordMeaning(word),
                  style: PanAfricanTypography.displaySmall(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.panSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_getWordExample(word) != null) ...[
                  SizedBox(height: PanAfricanSpacing.lg),
                  const Divider(),
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    _getWordExample(word)!,
                    textAlign: TextAlign.center,
                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (_getWordPronunciation(word) != null) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    _getWordPronunciation(word)!,
                    style: PanAfricanTypography.bodySmall(context),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],

              SizedBox(height: PanAfricanSpacing.xl),

              // Mastery Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ...List.generate(5, (index) {
                    final filled = (word.masteryLevel * 5).round() > index;
                    return Icon(
                      filled ? Icons.star : Icons.star_border,
                      color: PanAfricanColors.accent,
                      size: 20.sp,
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.9, 0.9));
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: IconButton(
            icon: Icon(icon, color: color),
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: PanAfricanSpacing.xs),
        Text(
          label,
          style: PanAfricanTypography.labelSmall(context),
        ),
      ],
    );
  }
}

