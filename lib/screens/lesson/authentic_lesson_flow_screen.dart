import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/screens/games/tone_trainer_game.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_screen_enhanced.dart';
import 'package:lingafriq/screens/lesson/lesson_flow_stages.dart';
import 'package:lingafriq/screens/lesson/widgets/lesson_complete_widget.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/screens/learning/lesson_recap_screen.dart';
import 'package:lingafriq/services/audio/tts_prefetch_service.dart';
import 'package:lingafriq/services/content/bundled_lesson_content_service.dart';
import 'package:lingafriq/widgets/content/vocab_audio_controls.dart';

/// Blueprint §39 — ten-stage authentic lesson flow from bundled curriculum.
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
    final practiceScore = useState<double?>(null);
    final bundled = BundledLessonContentService.fromCurriculumLesson(lesson);
    final vocab = lesson.vocabObjects;
    final dialogue = lesson.dialogue;
    final grammar = lesson.grammar ?? const <String>[];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isVictory = stageIndex.value >= _stages.length - 1;

    // Prefetch authentic-accent audio for vocab + dialogue on first build so
    // the user's first tap on "▶" plays instantly. Best-effort.
    useEffect(() {
      () async {
        final vocabTexts = vocab
            .map((v) => v.word.trim())
            .where((t) => t.isNotEmpty)
            .toList();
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

    void next() {
      if (isVictory) {
        ref
            .read(curriculumProvider.notifier)
            .markLessonComplete(language, level, lesson.id);
        LessonRecapSession.record(
          LessonRecapData(
            title: lesson.title,
            words: vocab
                .map((CurriculumVocab v) => v.word.trim())
                .where((String w) => w.isNotEmpty)
                .toList(),
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const LessonRecapScreen(useLastFinishedLesson: true),
          ),
        ).then((_) {
          if (context.mounted) Navigator.pop(context, true);
        });
        return;
      }
      stageIndex.value++;
      pageController.animateToPage(
        stageIndex.value,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    }

    return Scaffold(
      backgroundColor: LqColors.canvas,
      body: SafeArea(
        bottom: isVictory,
        child: Column(
          children: [
            // Same white lesson shell as LessonFlowScreen (Home v3 style).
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
                      SizedBox(width: 16.w),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 16.w,
                      bottom: 6.h,
                    ),
                    child: Text(
                      'Stage ${stageIndex.value + 1}/${_stages.length}: ${_stages[stageIndex.value]}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: LqColors.muted,
                      ),
                    ),
                  ),
                  Semantics(
                    label:
                        'Stage ${stageIndex.value + 1} of ${_stages.length}: ${_stages[stageIndex.value]}',
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
                      child: Row(
                        children: List.generate(_stages.length, (index) {
                          final filled = index <= stageIndex.value;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: index == _stages.length - 1 ? 0 : 4,
                              ),
                              child: AnimatedContainer(
                                duration: lqMotion(context, 300),
                                height: 8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: filled
                                      ? LqColors.accent
                                      : LqColors.track,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isVictory
                  ? LessonCompleteWidget(
                      totalXP: 0,
                      accuracy: practiceScore.value ?? 0,
                      totalQuestions: practiceScore.value == null ? 0 : 1,
                      timeTaken: (lesson.durationMin ?? 0) * 60,
                      onContinue: next,
                    )
                  : PageView(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _stageCard(
                          isDark,
                          _stages[0],
                          lesson.objective ?? lesson.title,
                          'Work through the items stored on this lesson. Missing stages stay empty.',
                        ),
                        _stageCard(
                          isDark,
                          _stages[1],
                          dialogue?.notes ??
                              dialogue?.culturalContext ??
                              lesson.title,
                          _dialogueText(dialogue).isEmpty
                              ? 'This lesson has no dialogue stored.'
                              : _dialogueText(dialogue),
                        ),
                        _vocabStage(vocab),
                        _pronunciationStage(context, vocab),
                        _stageCard(
                          isDark,
                          _stages[4],
                          lesson.objective ?? 'Grammar in context',
                          grammar.isEmpty
                              ? 'This lesson has no grammar notes stored.'
                              : grammar.join('\n'),
                        ),
                        LessonGuidedPracticeStage(
                          lesson: lesson,
                          language: language,
                          unitQuiz: unitQuiz,
                        ),
                        _aiStage(context, ref),
                        _culturalStage(context, isDark, bundled, dialogue),
                        LessonRetentionStage(
                          lesson: lesson,
                          language: language,
                        ),
                        const SizedBox.shrink(),
                      ],
                    ),
            ),
            if (!isVictory)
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
                        label: stageIndex.value >= _stages.length - 2
                            ? 'Finish lesson'
                            : 'Continue',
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

  Widget _stageCard(bool isDark, String title, String headline, String body) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: _LqStageCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12.h),
            Text(
              headline,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12.h),
            Text(body, style: TextStyle(fontSize: 15.sp, height: 1.4)),
          ],
        ),
      ),
    );
  }

  String _dialogueText(CurriculumDialogue? d) {
    if (d == null) return '';
    return d.script
        .map((line) {
          final speaker = line['speaker'] ?? 'A';
          final text = line['text'] ?? '';
          final tr = line['translation'] ?? '';
          return '$speaker: $text${tr.isNotEmpty ? ' — $tr' : ''}';
        })
        .join('\n');
  }

  Widget _vocabStage(List<CurriculumVocab> vocab) {
    if (vocab.isEmpty) {
      return const Center(child: Text('This lesson has no vocabulary stored.'));
    }
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: vocab.length,
      itemBuilder: (_, i) {
        final v = vocab[i];
        return Card(
          elevation: 0,
          color: LqColors.canvas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: LqColors.border, width: 1.5),
          ),
          margin: EdgeInsets.only(bottom: 10.h),
          child: ListTile(
            title: Text(
              v.word,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.sp),
            ),
            subtitle: Text(v.meaning),
            trailing: VocabAudioControls(
              language: language,
              text: v.word,
              compact: true,
            ),
          ),
        );
      },
    );
  }

  Widget _pronunciationStage(
    BuildContext context,
    List<CurriculumVocab> vocab,
  ) {
    if (vocab.isEmpty) {
      return const Center(
        child: Text('This lesson has no pronunciation item stored.'),
      );
    }
    final word = vocab.first.word;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Repeat after Polie', style: TextStyle(fontSize: 18.sp)),
            SizedBox(height: 16.h),
            Text(
              word,
              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            VocabAudioControls(language: language, text: word),
            SizedBox(height: 24.h),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ToneTrainerGame(
                      language: language,
                      onBack: () => Navigator.pop(context),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.graphic_eq),
              label: const Text('Open Tone Trainer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _culturalStage(
    BuildContext context,
    bool isDark,
    Map<String, dynamic>? bundled,
    CurriculumDialogue? dialogue,
  ) {
    final body =
        lesson.culturalNotes ??
        bundled?['cultural_notes']?.toString() ??
        dialogue?.culturalContext ??
        'This lesson has no culture note stored.';
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _stages[7],
            style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),
          _LqStageCard(
            child: Text(body, style: TextStyle(fontSize: 15.sp, height: 1.4)),
          ),
          SizedBox(height: 16.h),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CultureMagazineScreenEnhanced(
                    initialFilterLanguage: language,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Read in Culture Magazine'),
          ),
        ],
      ),
    );
  }

  Widget _aiStage(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Practice with Polie in character.'),
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PolieWorkspaceScreen(
                      sourceLanguage: 'English',
                      targetLanguage: language,
                      initialMode: PolieMode.roleplay,
                      initialRoleplayScene:
                          lesson.polieRoleplayPrompt ?? lesson.objective,
                      conversationOnly: false,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.forum_outlined),
              label: const Text('Open LingAI roleplay'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Flat white card with a light border, matching the lesson/quiz cards.
class _LqStageCard extends StatelessWidget {
  const _LqStageCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: LqColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      child: child,
    );
  }
}
