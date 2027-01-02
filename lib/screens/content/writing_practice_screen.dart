import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/content/content_language.dart';
import 'package:lingafriq/screens/content/practice_status_panel.dart';
import 'package:lingafriq/screens/content/writing_feedback_panel.dart';
import 'package:lingafriq/services/writing_feedback_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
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

  /// Test seam. Production plays native clips with just_audio.
  final WritingAudioPlayer? playAudio;

  const WritingPracticeScreen({
    super.key,
    this.language,
    this.loadStoredLanguage,
    this.playAudio,
  });

  @override
  Widget build(BuildContext context) {
    final String? explicit = storedContentLanguage(language);
    if (explicit == null) {
      return NamedRouteStoredLanguageGate(
        loadLanguage: loadStoredLanguage,
        builder: (String storedLanguage) =>
            _WritingPracticeScreenBody(
              language: storedLanguage,
              playAudio: playAudio,
            ),
      );
    }
    return _WritingPracticeScreenBody(language: explicit, playAudio: playAudio);
  }
}

class _WritingPracticeScreenBody extends ConsumerStatefulWidget {
  final String? language;
  final WritingAudioPlayer? playAudio;

  const _WritingPracticeScreenBody({
    this.language,
    this.playAudio,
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
  bool _isEvaluating = false;
  WritingMatch? _match;
  WritingReview? _review;
  String _checkedText = '';

  /// Bumped whenever an in-flight check no longer applies.
  int _checkRun = 0;
  final Map<String, bool> _completedExercises = {};
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _answerFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    _answerController.addListener(_onAnswerChanged);
    _loadExercises();
  }

  void _onTabChanged() => setState(() {});

  /// Listens to the controller so diacritic bar input counts too.
  void _onAnswerChanged() {
    final bool hasFeedback = _isEvaluating || _match != null || _review != null;
    if (hasFeedback && _answerController.text.trim() != _checkedText) {
      setState(_clearFeedback);
    }
  }

  void _clearFeedback() {
    _checkRun++;
    _isEvaluating = false;
    _match = null;
    _review = null;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _answerController.dispose();
    _answerFocus.dispose();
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
        audioUrl: card['audio_native_url']?.toString(),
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

  bool get _aiLive => ref.read(writingFeedbackServiceProvider).isLive;

  bool get _freeWritingClosed =>
      _currentExercise?.type == WritingExerciseType.freeWriting && !_aiLive;

  Future<void> _evaluateAnswer() async {
    final WritingExercise? exercise = _currentExercise;
    if (exercise == null || _isEvaluating) return;
    final String answer = _answerController.text.trim();
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write your answer')),
      );
      return;
    }

    _answerFocus.unfocus();
    setState(() {
      _clearFeedback();
      _checkedText = answer;
    });

    if (exercise.type == WritingExerciseType.freeWriting) {
      await _askTutor();
    } else {
      _evaluateSimple(exercise, answer);
    }
  }

  Future<void> _askTutor() async {
    final WritingExercise? exercise = _currentExercise;
    if (exercise == null || _isEvaluating) return;
    final int run = ++_checkRun;
    final WritingFeedbackService service =
        ref.read(writingFeedbackServiceProvider);
    if (!service.isLive) {
      setState(() {
        _review = const WritingReview.failed(WritingFailure.notReleased);
      });
      return;
    }
    setState(() {
      _isEvaluating = true;
      _review = null;
    });

    WritingReview review;
    try {
      review = await practiceIsOnline()
          ? await service.review(text: _checkedText, language: exercise.language)
          : const WritingReview.failed(WritingFailure.offline);
    } on Object catch (error, stack) {
      logger.error('Writing check failed', error: error, stackTrace: stack);
      review = const WritingReview.failed(WritingFailure.unavailable);
    }
    if (!mounted || run != _checkRun) return;
    setState(() {
      _isEvaluating = false;
      // The release flag may have lapsed while the check ran.
      _review = service.isLive
          ? review
          : const WritingReview.failed(WritingFailure.notReleased);
    });
  }

