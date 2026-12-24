// Gamified Review Screen
// African-themed, engaging review experience integrated with gamification

import 'package:flutter/material.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/screens/quiz/interactive/interactive_practice.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/offline/local_vocabulary.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/api_provider.dart';
import '../../screens/learn/words_tab.dart';
import '../../services/offline/local_database_service.dart';
import '../../services/offline/vocabulary_store.dart';
import '../../services/review/intelligent_review_service.dart';
import '../../widgets/material3/haptic_button.dart';

/// Honest copy when Review Rush has no stored learner language.
const String kReviewRushLanguageMissing =
    'Choose a learning language to open Review Rush.';
const String kReviewRushLanguageLoadFailed =
    'The learning language could not be loaded.';
const String kReviewRushLanguageRetry = 'Retry';
const String kReviewRushEmpty = 'No stored words for this language.';
const String kReviewRushLoadFailed = 'Review Rush could not load saved words.';

/// Test hook: due or saved words for a stored language.
typedef ReviewRushWordsLoader = List<LocalVocabulary> Function(String language);

/// Test hook: stored learner language without reading device prefs.
typedef ReviewRushStoredLanguageLoader = Future<String?> Function();

class GamifiedReviewScreen extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;
  final VoidCallback? onDecline;

  /// Stored learner language when opened from Learn → Words. Null elsewhere.
  final String? languageCode;

  /// When true, load due/saved words for the stored language instead of the rating prompt.
  final bool wordReview;

  final ReviewRushWordsLoader? reviewWords;
  final ReviewRushStoredLanguageLoader? loadStoredLanguage;
  final Future<void> Function()? ensureLocalStore;

  const GamifiedReviewScreen({
    super.key,
    this.onComplete,
    this.onDecline,
    this.languageCode,
    this.wordReview = false,
    this.reviewWords,
    this.loadStoredLanguage,
    this.ensureLocalStore,
  });

  bool get loadsReviewWords =>
      wordReview || (languageCode != null && languageCode!.trim().isNotEmpty);

  @override
  ConsumerState<GamifiedReviewScreen> createState() =>
      _GamifiedReviewScreenState();
}

class _GamifiedReviewScreenState extends ConsumerState<GamifiedReviewScreen> {
  int? _selectedRating;
  bool _isSubmitting = false;
  String? _selectedReason;
  String? _languageCode;
  bool _languageLoading = true;
  bool _languageLoadFailed = false;
  bool _wordsLoading = false;
  String? _wordsError;
  List<LocalVocabulary> _words = const [];

  final List<Map<String, dynamic>> _ratingReasons = [
    {'emoji': '🌟', 'text': 'Loving the journey!', 'value': 'loving'},
    {'emoji': '📚', 'text': 'Great lessons', 'value': 'lessons'},
    {'emoji': '🎮', 'text': 'Fun games', 'value': 'games'},
    {'emoji': '🤖', 'text': 'Polie is amazing', 'value': 'polie'},
    {'emoji': '🏆', 'text': 'Gamification rocks!', 'value': 'gamification'},
    {'emoji': '🌍', 'text': 'Love African languages', 'value': 'languages'},
  ];

  Future<void> _submitRating(int rating) async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = ref.read(userProvider);
      if (user != null) {
        // Send to backend
        await ref.read(apiProvider.notifier).sendTelemetry([
          {
            'eventType': 'user_rating',
            'userId': user.id,
            'metadata': {
              'rating': rating,
              'reason': _selectedReason,
              'timestamp': DateTime.now().toIso8601String(),
            },
          }
        ]);

        // Award gamification rewards
        if (rating >= 4) {
          // High rating rewards - XP automatically awards ngwenya (5 per XP)
          await ref.read(gamificationProvider.notifier).awardXP('review');

          // Award bonus currency for high ratings
          await ref.read(gamificationProvider.notifier).awardCurrency(
            cowries: 50, // Bonus cowries for review
            ancestralBeads: 5, // Bonus beads
          );
        }

        // Record completion
        await IntelligentReviewService.recordReviewCompleted(rating: rating);

        // Open app store if rating is high
        if (rating >= 4) {
          _openAppStore();
        }
      }

