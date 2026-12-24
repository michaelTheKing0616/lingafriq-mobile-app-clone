import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/widgets/content/vocab_audio_controls.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/screens/quiz/interactive/interactive_practice.dart';

/// MCQ built from flashcard strings (`word — meaning`) and lesson vocab.
class LessonMcqItem {
  final String prompt;
  final String correct;
  final List<String> options;

  const LessonMcqItem({
    required this.prompt,
    required this.correct,
    required this.options,
  });
}

List<LessonMcqItem> mcqsFromUnitQuiz(List<CurriculumMcqItem> unitQuiz) {
  return unitQuiz
      .where(
        (q) =>
            q.question.isNotEmpty &&
            q.options.length >= 2 &&
            q.answer.isNotEmpty,
      )
      .map(
        (q) => LessonMcqItem(
          prompt: q.question,
          correct: q.answer,
          options: List<String>.from(q.options),
        ),
      )
      .toList();
}

List<LessonMcqItem> buildLessonMcqs(
  CurriculumLesson lesson, {
  List<CurriculumMcqItem> unitQuiz = const [],
  int max = 4,
}) {
  final fromUnit = mcqsFromUnitQuiz(unitQuiz);
  if (fromUnit.isNotEmpty) {
    return fromUnit.take(max).toList();
  }

  final rng = Random(lesson.id.hashCode);
  final meanings = lesson.vocabObjects
      .map((v) => v.meaning)
      .where((m) => m.isNotEmpty)
      .toList();
  final items = <LessonMcqItem>[];

  for (final raw
      in lesson.exercises
          .where((e) => e.type == 'flashcards')
          .expand((e) => e.items)
          .take(max)) {
    final parts = raw.split(' — ');
    if (parts.length < 2) continue;
    final word = parts.first.trim();
    final meaning = parts.sublist(1).join(' — ').trim();
    if (word.isEmpty || meaning.isEmpty) continue;
    final pool = meanings.where((m) => m != meaning).toList()..shuffle(rng);
    final distractors = pool.take(3).toList();
    if (distractors.isEmpty) continue;
    final options = [meaning, ...distractors]..shuffle(rng);
    items.add(
      LessonMcqItem(
        prompt: 'What does "$word" mean?',
        correct: meaning,
        options: options,
      ),
    );
  }

  if (items.isEmpty && lesson.vocabObjects.isNotEmpty) {
    for (final v in lesson.vocabObjects.take(max)) {
      final pool = meanings.where((m) => m != v.meaning).toList()..shuffle(rng);
      final distractors = pool.take(3).toList();
      if (distractors.isEmpty) continue;
      final options = [v.meaning, ...distractors]..shuffle(rng);
      items.add(
        LessonMcqItem(
          prompt: 'What does "${v.word}" mean?',
          correct: v.meaning,
          options: options,
        ),
      );
    }
  }
  return items;
}

/// Guided practice: interactive MCQ from bundled lesson data.
class LessonGuidedPracticeStage extends StatefulWidget {
  const LessonGuidedPracticeStage({
    super.key,
    required this.lesson,
    required this.language,
    this.unitQuiz = const [],
    this.onNeedsContinue,
  });

  final CurriculumLesson lesson;
  final String language;
  final List<CurriculumMcqItem> unitQuiz;

  /// Continue shows only after the last question has been checked.
  final ValueChanged<bool>? onNeedsContinue;

  @override
  State<LessonGuidedPracticeStage> createState() =>
      _LessonGuidedPracticeStageState();
}

class _LessonGuidedPracticeStageState extends State<LessonGuidedPracticeStage> {
  late final List<LessonMcqItem> _items;
  int _index = 0;
  String? _selected;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _items = buildLessonMcqs(widget.lesson, unitQuiz: widget.unitQuiz);
  }

  void _check() {
    if (_selected == null) return;
    setState(() => _checked = true);
  }

  void _next() {
    if (_index >= _items.length - 1) return;
    setState(() {
      _index++;
      _selected = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_index];
    final correct = _checked && _selected == item.correct;
    final last = _index >= _items.length - 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onNeedsContinue?.call(_checked && last);
    });
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose the right answer',
                      style: lqText(20, weight: FontWeight.w800),
                    ),
                  ),
                  LqPill(
                    text: '${_index + 1} of ${_items.length}',
                    color: LqColors.warmTint,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  color: LqColors.canvas,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LqColors.border, width: 2),
                ),
                child: Text(
                  item.prompt,
                  style: lqText(19, weight: FontWeight.w700),
                ),
              ),
              SizedBox(height: 16.h),
              ...item.options.asMap().entries.map((entry) {
                final opt = entry.value;
                final selected = _selected == opt;
                final isCorrect = opt == item.correct;
                var state = LqTileState.idle;
                if (_checked) {
                  if (isCorrect) {
                    state = LqTileState.correct;
                  } else if (selected) {
                    state = LqTileState.wrong;
                  } else {
                    state = LqTileState.muted;
                  }
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: LqTactile(
                    selected: selected && !_checked,
                    state: state,
                    onTap: _checked
                        ? null
                        : () => setState(() => _selected = opt),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected || (_checked && isCorrect)
                                ? LqColors.accentTint
                                : LqColors.slot,
                          ),
                          child: Text(
                            String.fromCharCode(65 + entry.key),
                            style: lqText(14, weight: FontWeight.w800),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            opt,
                            style: lqText(17, weight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        if (_checked)
          LqFeedbackSheet(
            verdict: LqVerdict(
              correct: correct,
              correctAnswer: item.correct,
              why: '“${item.prompt.replaceAll('What does "', '').replaceAll('" mean?', '')}” means “${item.correct}”.',
            ),
            actions: last
                ? SizedBox(height: 14.h)
                : Padding(
                    padding: EdgeInsets.all(16.w),
                    child: LqButton(label: 'Next question', onPressed: _next),
                  ),
          )
        else
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LqColors.border)),
            ),
            padding: EdgeInsets.all(16.w),
            child: SizedBox(
              width: double.infinity,
              child: LqButton(
                label: 'Check',
                onPressed: _selected == null ? null : _check,
              ),
            ),
          ),
      ],
    );
  }
}

