import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/offline/local_vocabulary.dart';
import '../../services/offline/local_database_service.dart';
import '../../services/offline/vocabulary_store.dart';
import '../../utils/pan_african_design_system.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/media/media_clip_player_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class FlashcardReviewScreen extends ConsumerStatefulWidget {
  final List<LocalVocabulary> words;
  final String language;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final bool loadDueFromStore;
  final List<LocalVocabulary> Function(String language)? dueWordsResolver;

  const FlashcardReviewScreen({
    super.key,
    required this.words,
    required this.language,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.loadDueFromStore = false,
    this.dueWordsResolver,
  });

  @override
  ConsumerState<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends ConsumerState<FlashcardReviewScreen> {
  late final VocabularyStore _vocabStore;
  late List<LocalVocabulary> _words;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _correctCount = 0;
  int _incorrectCount = 0;
  bool _loading = false;
  bool _offline = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _vocabStore = widget.vocabularyStore ?? VocabularyStore();
    _words = List<LocalVocabulary>.from(widget.words);
    if (widget.loadDueFromStore) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDue());
    }
  }

  Future<void> _loadDue() async {
    setState(() {
      _loading = true;
      _error = null;
      _offline = false;
    });
    try {
      final resolver = widget.dueWordsResolver;
      if (resolver == null) {
        final ensure = widget.ensureLocalStore;
        if (ensure != null) {
          await ensure();
        } else {
          await LocalDatabaseService().init();
        }
      }
      final due = resolver != null
          ? resolver(widget.language)
          : _vocabStore.getWordsDueForReview(widget.language);
      if (!mounted) return;
      setState(() {
        _words = due;
        _currentIndex = 0;
        _isFlipped = false;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_words.isNotEmpty) {
          _offline = true;
        } else {
          _error = e.toString();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = l10nOf(context);

    if (_loading) {
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Review Due Words', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        ),
        body: Center(
          child: Semantics(
            label: l10n.loading,
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Review Due Words', style: PanAfricanTypography.titleLarge(context)),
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
              onAction: _loadDue,
            ),
          ),
        ),
      );
    }

    if (_offline && _words.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Review Due Words', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LingOfflineState(
              whatHappened: l10n.homeOfflineTitle,
              why: l10n.revRvLearnReviewOfflineWhy,
              whatToDo: l10n.hubLearnOfflineNext,
              queuedActions: 0,
              actionLabel: l10n.tryAgain,
              onAction: _loadDue,
            ),
          ),
        ),
      );
    }
    
    if (_words.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        appBar: AppBar(
          title: Text('Review Due Words', style: PanAfricanTypography.titleLarge(context)),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LingEmptyState(
              title: l10n.revRvLearnReviewEmptyWhat,
              whatHappened: l10n.revRvLearnReviewEmptyWhat,
              why: l10n.revRvLearnReviewEmptyWhy,
              whatToDo: l10n.revRvLearnReviewEmptyNext,
              actionLabel: l10n.tryAgain,
              onAction: _loadDue,
            ),
          ),
        ),
      );
    }

    final currentWord = _words[_currentIndex];
    final progress = (_currentIndex + 1) / _words.length;

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text('Review Due Words', style: PanAfricanTypography.titleLarge(context)),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        leading: IconButton(
          icon: const Icon(PanAfricanIcons.back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Column(
        children: [
          // Progress bar
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${_currentIndex + 1} / ${_words.length}',
                        style: PanAfricanTypography.bodyMedium(context),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        'Correct: $_correctCount | Incorrect: $_incorrectCount',
                        style: PanAfricanTypography.bodySmall(context),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(ModernGriotColors.primary),
                  ),
                ),
              ],
            ),
          ),
          
          // Flashcard
          Expanded(
            child: Center(
              child: Semantics(
                label: _isFlipped ? '${currentWord.word}: ${currentWord.translation}. Tap to flip back.' : '${currentWord.word}. Tap to reveal translation.',
                button: true,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _isFlipped = !_isFlipped);
                  },
                  child: Container(
                  margin: EdgeInsets.all(PanAfricanSpacing.lg),
                  width: double.infinity,
                  height: 300.h,
                  decoration: BoxDecoration(
                    color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                    borderRadius: BorderRadius.circular(PanAfricanRadius.xl),
                    boxShadow: PanAfricanShadows.lg,
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(PanAfricanSpacing.xl),
                      child: _isFlipped
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  currentWord.translation,
                                  style: PanAfricanTypography.headlineMedium(context),
                                  textAlign: TextAlign.center,
                                ),
                                if (currentWord.pronunciation != null) ...[
                                  SizedBox(height: PanAfricanSpacing.md),
                                  Text(
                                    currentWord.pronunciation!,
                                    style: PanAfricanTypography.bodyLarge(context).copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: PanAfricanColors.textSecondaryLight,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                if (currentWord.exampleSentence != null) ...[
                                  SizedBox(height: PanAfricanSpacing.lg),
                                  Text(
                                    currentWord.exampleSentence!,
                                    style: PanAfricanTypography.bodyMedium(context),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                if (currentWord.sourceMediaId != null &&
                                    currentWord.sourceMediaId!.isNotEmpty) ...[
                                  SizedBox(height: PanAfricanSpacing.md),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => MediaClipPlayerScreen(
                                            mediaId: currentWord.sourceMediaId!,
                                            title: currentWord.word,
                                            startMs: currentWord.sourceStartMs,
                                            endMs: currentWord.sourceEndMs,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.play_circle_rounded),
                                    label: const Text('Play source clip'),
                                  ),
                                ],
                                SizedBox(height: PanAfricanSpacing.md),
                                Text(
                                  'Tap to see word',
                                  style: PanAfricanTypography.bodySmall(context).copyWith(
                                    color: PanAfricanColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  currentWord.word,
                                  style: PanAfricanTypography.headlineLarge(context),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: PanAfricanSpacing.md),
                                Text(
                                  'Tap to reveal translation',
                                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                                    color: PanAfricanColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              ),
            ),
          ),
          
          // Rating buttons
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            decoration: BoxDecoration(
              color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: _isFlipped
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildRatingButton(
                        context,
                        'Again',
                        0,
                        Colors.red,
                        isDark,
                      ),
                      _buildRatingButton(
                        context,
                        'Hard',
                        1,
                        Colors.orange,
                        isDark,
                      ),
                      _buildRatingButton(
                        context,
                        'Good',
                        3,
                        ModernGriotColors.primary,
                        isDark,
                      ),
                      _buildRatingButton(
                        context,
                        'Easy',
                        5,
                        Colors.green,
                        isDark,
                      ),
                    ],
                  )
                : Center(
                    child: Text(
                      'Tap the card to reveal the answer',
                      style: PanAfricanTypography.bodyMedium(context).copyWith(
                        color: PanAfricanColors.textSecondaryLight,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingButton(
    BuildContext context,
    String label,
    int quality,
    Color color,
    bool isDark,
  ) {
    return Semantics(
      label: 'Rate as $label and go to next card',
      button: true,
      child: ElevatedButton(
        onPressed: () async {
        HapticFeedback.mediumImpact();
        final currentWord = _words[_currentIndex];
        final NavigatorState navigator = Navigator.of(context);
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        final Color successColor = context.panSuccess;
        
        try {
          await _vocabStore.reviewWord(currentWord.id, quality);
          
          if (quality >= 3) {
            setState(() => _correctCount++);
          } else {
            setState(() => _incorrectCount++);
          }
          
          if (_currentIndex < _words.length - 1) {
            setState(() {
              _currentIndex++;
              _isFlipped = false;
            });
          } else {
            if (!mounted) return;
            navigator.pop();
            messenger.showSnackBar(
              SnackBar(
                content: Text('Review complete! Correct: $_correctCount, Incorrect: $_incorrectCount'),
                backgroundColor: successColor,
              ),
            );
          }
        } catch (e) {
          if (!mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text('Error reviewing word: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.2),
        foregroundColor: color,
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PanAfricanRadius.md),
        ),
      ),
      child: Text(
        label,
        style: PanAfricanTypography.labelMedium(context).copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    );
  }
}
