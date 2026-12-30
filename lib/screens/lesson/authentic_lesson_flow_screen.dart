import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/screens/lesson/authentic_lesson_stages.dart';
import 'package:lingafriq/screens/lesson/lesson_flow_stages.dart';
import 'package:lingafriq/screens/lesson/widgets/lesson_complete_widget.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/screens/learning/lesson_recap_screen.dart';
import 'package:lingafriq/services/audio/tts_prefetch_service.dart';
import 'package:lingafriq/services/content/bundled_lesson_content_service.dart';

/// Blueprint $39 — ten-stage authentic lesson flow from bundled curriculum.
/// Stages without content are skipped so no empty or storage messages show.
class AuthenticLessonFlowScreen extends HookConsumerWidget {
  const AuthenticLessonFlowScreen({
    super.key,
    required this.lesson,
    required this.language,
    required this.level,
    this.unitQuiz = const [],
  });

  final CurriculumLesson lesson;
  final String language;
  final String level;
  final List<CurriculumMcqItem> unitQuiz;

  static const _stages = [
    'Warm opening',
    'Context scene',
    'Vocabulary',
    'Pronunciation lab',
    'Grammar pattern',
    'Guided practice',
    'AI conversation',
    'Cultural intelligence',
    'Retention challenge',
    'Victory',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = usePageController();
    final stageIndex = useState(0);
    final bundled = BundledLessonContentService.fromCurriculumLesson(lesson);
    final vocab = lesson.vocabObjects
        .where((v) => v.word.trim().isNotEmpty)
        .toList();
    final dialogue = lesson.dialogue;
    final grammar = (lesson.grammar ?? const <String>[])
        .where((g) => g.trim().isNotEmpty)
        .toList();
    final hasDialogue = (dialogue?.script ?? const <Map<String, String>>[])
        .any((d) => (d['text'] ?? '').trim().isNotEmpty);
    final hasContextVideo = (lesson.videoUrl ?? '').trim().isNotEmpty;
    final cultureNote =
        (lesson.culturalNotes ??
                bundled?['cultural_notes']?.toString() ??
                dialogue?.culturalContext ??
                '')
            .trim();
    final hasCulture =
        cultureNote.isNotEmpty && !cultureNote.toLowerCase().contains('stored');
    final hasPractice =
        buildLessonMcqs(lesson, unitQuiz: unitQuiz).isNotEmpty;
    final hasRetention =
        vocab.isNotEmpty ||
        lesson.exercises.any(
          (e) => e.type == 'flashcards' && e.items.isNotEmpty,
        );

    final available = <int>[
      0,
      if (hasDialogue || hasContextVideo) 1,
      if (vocab.isNotEmpty) 2,
      if (vocab.isNotEmpty) 3,
      if (grammar.isNotEmpty || vocab.isNotEmpty) 4,
      if (hasPractice) 5,
      6,
      if (hasCulture) 7,
      if (hasRetention) 8,
      9,
    ];
    final started = useRef(DateTime.now());
    // Stages that own their primary action (flashcards, grammar checks,
    // guided practice) report whether the bottom Continue should show.
    final stageContinue = useState<Map<int, bool>>(const {});
    void reportContinue(int stage, bool show) {
      if ((stageContinue.value[stage] ?? (stage != 2)) == show) return;
      stageContinue.value = {...stageContinue.value, stage: show};
    }

    useEffect(() {
      () async {
        final vocabTexts = vocab.map((v) => v.word.trim()).toList();
        final dialogueTexts =
            (dialogue?.script ?? const <Map<String, String>>[])
                .map((d) => (d['text'] ?? '').toString().trim())
                .where((t) => t.isNotEmpty)
                .toList();
        await TtsPrefetchService().prefetchLessonContent(
          language: language,
          vocab: vocabTexts,
          dialogueLines: dialogueTexts,
          exercisePrompts: const [],
        );
      }();
      return null;
    }, const []);

    final current = stageIndex.value;
    final isVictory = current >= _stages.length - 1;
    final pos = mathMax0(available.indexOf(current));
    final isLastBeforeVictory = pos >= available.length - 2;

    void finish() {
      ref
          .read(curriculumProvider.notifier)
          .markLessonComplete(language, level, lesson.id);
      LessonRecapSession.record(
        LessonRecapData(
          title: lesson.title,
          words: vocab.map((CurriculumVocab v) => v.word.trim()).toList(),
        ),
      );
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const LessonRecapScreen(useLastFinishedLesson: true),
            ),
          )
          .then((_) {
            if (context.mounted) Navigator.pop(context, true);
          });
    }

    void next() {
      if (isVictory) {
        finish();
        return;
      }
      final target = pos + 1 < available.length
          ? available[pos + 1]
          : _stages.length - 1;
      stageIndex.value = target;
      if (target < _stages.length - 1) {
        pageController.animateToPage(
          target,
          duration: lqMotion(context, 320),
          curve: Curves.easeInOut,
        );
      }
    }

    final elapsed = DateTime.now().difference(started.value).inSeconds;
    final activities = available.length - 2; // minus opening and victory
    final xp = 10 + 5 * (activities < 0 ? 0 : activities);

    return Scaffold(
      backgroundColor: LqColors.canvas,
      body: SafeArea(
        bottom: isVictory,
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: LqColors.canvas,
                border: Border(bottom: BorderSide(color: LqColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        key: const Key('authentic-lesson-close'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: LqColors.ink,
                        ),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      Expanded(
                        child: Text(
                          lesson.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: LqColors.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: 16.w),
                        child: Text(
                          '${pos + 1}/${available.length}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: LqColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Semantics(
                    label:
                        'Stage ${pos + 1} of ${available.length}: ${_stages[current]}',
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 6.h),
                      child: LqProgress(
                        value: (pos + 1) / available.length,
                        height: 14,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 16.w,
                      bottom: 8.h,
                    ),
                    child: Text(
                      _stages[current],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: LqColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isVictory
                  ? LessonCompleteWidget(
                      totalXP: xp,
                      accuracy: 0,
                      totalQuestions: 0,
                      timeTaken: elapsed,
                      language: language,
                      practisedWords: vocab.map((v) => v.word).toList(),
                      onContinue: next,
                      onPracticeAgain: hasRetention
                          ? () {
                              final target = available.contains(8)
                                  ? 8
                                  : available[available.length - 2];
                              stageIndex.value = target;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (pageController.hasClients) {
                                  pageController.jumpToPage(target);
                                }
                              });
                            }
                          : null,
                    )
                  : PageView(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        AuthenticOpeningStage(
                          lesson: lesson,
                          language: language,
                          stageNames: [
                            for (final i in available) _stages[i],
                          ],
                        ),
                        hasDialogue || hasContextVideo
                            ? AuthenticDialogueStage(
                                lesson: lesson,
                                language: language,
                              )
                            : const SizedBox.shrink(),
                        vocab.isNotEmpty
                            ? AuthenticVocabStage(
                                vocab: vocab,
                                language: language,
                                onNeedsContinue: (v) => reportContinue(2, v),
                              )
                            : const SizedBox.shrink(),
                        vocab.isNotEmpty
                            ? AuthenticPronunciationStage(
                                vocab: vocab,
                                language: language,
                              )
                            : const SizedBox.shrink(),
                        AuthenticGrammarStage(
                          lesson: lesson,
                          language: language,
                          onNeedsContinue: (v) => reportContinue(4, v),
                        ),
                        hasPractice
                            ? LessonGuidedPracticeStage(
                                lesson: lesson,
                                language: language,
                                unitQuiz: unitQuiz,
                                onNeedsContinue: (v) => reportContinue(5, v),
                              )
                            : const SizedBox.shrink(),
                        AuthenticAiStage(lesson: lesson, language: language),
                        hasCulture
                            ? AuthenticCultureStage(
                                note: cultureNote,
                                language: language,
                                vocab: vocab,
                              )
                            : const SizedBox.shrink(),
                        hasRetention
                            ? LessonRetentionStage(
                                lesson: lesson,
                                language: language,
                              )
                            : const SizedBox.shrink(),
                        const SizedBox.shrink(),
                      ],
                    ),
            ),
            if (!isVictory &&
                (stageContinue.value[current] ??
                    !(current == 5 ||
                        current == 4 ||
                        (current == 2 && vocab.length >= 2))))
              Container(
                decoration: const BoxDecoration(
                  color: LqColors.canvas,
                  border: Border(top: BorderSide(color: LqColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: SizedBox(
                      width: double.infinity,
                      child: LqButton(
                        label: current == 0
                            ? 'Start lesson'
                            : (isLastBeforeVictory
                                  ? 'Finish lesson'
                                  : 'Continue'),
                        onPressed: next,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

int mathMax0(int v) => v < 0 ? 0 : v;