/// Retention flashcards with reveal + audio.
class LessonRetentionStage extends StatefulWidget {
  const LessonRetentionStage({
    super.key,
    required this.lesson,
    required this.language,
  });

  final CurriculumLesson lesson;
  final String language;

  @override
  State<LessonRetentionStage> createState() => _LessonRetentionStageState();
}

class _LessonRetentionStageState extends State<LessonRetentionStage> {
  final Set<int> _revealed = {};

  List<String> get _cards => widget.lesson.exercises
      .where((e) => e.type == 'flashcards')
      .expand((e) => e.items)
      .toList();

  List<(String, String)> get _pairs {
    final out = <(String, String)>[];
    for (final raw in _cards) {
      final parts = raw.split(' — ');
      final word = parts.first.trim();
      final meaning = parts.length > 1
          ? parts.sublist(1).join(' — ').trim()
          : '';
      if (word.isNotEmpty && !out.any((p) => p.$1 == word)) {
        out.add((word, meaning));
      }
    }
    for (final v in widget.lesson.vocabObjects) {
      if (v.word.trim().isNotEmpty && !out.any((p) => p.$1 == v.word.trim())) {
        out.add((v.word.trim(), v.meaning.trim()));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final pairs = _pairs;
    if (pairs.isEmpty) return const SizedBox.shrink();
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        Row(
          children: [
            const LingAiMascot(pose: LingAiMascotPose.determined, size: 72),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Retention challenge',
                    style: lqText(20, weight: FontWeight.w800),
                  ),
                  Text(
                    'Remember the meaning? Tap a card to check.',
                    style: lqText(14, color: LqColors.muted),
                  ),
                ],
              ),
            ),
            LqPill(
              text: '${_revealed.length} of ${pairs.length}',
              color: LqColors.warmTint,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _InteractivePracticeCard(
          lesson: widget.lesson,
          language: widget.language,
        ),
        for (var i = 0; i < pairs.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: LqTactile(
              state: _revealed.contains(i)
                  ? LqTileState.correct
                  : LqTileState.idle,
              onTap: () => setState(() => _revealed.add(i)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pairs[i].$1,
                          style: lqText(19, weight: FontWeight.w800),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _revealed.contains(i)
                              ? pairs[i].$2
                              : 'Tap to reveal meaning',
                          style: lqText(
                            14,
                            weight: FontWeight.w600,
                            color: _revealed.contains(i)
                                ? LqColors.ink
                                : LqColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_revealed.contains(i))
                    VocabAudioControls(
                      language: widget.language,
                      text: pairs[i].$1,
                      compact: true,
                    )
                  else
                    const Icon(
                      Icons.touch_app_outlined,
                      color: LqColors.muted,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Entry to the interactive Practice round (picture quizzes, word bank,
/// matching, listening, speaking and more) built from this lesson's words.
class _InteractivePracticeCard extends StatelessWidget {
  const _InteractivePracticeCard({required this.lesson, required this.language});

  final CurriculumLesson lesson;
  final String language;

  List<PracticePair> get _pairs {
    final out = <PracticePair>[];
    for (final v in lesson.vocabObjects) {
      out.add(PracticePair(v.word, v.meaning, example: v.example));
    }
    for (final raw in lesson.exercises
        .where((e) => e.type == 'flashcards')
        .expand((e) => e.items)) {
      final parts = raw.split(' — ');
      if (parts.length < 2) continue;
      out.add(
        PracticePair(
          parts.first.trim(),
          parts.sublist(1).join(' — ').trim(),
        ),
      );
    }
    return out;
  }

  List<PracticeLine> get _lines => [
    for (final l in lesson.dialogue?.script ?? const <Map<String, String>>[])
      PracticeLine(
        l['speaker'] ?? 'A',
        l['text'] ?? '',
        l['translation'] ?? '',
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('lesson-interactive-practice'),
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: LqColors.goldTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LqColors.gold, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Interactive Practice',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: LqColors.ink,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Picture quizzes, word bank, matching, listening and speaking.',
            style: TextStyle(fontSize: 14.sp, color: LqColors.muted),
          ),
          SizedBox(height: 12.h),
          LqButton(
            label: 'Start Practice',
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => InteractivePracticeScreen(
                  language: language,
                  vocab: _pairs,
                  dialogue: _lines,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
