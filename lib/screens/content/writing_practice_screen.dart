import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/content/content_language.dart';
import 'package:lingafriq/screens/content/practice_status_panel.dart';
import 'package:velocity_x/velocity_x.dart';

/// Exact match after trim. Diacritics and tone marks stay as typed.
bool writingPracticeAnswersMatch(String typed, String? expected) {
  final String userAnswer = typed.trim();
  final String correctAnswer = expected?.trim() ?? '';
  return userAnswer.isNotEmpty && userAnswer == correctAnswer;
}

/// Writing Practice Screen
/// Translation exercises, sentence building, free writing with AI evaluation
class WritingPracticeScreen extends StatelessWidget {
  final String? language;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadStoredLanguage;

  const WritingPracticeScreen({
    super.key,
    this.language,
    this.loadStoredLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final String? explicit = storedContentLanguage(language);
    if (explicit == null) {
      return NamedRouteStoredLanguageGate(
        loadLanguage: loadStoredLanguage,
        builder: (String storedLanguage) =>
            _WritingPracticeScreenBody(language: storedLanguage),
      );
    }
    return _WritingPracticeScreenBody(language: explicit);
  }
}

class _WritingPracticeScreenBody extends ConsumerStatefulWidget {
  final String? language;

  const _WritingPracticeScreenBody({
    this.language,
  });