      if (mounted) {
        widget.onComplete?.call();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting review: $e')),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _openAppStore() async {
    // Open app store for review
    final packageName = 'com.lingafriq.app'; // Update with actual package name
    final url = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _handleDecline({String? reason}) async {
    await IntelligentReviewService.recordReviewDeclined(reason: reason);
    widget.onDecline?.call();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  String? _normalizedLanguage(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.toLowerCase();
  }

  @override
  void initState() {
    super.initState();
    if (widget.loadsReviewWords) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapWordReview());
    }
  }

  Future<void> _bootstrapWordReview() async {
    await _resolveReviewLanguage();
    if (!mounted) return;
    if (_languageLoadFailed || _languageCode == null) return;
    await _loadReviewWords();
  }

  Future<void> _resolveReviewLanguage() async {
    final String? override = _normalizedLanguage(widget.languageCode);
    if (override != null) {
      if (!mounted) return;
      setState(() {
        _languageCode = override;
        _languageLoading = false;
        _languageLoadFailed = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _languageLoading = true;
        _languageLoadFailed = false;
        _languageCode = null;
        _words = const [];
        _wordsError = null;
      });
    }

    late final String? resolved;
    try {
      final ReviewRushStoredLanguageLoader loader =
          widget.loadStoredLanguage ?? resolveLearnWordsStoredLanguage;
      final String? stored = _normalizedLanguage(await loader());
      resolved =
          stored ??
          _normalizedLanguage(ref.read(onboardingProvider).selectedLanguage);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _languageCode = null;
        _languageLoading = false;
        _languageLoadFailed = true;
        _wordsLoading = false;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _languageCode = resolved;
      _languageLoading = false;
      _languageLoadFailed = false;
      _wordsLoading = resolved != null;
    });
  }

  Future<void> _retryReviewLanguage() async {
    await _resolveReviewLanguage();
    if (!mounted) return;
    if (_languageLoadFailed || _languageCode == null) return;
    await _loadReviewWords();
  }

  Future<List<LocalVocabulary>> _storedWordsFor(String language) async {
    final ReviewRushWordsLoader? injected = widget.reviewWords;
    if (injected != null) return injected(language);
    final Future<void> Function()? ensure = widget.ensureLocalStore;
    if (ensure != null) {
      await ensure();
    } else {
      await LocalDatabaseService().init();
    }
    final VocabularyStore store = VocabularyStore();
    final List<LocalVocabulary> due = store.getWordsDueForReview(language);
    if (due.isNotEmpty) return due;
    return store.getVocabularyByLanguage(language);
  }

  Future<void> _loadReviewWords() async {
    final String? language = _languageCode;
    if (language == null) return;
    setState(() {
      _wordsLoading = true;
      _wordsError = null;
    });
    try {
      final List<LocalVocabulary> words = await _storedWordsFor(language);
      if (!mounted) return;
      setState(() {
        _words = words
            .where((LocalVocabulary item) => item.word.trim().isNotEmpty)
            .toList();
        _wordsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _wordsError = e.toString();
        _wordsLoading = false;
        _words = const [];
      });
    }
  }

  Widget _reviewStatus({
    required Key key,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Key? actionKey,
  }) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Rush')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, key: key),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: TextButton(
                  key: actionKey,
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWordReview(BuildContext context) {
    if (_languageLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review Rush')),
        body: const Center(
          child: CircularProgressIndicator(
            key: Key('review_rush_language_loading'),
          ),
        ),
      );
    }
    if (_languageLoadFailed) {
      return _reviewStatus(
        key: const Key('review_rush_language_error'),
        message: kReviewRushLanguageLoadFailed,
        actionLabel: kReviewRushLanguageRetry,
        actionKey: const Key('review_rush_language_retry'),
        onAction: _retryReviewLanguage,
      );
    }
    if (_languageCode == null) {
      return _reviewStatus(
        key: const Key('review_rush_language_missing'),
        message: kReviewRushLanguageMissing,
      );
    }
    if (_wordsLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review Rush')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_wordsError != null) {
      return _reviewStatus(
        key: const Key('review_rush_load_error'),
        message: kReviewRushLoadFailed,
        actionLabel: kReviewRushLanguageRetry,
        actionKey: const Key('review_rush_load_retry'),
        onAction: _loadReviewWords,
      );
    }
    if (_words.isEmpty) {
      return _reviewStatus(
        key: const Key('review_rush_empty'),
        message: kReviewRushEmpty,
      );
    }
    final pairs = <PracticePair>[
      for (final w in _words)
        if (w.word.trim().isNotEmpty) PracticePair(w.word, w.translation),
    ];
    final lang = _words.isNotEmpty ? _words.first.language : '';
    void openPractice(List<PracticeStyle>? only) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InteractivePracticeScreen(
            language: lang,
            vocab: pairs,
            only: only,
            title: 'Review',
          ),
        ),
      );
    }
    Widget hubCard(
      IconData icon,
      String title,
      String count,
      Color tint,
      List<PracticeStyle>? only,
    ) {
      return LqTactile(
        fill: tint,
        onTap: () => openPractice(only),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: LqColors.accent),
            const SizedBox(height: 8),
            Text(title, style: lqText(15, weight: FontWeight.w800)),
            Text(count, style: lqText(13, color: LqColors.muted)),
          ],
        ),
      );
    }
    final n = _words.length;
    return Scaffold(
      backgroundColor: LqColors.canvas,
      appBar: AppBar(
        title: const Text('Review Rush'),
        backgroundColor: LqColors.canvas,
        foregroundColor: LqColors.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Keep my words fresh', style: lqText(22, weight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: hubCard(
                  Icons.style_outlined,
                  'Flashcards',
                  '$n due',
                  LqColors.goldTint,
                  const [PracticeStyle.flashcard],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: hubCard(
                  Icons.hearing_rounded,
                  'Listening',
                  '$n words',
                  LqColors.warmTint,
                  const [PracticeStyle.listenChoose],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: hubCard(
                  Icons.mic_none_rounded,
                  'Speaking',
                  '$n words',
                  LqColors.accentTint,
                  const [PracticeStyle.speak],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: hubCard(
                  Icons.shuffle_rounded,
                  'Mixed Practice',
                  '$n words',
                  LqColors.surface,
                  null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Due words', style: lqText(16, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final LocalVocabulary word in _words)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: LqColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LqColors.border, width: 1.5),
              ),
              child: ListTile(
                title: Text(word.word),
                subtitle: word.translation.trim().isEmpty
                    ? Text(word.language)
                    : Text('${word.translation} · ${word.language}'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loadsReviewWords) {
      return _buildWordReview(context);
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20.w),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade700,
              Colors.deepOrange.shade900,
              Colors.brown.shade800,
            ],
          ),
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // African-themed header
                Text(
                  '🎉 Ancestral Blessing!',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ).animate().fadeIn().scale(),
                SizedBox(height: 8.h),
                Text(
                  'Your journey with LingAfriq has been remarkable!',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),

                // Rating stars
                Text(
                  'How has your experience been?',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final rating = index + 1;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedRating = rating;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Icon(
                          _selectedRating != null && rating <= _selectedRating!
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 48.sp,
                        ),
                      ),
                    ).animate(delay: Duration(milliseconds: index * 100))
                        .fadeIn()
                        .scale();
                  }),
                ),
                SizedBox(height: 24.h),

                // Reason selection (if rating >= 4)
                if (_selectedRating != null && _selectedRating! >= 4) ...[
                  Text(
                    'What do you love most?',
                    style: TextStyle(
                      fontSize: 16.sp,
                    color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                  ),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    alignment: WrapAlignment.center,
                    children: _ratingReasons.map((reason) {
                      final isSelected = _selectedReason == reason['value'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedReason = reason['value'] as String;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.3)
                                : Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: isSelected ? Theme.of(context).colorScheme.onPrimary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                reason['emoji'] as String,
                                style: TextStyle(fontSize: 20.sp),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                reason['text'] as String,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn().slideX();
                    }).toList(),
                  ),
                  SizedBox(height: 24.h),
                ],

                // Reward preview (if rating >= 4)
                if (_selectedRating != null && _selectedRating! >= 4) ...[
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '🎁',
                          style: TextStyle(fontSize: 32.sp),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reward for your feedback!',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '50 Cowries + 5 Ancestral Beads',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn().scale(),
                  SizedBox(height: 24.h),
                ],

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Decline button
                    HapticTextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => _handleDecline(reason: 'not_now'),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      ),
                      child: Text(
                        'Maybe Later',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                          fontSize: 16.sp,
                        ),
                      ),
                    ),

                    // Submit button
                    if (_selectedRating != null)
                      HapticFilledButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => _submitRating(_selectedRating!),
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          foregroundColor: Colors.deepOrange.shade900,
                          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                'Share My Experience',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
