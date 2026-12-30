import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/widgets/bidi_text.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/audio_player_widget.dart';
import 'package:lingafriq/widgets/content/vocab_audio_controls.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/widgets/portrait_video_player.dart';
import '../models/lesson_content.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

import 'lq_kit.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/services/audio/african_tts_service.dart';
import 'package:lingafriq/models/quiz_model.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Quiz section widget with multiple choice questions
class QuizSectionWidget extends StatefulWidget {
  final LessonContent content;
  final Function(int questionId, String answer) onAnswerSelected;
  final Function(int questionId, String answer) onCheckAnswer;
  final VoidCallback onFinish;
  final bool Function(int questionId)? isAnswerChecked;
  final bool Function(int questionId, String option)? isAnswerCorrect;
  final String? vocabAudioLanguage;
  final String? vocabAudioText;

  const QuizSectionWidget({
    super.key,
    required this.content,
    required this.onAnswerSelected,
    required this.onCheckAnswer,
    required this.onFinish,
    this.isAnswerChecked,
    this.isAnswerCorrect,
    this.vocabAudioLanguage,
    this.vocabAudioText,
  });

  @override
  State<QuizSectionWidget> createState() => _QuizSectionWidgetState();
}

class _QuizSectionWidgetState extends State<QuizSectionWidget>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _shakeController;
  int _currentQuestionIndex = 0;
  final Map<int, String?> _selectedAnswers = {};
  final Map<int, bool> _checkedAnswers = {};

  @override
  void initState() {
    super.initState();
    final qs = _bankQuestions;
    if (kDebugMode && qs.length > 1) {
      final ids = qs.map((e) => e.id).toSet();
      assert(
        ids.length == qs.length,
        'Quiz questions must have unique ids (duplicate undermines state maps).',
      );
    }
    _pageController = PageController();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _replayAudio() async {
    try {
      await AfricanTtsService().speak(
        language: widget.vocabAudioLanguage!,
        text: widget.vocabAudioText!,
        slow: false,
      );
    } catch (_) {}
  }

  List<QuizQuestion> get _bankQuestions {
    final raw = widget.content.questions ?? [];
    return [
      for (final question in raw)
        if (QuizModel.fromChoice(
              system: 'unit_quiz',
              id: 'unit.${question.id}',
              prompt: question.question,
              choices: [
                for (final option in question.options)
                  {'text': option.text, 'correct_answer': option.isCorrect},
              ],
              hint: question.hint,
              funFact: question.funFact,
              refs: [
                if (question.audioUrl != null && question.audioUrl!.isNotEmpty)
                  question.audioUrl!,
                if (question.imageUrl != null && question.imageUrl!.isNotEmpty)
                  question.imageUrl!,
              ],
            ) !=
            null)
          question,
    ];
  }

  void _selectAnswer(int questionId, String answer) {
    setState(() {
      _selectedAnswers[questionId] = answer;
    });
    widget.onAnswerSelected(questionId, answer);
  }

  Future<void> _checkAnswer(int questionId, String answer) async {
    if (_selectedAnswers[questionId] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10nOf(context).lessonPickFirst),
          backgroundColor: context.panError,
        ),
      );
      return;
    }

    setState(() {
      _checkedAnswers[questionId] = true;
    });

    final isCorrect = widget.isAnswerCorrect?.call(questionId, answer) ?? false;
    final reducedMotion = mounted
        ? MediaQuery.disableAnimationsOf(context)
        : false;
    if (!isCorrect && !reducedMotion) {
      _shakeController.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      _shakeController.reset();
    }

    if (!mounted) return;
    widget.onCheckAnswer(questionId, answer);
  }

  /// Page index is driven by [PageView.onPageChanged] to avoid desync with
  /// [PageController] (fixes crashes / wrong question after Next/Previous).
  Future<void> _goToNextPage(int questionCount) async {
    if (_currentQuestionIndex >= questionCount - 1) return;
    await _pageController.nextPage(
      duration: _pageTransitionDuration(),
      curve: Curves.easeInOut,
    );
  }

  /// Instant (zero-duration) transitions when the learner has reduced motion
  /// enabled at the OS level; otherwise our standard 300ms glide.
  Duration _pageTransitionDuration() {
    if (!mounted) return const Duration(milliseconds: 300);
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
  }

  /// Mirrors forward/back iconography for RTL locales (Arabic, Darija) so
  /// "next" visually points the way text actually flows.
  IconData _directionalIcon(
    BuildContext context, {
    required IconData ltr,
    required IconData rtl,
  }) {
    return Directionality.of(context) == TextDirection.rtl ? rtl : ltr;
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final questions = _bankQuestions;
    if (questions.isEmpty) {
      return PanAfricanEmptyState(
        icon: Icons.quiz_outlined,
        title: l.lessonNotReadyTitle,
        description: l.lessonNotReadyBody,
      );
    }

    final currentQuestion = questions[_currentQuestionIndex];
    final questionId = currentQuestion.id;
    final selectedAnswer = _selectedAnswers[questionId];
    final isChecked = _checkedAnswers[questionId] ?? false;

    return Column(
      children: [
        // Progress indicator
        if (questions.length > 1)
          Semantics(
            label: l.lessonQuestionProgress(
              _currentQuestionIndex + 1,
              questions.length,
              ((_currentQuestionIndex + 1) / questions.length * 100).toInt(),
            ),
            value:
                '${((_currentQuestionIndex + 1) / questions.length * 100).toInt()}%',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Text(
                    l.lessonQuestionOf(
                      _currentQuestionIndex + 1,
                      questions.length,
                    ),
                    style: PanAfricanTypography.labelMedium(context),
                  ),
                  const Spacer(),
                  Text(
                    '${((_currentQuestionIndex + 1) / questions.length * 100).toInt()}%',
                    style: PanAfricanTypography.labelMedium(context).copyWith(
                      color: ModernGriotColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Question content
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (index) {
              if (!mounted) return;
              setState(() {
                _currentQuestionIndex = index;
              });
            },
            itemCount: questions.length,
            itemBuilder: (context, index) {
              return _buildQuestionCard(
                questions[index],
                index == _currentQuestionIndex,
              );
            },
          ),
        ),

        // Navigation buttons, inside the answer feedback panel once checked
        // (lesson-flow pack: tinted bottom banner with the verdict).
        LessonFeedbackPanel(
          checked: isChecked,
          correct:
              isChecked &&
              selectedAnswer != null &&
              (widget.isAnswerCorrect?.call(questionId, selectedAnswer) ??
                  false),
          correctAnswer: currentQuestion.options
              .where((o) => o.isCorrect)
              .map((o) => o.text)
              .firstOrNull,
          // The fun-fact card below already shows the fun fact once checked,
          // so the panel only adds the hint as its explanation.
          why: (currentQuestion.funFact?.trim().isNotEmpty ?? false)
              ? currentQuestion.funFact
              : currentQuestion.hint,
          onReplay:
              widget.vocabAudioLanguage != null &&
                  (widget.vocabAudioText ?? '').trim().isNotEmpty
              ? () => _replayAudio()
              : null,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  if (_currentQuestionIndex > 0)
                    Expanded(
                      child: Semantics(
                        label: l.lessonPreviousQuestion,
                        button: true,
                        child: PanAfricanButton(
                          onPressed: () async {
                            await _pageController.previousPage(
                              duration: _pageTransitionDuration(),
                              curve: Curves.easeInOut,
                            );
                          },
                          label: l.lessonPrevious,
                          icon: _directionalIcon(
                            context,
                            ltr: Icons.arrow_back_rounded,
                            rtl: Icons.arrow_forward_rounded,
                          ),
                          backgroundColor: LqColors.canvas,
                          foregroundColor: LqColors.ink,
                        ),
                      ),
                    ),
                  if (_currentQuestionIndex > 0) SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: Semantics(
                      label: isChecked
                          ? (_currentQuestionIndex == questions.length - 1
                                ? l.lessonFinishQuiz
                                : l.lessonNextQuestion)
                          : l.lessonCheckAnswer,
                      button: true,
                      enabled: isChecked || selectedAnswer != null,
                      child: PanAfricanButton(
                        onPressed: isChecked
                            ? () async {
                                if (_currentQuestionIndex ==
                                    questions.length - 1) {
                                  if (!mounted) return;
                                  widget.onFinish();
                                } else {
                                  await _goToNextPage(questions.length);
                                }
                              }
                            : (selectedAnswer != null
                                  ? () =>
                                        _checkAnswer(questionId, selectedAnswer)
                                  : null),
                        label: isChecked
                            ? (_currentQuestionIndex == questions.length - 1
                                  ? l.lessonFinish
                                  : l.lessonNext)
                            : l.lessonCheck,
                        icon:
                            isChecked &&
                                _currentQuestionIndex < questions.length - 1
                            ? _directionalIcon(
                                context,
                                ltr: Icons.arrow_forward_rounded,
                                rtl: Icons.arrow_back_rounded,
                              )
                            : Icons.check_rounded,
                        backgroundColor: ModernGriotColors.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(QuizQuestion question, bool isActive) {
    if (!isActive) return const SizedBox.shrink();

    final questionId = question.id;
    final selectedAnswer = _selectedAnswers[questionId];
    final isChecked = _checkedAnswers[questionId] ?? false;

    final l = l10nOf(context);
    final compact = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    return SingleChildScrollView(
      padding: EdgeInsets.all(compact ? 8 : 16.w),
      // Always scrollable so every answer can be reached when large text
      // pushes later options below the fold.
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question media
          if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
            PanAfricanCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: PanAfricanRadius.lgBR,
                child: CachedNetworkImage(
                  imageUrl: question.imageUrl!,
                  placeholder: (context, url) => Container(
                    height: 200.h,
                    color: LqColors.surface,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: ModernGriotColors.primary,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200.h,
                    color: LqColors.surface,
                    child: Icon(
                      Icons.error_outline,
                      color: context.panError,
                    ),
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],

          if (question.audioUrl != null && question.audioUrl!.isNotEmpty) ...[
            PanAfricanCard(
              padding: EdgeInsets.all(16.w),
              child: AudioPlayerWidget(audioUrl: question.audioUrl!),
            ),
            SizedBox(height: 16.h),
          ],

          if (question.videoUrl != null && question.videoUrl!.isNotEmpty) ...[
            PanAfricanCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: PanAfricanRadius.lgBR,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: PortraitPlayerPage(videoUrl: question.videoUrl!),
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],

          // Question text
          Semantics(
            label: l.lessonQuestionLabel(question.question),
            header: true,
            child: _LqOptionCard(
              backgroundColor: LqColors.canvas,
              borderColor: LqColors.border,
              padding: EdgeInsets.all(compact ? 10 : 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: BidiText(
                            question.question,
                            style: compact
                                ? PanAfricanTypography.headlineSmall(
                                    context,
                                  ).copyWith(fontSize: 18, height: 1.15)
                                : PanAfricanTypography.headlineSmall(context),
                          ),
                        ),
                        if (compact) ...[
                          const SizedBox(width: 8),
                          const ExcludeSemantics(
                            child: LingAiCharacter(
                              pose: LingAiMascotPose.idle,
                              width: 64,
                              height: 64,
                              decorative: true,
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (widget.vocabAudioLanguage != null &&
                      widget.vocabAudioText != null &&
                      widget.vocabAudioText!.trim().isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    VocabAudioControls(
                      language: widget.vocabAudioLanguage!,
                      text: widget.vocabAudioText!,
                      compact: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 16.h),

          // Options
          ...question.options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final optionLabel = String.fromCharCode(65 + index); // A, B, C, D
            final isSelected = selectedAnswer == option.text;
            final showCorrect = isChecked && option.isCorrect;
            final showIncorrect = isChecked && isSelected && !option.isCorrect;

            return Padding(
              padding: EdgeInsets.only(bottom: compact ? 6 : 12.h),
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final reducedMotion = MediaQuery.disableAnimationsOf(context);
                  return Transform.translate(
                    offset: showIncorrect && !reducedMotion
                        ? Offset(
                            10 *
                                _shakeController.value *
                                (1 - _shakeController.value) *
                                2,
                            0,
                          )
                        : Offset.zero,
                    child: Semantics(
                      label: [
                        l.lessonOptionLabel(optionLabel, option.text),
                        if (isSelected) l.lessonOptionSelected,
                      ].join(' '),
                      button: true,
                      selected: isSelected,
                      child: _LqOptionCard(
                        onTap: isChecked
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                _selectAnswer(questionId, option.text);
                              },
                        backgroundColor: showCorrect
                            ? LqColors.successTint
                            : showIncorrect
                            ? LqColors.errorTint
                            : isSelected
                            ? LqColors.accentTint
                            : LqColors.canvas,
                        borderColor: showCorrect
                            ? LqColors.success
                            : showIncorrect
                            ? LqColors.error
                            : isSelected
                            ? LqColors.accent
                            : LqColors.border,
                        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16.w, vertical: compact ? 6 : 16.w),
                        child: Row(
                          children: [
                            // Option label
                            Container(
                              width: 32.w,
                              height: 32.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                // White-on-fill lettering needs a solid enough
                                // background to clear WCAG AA; the flat
                                // "success" green is too light for that, so the
                                // correct state reuses our (darker) brand
                                // primary green instead.
                                color: showCorrect
                                    ? LqColors.success
                                    : showIncorrect
                                    ? LqColors.error
                                    : isSelected
                                    ? LqColors.accent
                                    : LqColors.slot,
                              ),
                              child: Center(
                                child: Text(
                                  optionLabel,
                                  style:
                                      PanAfricanTypography.labelLarge(
                                        context,
                                      ).copyWith(
                                        color:
                                            (showCorrect ||
                                                showIncorrect ||
                                                isSelected)
                                            ? Colors.white
                                            : LqColors.muted,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            // Option text
                            Expanded(
                              child: BidiText(
                                option.text,
                                style: PanAfricanTypography.bodyLarge(context).copyWith(
                                  // AA-safe text colors: the flat success/error
                                  // tokens are too light for WCAG body text, so
                                  // we use their high-contrast theme analogues.
                                  color: showCorrect || showIncorrect
                                      ? LqColors.ink
                                      : null,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            // Status icon
                            if (isChecked)
                              Icon(
                                showCorrect
                                    ? Icons.check_circle_rounded
                                    : showIncorrect
                                    ? Icons.cancel_rounded
                                    : null,
                                color: showCorrect
                                    ? LqColors.success
                                    : showIncorrect
                                    ? LqColors.error
                                    : null,
                                size: 24.sp,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),

          // Hint (if available and not checked)
          if (question.hint != null &&
              question.hint!.isNotEmpty &&
              !isChecked) ...[
            SizedBox(height: 16.h),
            Semantics(
              label: l.lessonHintLabel(question.hint!),
              child: PanAfricanCard(
                padding: EdgeInsets.all(16.w),
                backgroundColor: context.panSecondary.withValues(
                  alpha: 0.1,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: context.panSecondary,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: BidiText(
                        question.hint!,
                        style: PanAfricanTypography.bodyMedium(context)
                            .copyWith(
                              // "secondary" (gold) is too light to read as body
                              // text on a near-white card — this on-container
                              // token keeps the warm gold feel at AA contrast.
                              color: PanAfricanColors.onSecondaryContainer,
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Verdict banner under a checked answer: green for correct, coral for
/// incorrect with the right answer spelled out. Wraps the action button so
/// the next step sits inside the verdict, as in the reference pack.
class LessonFeedbackPanel extends StatelessWidget {
  const LessonFeedbackPanel({
    super.key,
    required this.checked,
    required this.correct,
    required this.child,
    this.correctAnswer,
    this.why,
    this.onReplay,
  });

  /// Short explanation shown under the verdict (fun fact or hint).
  final String? why;

  /// Replays the lesson phrase audio.
  final VoidCallback? onReplay;

  final bool checked;
  final bool correct;
  final String? correctAnswer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!checked) return child;
    final l = l10nOf(context);
    // Distinct verdicts without green: gold + check for correct, soft red +
    // X for wrong (shape, icon and surface all differ).
    final bg = correct ? LqColors.successTint : LqColors.errorTint;
    const fg = LqColors.ink;
    final accent = correct ? LqColors.success : LqColors.error;
    final title = correct ? l.lessonCorrectTitle : l.lessonIncorrectTitle;
    final body = correct
        ? l.lessonCorrectBody
        : (correctAnswer == null
              ? null
              : l.lessonCorrectAnswer(correctAnswer!));
    final panel = Container(
      key: Key(
        correct ? 'lesson-feedback-correct' : 'lesson-feedback-incorrect',
      ),
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            label: [title, ?body].join('. '),
            excludeSemantics: true,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 16.w, 16.w, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      correct ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: PanAfricanTypography.titleLarge(
                            context,
                          ).copyWith(color: fg, fontWeight: FontWeight.w800),
                        ),
                        if (why != null && why!.trim().isNotEmpty) ...[
                          SizedBox(height: 4.w),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: correct
                                      ? '${l.lessonFunFact}: '
                                      : 'Why: ',
                                  style: PanAfricanTypography.bodyMedium(
                                    context,
                                  ).copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: why,
                                  style: PanAfricanTypography.bodyMedium(
                                    context,
                                  ).copyWith(color: fg),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (onReplay != null) ...[
                          SizedBox(height: 8.w),
                          Semantics(
                            button: true,
                            label: l.lessonListen,
                            child: InkWell(
                              key: const Key('lesson-feedback-replay'),
                              borderRadius: BorderRadius.circular(999),
                              onTap: onReplay,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.w,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: LqColors.border,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.volume_up_rounded,
                                      size: 18,
                                      color: LqColors.accent,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      l.lessonListen,
                                      style: PanAfricanTypography.labelLarge(
                                        context,
                                      ).copyWith(
                                        color: LqColors.accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (body != null) ...[
                          SizedBox(height: 2.w),
                          Text(
                            body,
                            style: PanAfricanTypography.bodyMedium(
                              context,
                            ).copyWith(color: fg),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  LingAiMascot(
                    pose: correct
                        ? LingAiMascotPose.thumbsUp
                        : LingAiMascotPose.sad,
                    size: 64,
                    decorative: true,
                  ),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return panel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) =>
          FractionalTranslation(translation: Offset(0, t * 0.3), child: c),
      child: panel,
    );
  }
}

/// Flat white card with a solid 2px border (Home v3 look; no gradient
/// border, glow or shadow). Tappable when [onTap] is set.
class _LqOptionCard extends StatefulWidget {
  const _LqOptionCard({
    required this.child,
    required this.backgroundColor,
    required this.borderColor,
    this.onTap,
    this.padding,
  });

  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final EdgeInsets? padding;

  @override
  State<_LqOptionCard> createState() => _LqOptionCardState();
}

class _LqOptionCardState extends State<_LqOptionCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.backgroundColor;
    final borderColor = widget.borderColor;
    final padding = widget.padding;
    final onTap = widget.onTap;
    final child = widget.child;
    // Tactile tile: 3px bottom edge, presses down on tap (plan item 6).
    final lip = borderColor == LqColors.border
        ? const Color(0xFFD1D5DB)
        : Color.lerp(borderColor, Colors.black, 0.18)!;
    final card = AnimatedContainer(
      duration: lqMotion(context, 120),
      transform: Matrix4.translationValues(0, _down ? 2 : 0, 0),
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(color: lip, offset: Offset(0, _down ? 1 : 3)),
        ],
      ),
      child: child,
    );
    if (onTap == null) {
      return Padding(padding: const EdgeInsets.only(bottom: 3), child: card);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.only(bottom: 3), child: card),
    );
  }
}