  @override
  ConsumerState<_WritingPracticeScreenBody> createState() =>
      _WritingPracticeScreenBodyState();
}

class _WritingPracticeScreenBodyState
    extends ConsumerState<_WritingPracticeScreenBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<WritingExercise> _exercises = [];
  WritingExercise? _currentExercise;
  bool _isLoading = true;
  bool _languageMissing = false;
  PracticeLoadKind _loadKind = PracticeLoadKind.loading;
  String _userAnswer = '';
  bool _isEvaluating = false;
  WritingFeedback? _feedback;
  final Map<String, bool> _completedExercises = {};
  final TextEditingController _answerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadExercises();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _languageMissing = false;
      _loadKind = PracticeLoadKind.loading;
    });

    final String? language = storedContentLanguage(widget.language);
    if (language == null) {
      if (!mounted) return;
      setState(() {
        _exercises = [];
        _isLoading = false;
        _languageMissing = true;
        _loadKind = PracticeLoadKind.empty;
      });
      return;
    }

    try {
      final online = await practiceIsOnline();
      if (!online) {
        if (!mounted) return;
        setState(() {
          _exercises = [];
          _isLoading = false;
          _loadKind = PracticeLoadKind.offline;
        });
        return;
      }
      final fromApi = await _fetchExercisesFromApi(language);
      if (!mounted) return;
      setState(() {
        _exercises = fromApi;
        _isLoading = false;
        _loadKind =
            fromApi.isEmpty ? PracticeLoadKind.empty : PracticeLoadKind.ready;
      });
    } catch (e) {
      debugPrint('Error loading exercises: $e');
      if (!mounted) return;
      setState(() {
        _exercises = [];
        _isLoading = false;
        _loadKind = PracticeLoadKind.error;
      });
    }
  }

  Future<List<WritingExercise>> _fetchExercisesFromApi(String language) async {
    final response = await Dio().get(
      '${ApiContract.baseUrl}/api/content/phrase-cards',
      queryParameters: {
        'language': language,
        'limit': 30,
      },
      options: Options(receiveTimeout: const Duration(seconds: 20)),
    );

    final payload = response.data;
    if (payload is! Map || payload['cards'] is! List) return const [];
    final cards = (payload['cards'] as List)
        .whereType<Map>()
        .map((raw) => Map<String, dynamic>.from(raw))
        .toList();

    final translationExercises = cards.take(12).map((card) {
      final id = card['card_id']?.toString() ?? 'phrase_${DateTime.now().microsecondsSinceEpoch}';
      final source = card['gloss']?.toString() ?? '';
      final answer = card['text']?.toString() ?? '';
      return WritingExercise(
        id: 'translate_$id',
        type: WritingExerciseType.translation,
        title: 'Translate: "$source"',
        instruction: 'Translate this sentence into your target language.',
        sourceText: source,
        correctAnswer: answer,
        language: language,
      );
    });

    final freeWritingPrompt = WritingExercise(
      id: 'free_dynamic_${DateTime.now().millisecondsSinceEpoch}',
      type: WritingExerciseType.freeWriting,
      title: 'Describe Your Day',
      instruction: 'Write 3-5 sentences about your day.',
      prompt: 'Use natural phrases and at least one greeting.',
      language: language,
    );

    return [...translationExercises, freeWritingPrompt];
  }

  Future<void> _evaluateAnswer() async {
    if (_userAnswer.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write your answer')),
      );
      return;
    }

    setState(() {
      _isEvaluating = true;
      _feedback = null;
    });

    try {
      if (_currentExercise?.type == WritingExerciseType.freeWriting) {
        _evaluateFreeWritingUnavailable();
      } else {
        _evaluateSimple();
      }
    } catch (e) {
      debugPrint('Error evaluating: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error evaluating answer')),
      );
    } finally {
      setState(() {
        _isEvaluating = false;
      });
    }
  }

  void _evaluateFreeWritingUnavailable() {
    final l10n = l10nOf(context);
    setState(() {
      _feedback = WritingFeedback(
        score: 0,
        isCorrect: false,
        feedback: l10n.writingAiFeedbackUnavailable,
        suggestions: [l10n.writingKeepToneMarks],
      );
    });
  }

  void _evaluateSimple() {
    if (_currentExercise == null) return;

    final l10n = l10nOf(context);
    final correctAnswer = _currentExercise!.correctAnswer?.trim() ?? '';
    final isCorrect =
        writingPracticeAnswersMatch(_userAnswer, _currentExercise!.correctAnswer);

    setState(() {
      _feedback = WritingFeedback(
        score: isCorrect ? 100 : 60,
        isCorrect: isCorrect,
        feedback: isCorrect ? l10n.writingAnswerCorrect : l10n.writingAnswerNotQuite,
        suggestions: isCorrect
            ? []
            : [
                l10n.writingCheckToneMarks,
                if (correctAnswer.isNotEmpty)
                  l10n.writingReviewedAnswer(correctAnswer),
              ],
      );
    });

    if (isCorrect) {
      _markAsCompleted();
    }
  }

  void _markAsCompleted() {
    if (_currentExercise != null) {
      setState(() {
        _completedExercises[_currentExercise!.id] = true;
      });
      SharedPreferences.getInstance().then((prefs) {
        prefs.setBool('writing_${_currentExercise!.id}', true);
      });
    }
  }

  void _startExercise(WritingExercise exercise) {
    _answerController.clear();
    setState(() {
      _currentExercise = exercise;
      _userAnswer = '';
      _feedback = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? PolieColors.obsidian : PolieColors.surfaceLight,
      body: Container(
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
          child: _currentExercise == null
              ? _buildExerciseList(context)
              : _buildExerciseView(context),
        ),
      ),
    );
  }

  Widget _buildExerciseList(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        _buildTabBar(context),
        Expanded(
          child: _languageMissing
              ? Center(
                  child: Text(l10nOf(context).commonStateUnavailable),
                )
              : _isLoading || _loadKind != PracticeLoadKind.ready
              ? PracticeStatusPanel(
                  kind: _isLoading ? PracticeLoadKind.loading : _loadKind,
                  onRetry: _loadExercises,
                  retryLabel: l10nOf(context).lessonRetry,
                  emptyTitle: l10nOf(context).practiceWritingEmptyTitle,
                  emptyWhat: l10nOf(context).practiceWritingEmptyWhat,
                  emptyWhy: l10nOf(context).practiceWritingEmptyWhy,
                  emptyNext: l10nOf(context).practiceWritingEmptyNext,
                )
              : _buildExercisesList(context),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: Row(
        children: [
          Semantics(
            label: 'Go back',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: PolieColors.textPrimary, semanticLabel: 'Back'),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop();
              },
            ),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Writing Practice',
                  style: PolieTypography.h2(context).copyWith(
                    color: PolieColors.textPrimary,
                  ),
                ),
                Text(
                  'Improve your writing skills',
                  style: PolieTypography.bodySmall(context).copyWith(
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1);
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      color: PolieColors.surfaceContainerLight.withValues(alpha: 0.1),
      child: TabBar(
        controller: _tabController,
        indicatorColor: PolieColors.electricTeal,
        labelColor: PolieColors.textPrimary,
        unselectedLabelColor: PolieColors.textSecondary,
        tabs: [
          Tab(text: 'Translation', icon: Icon(Icons.translate_rounded, size: 20.sp, semanticLabel: 'Translation')),
          Tab(text: 'Sentence Building', icon: Icon(Icons.build_rounded, size: 20.sp, semanticLabel: 'Sentence Building')),
          Tab(text: 'Free Writing', icon: Icon(Icons.edit_rounded, size: 20.sp, semanticLabel: 'Free Writing')),
        ],
      ),
    );
  }

  Widget _buildExercisesList(BuildContext context) {
    final typeMap = {
      0: WritingExerciseType.translation,
      1: WritingExerciseType.sentenceBuilding,
      2: WritingExerciseType.freeWriting,
    };
    
    final currentType = typeMap[_tabController.index] ?? WritingExerciseType.translation;
    final filteredExercises = _exercises.where((e) => e.type == currentType).toList();

    if (filteredExercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_outlined, size: 64.sp, color: PolieColors.textSecondary),
            SizedBox(height: PolieSpacing.md),
            Text(
              'No exercises available',
              style: PolieTypography.h3(context).copyWith(
                color: PolieColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(PolieSpacing.md),
      itemCount: filteredExercises.length,
      itemBuilder: (context, index) {
        final exercise = filteredExercises[index];
        final isCompleted = _completedExercises[exercise.id] ?? false;
        return _ExerciseCard(
          exercise: exercise,
          isCompleted: isCompleted,
          onTap: () => _startExercise(exercise),
        )
            .animate(delay: (index * 50).ms)
            .fadeIn(duration: 200.ms)
            .slideX(begin: 0.1);
      },
    );
  }

  Widget _buildExerciseView(BuildContext context) {
    if (_currentExercise == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildExerciseHeader(context),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PolieSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildExerciseContent(context),
                SizedBox(height: PolieSpacing.lg),
                _buildAnswerInput(context),
                if (_feedback != null) ...[
                  SizedBox(height: PolieSpacing.lg),
                  _buildFeedback(context),
                ],
                SizedBox(height: PolieSpacing.lg),
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: Row(
        children: [
          Semantics(
            label: 'Go back to exercise list',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: PolieColors.textPrimary, semanticLabel: 'Back'),
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _currentExercise = null;
                  _userAnswer = '';
                  _feedback = null;
                });
              },
            ),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Text(
              _currentExercise?.title ?? '',
              style: PolieTypography.h2(context).copyWith(
                color: PolieColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseContent(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PolieSpacing.lg),
      decoration: BoxDecoration(
        color: PolieColors.surfaceContainerLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PolieRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentExercise!.instruction,
            style: PolieTypography.titleMedium(context).copyWith(
              color: PolieColors.textPrimary,
            ),
          ),
          SizedBox(height: PolieSpacing.md),
          if (_currentExercise!.sourceText != null)
            Container(
              padding: EdgeInsets.all(PolieSpacing.md),
              decoration: BoxDecoration(
                color: PolieColors.royalAmethyst.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(PolieRadius.md),
              ),
              child: Text(
                _currentExercise!.sourceText!,
                style: PolieTypography.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (_currentExercise!.prompt != null)
            Container(
              padding: EdgeInsets.all(PolieSpacing.md),
              decoration: BoxDecoration(
                color: PolieColors.electricTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(PolieRadius.md),
              ),
              child: Text(
                _currentExercise!.prompt!,
                style: PolieTypography.body(context),
              ),
            ),
          if (_currentExercise!.wordBank != null && _currentExercise!.wordBank!.isNotEmpty) ...[
            SizedBox(height: PolieSpacing.md),
            Text(
              'Word Bank:',
              style: PolieTypography.label(context),
            ),
            SizedBox(height: PolieSpacing.sm),
            Wrap(
              spacing: PolieSpacing.sm,
              runSpacing: PolieSpacing.sm,
              children: _currentExercise!.wordBank!.map((word) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PolieSpacing.sm,
                    vertical: PolieSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: PolieColors.electricTeal.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(PolieRadius.sm),
                  ),
                  child: Text(
                    word,
                    style: PolieTypography.label(context),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerInput(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Answer',
          style: PolieTypography.titleMedium(context).copyWith(
            color: PolieColors.textPrimary,
          ),
        ),
        SizedBox(height: PolieSpacing.sm),
        Semantics(
          label: 'Your answer text input',
          textField: true,
          child:           TextField(
            controller: _answerController,
            onChanged: (value) => setState(() => _userAnswer = value),
            maxLines: _currentExercise?.type == WritingExerciseType.freeWriting ? 10 : 3,
            enableSuggestions: true,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Type your answer here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PolieRadius.md),
              ),
              filled: true,
              fillColor: PolieColors.surfaceContainer,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedback(BuildContext context) {
    if (_feedback == null) return const SizedBox.shrink();

    return Semantics(
      label: 'Feedback: Score ${_feedback!.score} out of 100. ${_feedback!.feedback}',
      child: Container(
      padding: EdgeInsets.all(PolieSpacing.lg),
      decoration: BoxDecoration(
        color: _feedback!.isCorrect
            ? PolieColors.success.withValues(alpha: 0.1)
            : PolieColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        border: Border.all(
          color: _feedback!.isCorrect ? PolieColors.success : PolieColors.error,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _feedback!.isCorrect ? Icons.check_circle : Icons.error,
                color: _feedback!.isCorrect ? PolieColors.success : PolieColors.error,
                size: 24.sp,
              ),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Score: ${_feedback!.score}/100',
                style: PolieTypography.titleMedium(context).copyWith(
                  color: _feedback!.isCorrect ? PolieColors.success : PolieColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          Text(
            _feedback!.feedback,
            style: PolieTypography.body(context),
          ),
          if (_feedback!.suggestions.isNotEmpty) ...[
            SizedBox(height: PolieSpacing.md),
            Text(
              'Suggestions:',
              style: PolieTypography.titleSmall(context),
            ),
            SizedBox(height: PolieSpacing.xs),
            ..._feedback!.suggestions.map((suggestion) {
              return Padding(
                padding: EdgeInsets.only(bottom: PolieSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.arrow_right, size: 16.sp, color: PolieColors.textSecondary),
                    SizedBox(width: PolieSpacing.xs),
                    Expanded(
                      child: Text(
                        suggestion,
                        style: PolieTypography.body(context),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        Semantics(
          label: 'Evaluate your answer',
          button: true,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isEvaluating ? null : _evaluateAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: PolieColors.electricTeal,
                padding: EdgeInsets.symmetric(vertical: PolieSpacing.md),
              ),
              child: _isEvaluating
                  ? CircularProgressIndicator(color: Theme.of(context).colorScheme.onPrimary)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Theme.of(context).colorScheme.onPrimary, semanticLabel: 'Evaluate'),
                        SizedBox(width: PolieSpacing.sm),
                        Text(
                          'Evaluate',
                          style: PolieTypography.labelLarge(context).copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (_feedback != null && _feedback!.isCorrect) ...[
          SizedBox(height: PolieSpacing.md),
          Semantics(
            label: 'Next exercise',
            button: true,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  setState(() {
                    _currentExercise = null;
                    _userAnswer = '';
                    _feedback = null;
                  });
                },
                child: const Text('Next Exercise'),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class WritingExercise {
  final String id;
  final WritingExerciseType type;
  final String title;
  final String instruction;
  final String? sourceText;
  final String? prompt;
  final List<String>? wordBank;
  final String? correctAnswer;
  final String language;

  WritingExercise({
    required this.id,
    required this.type,
    required this.title,
    required this.instruction,
    this.sourceText,
    this.prompt,
    this.wordBank,
    this.correctAnswer,
    required this.language,
  });
}

enum WritingExerciseType {
  translation,
  sentenceBuilding,
  freeWriting,
}

class WritingFeedback {
  final int score;
  final bool isCorrect;
  final String feedback;
  final List<String> suggestions;

  WritingFeedback({
    required this.score,
    required this.isCorrect,
    required this.feedback,
    this.suggestions = const [],
  });
}

class _ExerciseCard extends StatelessWidget {
  final WritingExercise exercise;
  final bool isCompleted;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.isCompleted,
    required this.onTap,
  });

  IconData _getTypeIcon() {
    switch (exercise.type) {
      case WritingExerciseType.translation:
        return Icons.translate_rounded;
      case WritingExerciseType.sentenceBuilding:
        return Icons.build_rounded;
      case WritingExerciseType.freeWriting:
        return Icons.edit_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      margin: EdgeInsets.only(bottom: PolieSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        border: Border.all(
          color: isCompleted ? PolieColors.success.withValues(alpha: 0.5) : PolieColors.royalAmethyst.withValues(alpha: 0.3),
          width: isCompleted ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          label: '${exercise.title}. ${exercise.instruction}',
          button: true,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(PolieRadius.lg),
            child: Padding(
            padding: EdgeInsets.all(PolieSpacing.lg),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(PolieSpacing.md),
                  decoration: BoxDecoration(
                    color: PolieColors.royalAmethyst.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(PolieRadius.md),
                  ),
                  child: Icon(
                    _getTypeIcon(),
                    color: PolieColors.royalAmethyst,
                    size: 32.sp,
                  ),
                ),
                SizedBox(width: PolieSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.title,
                              style: PolieTypography.h3(context).copyWith(
                                color: PolieColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isCompleted)
                            Semantics(
                              label: 'Completed',
                              child: Icon(
                                Icons.check_circle,
                                color: PolieColors.success,
                                size: 20.sp,
                                semanticLabel: 'Completed',
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: PolieSpacing.xs),
                      Text(
                        exercise.instruction,
                        style: PolieTypography.bodySmall(context).copyWith(
                          color: PolieColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  excludeSemantics: true,
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16.sp,
                    color: PolieColors.textSecondary,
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
}