  void _evaluateSimple(WritingExercise exercise, String answer) {
    final l10n = l10nOf(context);
    final correctAnswer = exercise.correctAnswer?.trim() ?? '';
    final isCorrect = writingPracticeAnswersMatch(answer, correctAnswer);

    setState(() {
      _match = WritingMatch(
        isCorrect: isCorrect,
        message: isCorrect
            ? l10n.writingAnswerCorrect
            : writingOnlyMarksDiffer(answer, correctAnswer)
                ? l10n.learnF018MarksDiffer
                : l10n.writingAnswerNotQuite,
        reviewedAnswer:
            isCorrect || correctAnswer.isEmpty ? null : correctAnswer,
        audioUrl: exercise.audioUrl,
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
    }
  }

  void _startExercise(WritingExercise exercise) {
    _clearFeedback();
    _answerController.clear();
    setState(() => _currentExercise = exercise);
  }

  void _closeExercise() {
    setState(() {
      _currentExercise = null;
      _clearFeedback();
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
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: PolieColors.electricTeal,
        labelColor: PolieColors.textPrimary,
        unselectedLabelColor: PolieColors.textSecondary,
        tabs: const [
          Tab(text: 'Translation', icon: Icon(Icons.translate_rounded, size: LingAfriqTokens.spacing20, semanticLabel: 'Translation')),
          Tab(text: 'Sentence Building', icon: Icon(Icons.build_rounded, size: LingAfriqTokens.spacing20, semanticLabel: 'Sentence Building')),
          Tab(text: 'Free Writing', icon: Icon(Icons.edit_rounded, size: LingAfriqTokens.spacing20, semanticLabel: 'Free Writing')),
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
                if (_match != null || _review != null || _freeWritingClosed) ...[
                  const SizedBox(height: LingAfriqTokens.spacing16),
                  WritingFeedbackPanel(
                    match: _match,
                    review: _freeWritingClosed
                        ? const WritingReview.failed(WritingFailure.notReleased)
                        : _review,
                    isChecking: _isEvaluating,
                    onAskTutor: _aiLive ? _askTutor : null,
                    playAudio: widget.playAudio,
                  ),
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
                _closeExercise();
              },
            ),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Text(
              _currentExercise?.title ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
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
                  color: PolieColors.textPrimary,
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
                style: PolieTypography.body(context).copyWith(
                  color: PolieColors.textPrimary,
                ),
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
            focusNode: _answerFocus,
            minLines: _currentExercise?.type == WritingExerciseType.freeWriting ? 5 : 2,
            maxLines: _currentExercise?.type == WritingExerciseType.freeWriting ? 10 : 4,
            // The fill stays dark in both themes.
            style: LingAfriqType.target.copyWith(color: PolieColors.textPrimary),
            cursorColor: PolieColors.textPrimary,
            enableSuggestions: true,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Type your answer here...',
              hintStyle: const TextStyle(color: PolieColors.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PolieRadius.md),
              ),
              filled: true,
              fillColor: PolieColors.surfaceContainer,
            ),
          ),
        ),
        WritingKeyboardBar(
          language: _currentExercise!.language,
          focusNode: _answerFocus,
          controller: _answerController,
        ),
        if (_currentExercise!.type == WritingExerciseType.freeWriting &&
            _aiLive) ...[
          const SizedBox(height: LingAfriqTokens.spacing8),
          Text(
            l10nOf(context).learnF018SendNotice,
            style: lingBody(PolieColors.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final l10n = l10nOf(context);
    final bool checkingFree = _isEvaluating && _match == null;
    if (_freeWritingClosed) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_review?.failure == null || _match != null)
          LingButton(
            key: const Key('writing-check'),
            label: l10n.learnF018Check,
            unavailableLabel: l10n.learnF018Checking,
            forcedState: checkingFree ? LingForcedState.loading : null,
            onPressed: _evaluateAnswer,
          ),
        if (_match?.isCorrect ?? false) ...[
          SizedBox(height: PolieSpacing.md),
          Semantics(
            label: 'Next exercise',
            button: true,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  _closeExercise();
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
  final String? audioUrl;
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
    this.audioUrl,
    required this.language,
  });
}

enum WritingExerciseType {
  translation,
  sentenceBuilding,
  freeWriting,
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
