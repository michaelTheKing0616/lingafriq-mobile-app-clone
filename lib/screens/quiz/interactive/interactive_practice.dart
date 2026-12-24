import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/services/content/curriculum_audio_service.dart';

import 'practice_exercise_views.dart';
import 'picture_vocab.dart';

/// A word in the language being learned with its English meaning, taken
/// from the lesson's own content.
class PracticePair {
  const PracticePair(this.word, this.meaning, {this.example});
  final String word;
  final String meaning;
  final String? example;
}

class PracticeLine {
  const PracticeLine(this.speaker, this.text, this.translation);
  final String speaker;
  final String text;
  final String translation;
}

/// Plays a phrase (normal or slow). Injected so tests and previews stay silent.
typedef PracticeSpeak = Future<void> Function(String text, {bool slow});

enum PracticeStyle {
  pictureChoice('Picture quiz', 'Line art: pick what it is called'),
  pictureBuild('Build the word', 'Line art + letter wheel'),
  imageChoice('Image choice', 'Duolingo-style picture tiles'),
  wordBank('Word bank', 'Duolingo-style chips + underlined slots'),
  matchPairs('Match the pairs', 'Tap a word and its meaning'),
  listenChoose('Listen and choose', 'Audio + answer cards'),
  trueFalse('True or false', 'Busuu-style media + True/False'),
  fillBlank('Fill in the blank', 'Pick the missing word'),
  flashcard('Flashcards', 'Quizlet-style flip + rating'),
  speak('Speaking drill', 'Speak-style phrase + audio strip'),
  speakPhoto('Speak about the picture', 'Babbel-style photo prompt'),
  dialogue('Dialogue', 'Duolingo bubbles, Babbel reply bar'),
  nativeClip('Native clip', 'Memrise-style clip + phrase pills'),
  roleplay('Roleplay tasks', 'ELSA-style task checklist'),
  teachCheck('Learn and check', 'Brilliant-style teach + instant XP'),
  choiceCheck('Choose and check', 'Khan-style radio choices');

  const PracticeStyle(this.title, this.reference);
  final String title;
  final String reference;
}

class PracticeExercise {
  const PracticeExercise(this.style, this.data);
  final PracticeStyle style;
  final Map<String, Object?> data;
}

String _norm(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// Builds the interactive Practice round for a lesson from its own words and
/// dialogue. Styles whose content is missing are skipped (sensible fallback:
/// the round simply uses the styles the content supports).
List<PracticeExercise> buildPracticeRound({
  required String language,
  required List<PracticePair> vocab,
  List<PracticeLine> dialogue = const [],
  int seed = 7,
}) {
  final rng = math.Random(seed);
  final pairs = <PracticePair>[];
  final seen = <String>{};
  for (final p in vocab) {
    final w = p.word.trim(), m = p.meaning.trim();
    if (w.isEmpty || m.isEmpty || m.toLowerCase() == 'core phrase') continue;
    if (!seen.add(_norm(w))) continue;
    pairs.add(PracticePair(w, m, example: p.example));
  }
  final pics = pictureWordsFor(language);
  final lessonWords = {for (final p in pairs) _norm(p.word)};
  // Pictures whose word appears in this lesson come first.
  final picEntries = pics.entries.toList()
    ..sort((a, b) {
      final ai = lessonWords.contains(_norm(a.value)) ? 0 : 1;
      final bi = lessonWords.contains(_norm(b.value)) ? 0 : 1;
      return ai.compareTo(bi);
    });
  final out = <PracticeExercise>[];

  List<String> distractors(String correct, Iterable<String> pool, int n) {
    final list = pool.where((x) => _norm(x) != _norm(correct)).toSet().toList()
      ..shuffle(rng);
    return list.take(n).toList();
  }

  List<String> shuffled(Iterable<String> xs) => xs.toList()..shuffle(rng);

  // 1. Line-art picture quiz: pick what the picture is called.
  if (picEntries.isNotEmpty) {
    final e = picEntries.first;
    final options = shuffled([
      e.value,
      ...distractors(e.value, pics.values, 3),
    ]);
    if (options.length >= 2) {
      out.add(
        PracticeExercise(PracticeStyle.pictureChoice, {
          'concept': e.key,
          'answer': e.value,
          'options': options,
        }),
      );
    }
  }

  // 2. Line-art picture + letter wheel: build what the picture is called.
  final buildPic = picEntries.length > 1 ? picEntries[1] : null;
  if (buildPic != null) {
    final word = buildPic.value;
    final letters = word.replaceAll(' ', '').characters.toList();
    if (letters.length >= 2 && letters.length <= 12) {
      final extra = 'aeiounrskmty'.characters
          .where((c) => !letters.contains(c))
          .take(math.max(0, 10 - letters.length))
          .toList();
      out.add(
        PracticeExercise(PracticeStyle.pictureBuild, {
          'concept': buildPic.key,
          'answer': word,
          'letters': shuffled([...letters, ...extra]),
        }),
      );
    }
  }

  if (pairs.isEmpty) return out;

  final meanings = pairs.map((p) => p.meaning).toList();
  final words = pairs.map((p) => p.word).toList();
  PracticePair at(int i) => pairs[i % pairs.length];

  // 3. Duolingo-style image multiple choice (line-art tiles).
  if (picEntries.length >= 2) {
    final target = picEntries.length > 2 ? picEntries[2] : picEntries.first;
    final tiles = [target, ...picEntries.where((e) => e.key != target.key)]
        .take(4)
        .toList()
      ..shuffle(rng);
    out.add(
      PracticeExercise(PracticeStyle.imageChoice, {
        'prompt': target.value,
        'answer': target.key,
        'tiles': [for (final t in tiles) t.key],
      }),
    );
  }

  // 4. Word bank: translate the phrase by tapping chips into underlined slots.
  {
    final p = at(0);
    final tokens = p.word.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final pool = <String>[...tokens];
    for (final other in words.skip(1)) {
      for (final t in other.split(RegExp(r'\s+'))) {
        if (pool.length >= tokens.length + 3) break;
        if (t.isNotEmpty && !pool.contains(t)) pool.add(t);
      }
    }
    out.add(
      PracticeExercise(PracticeStyle.wordBank, {
        'prompt': p.meaning,
        'tokens': tokens,
        'bank': shuffled(pool),
      }),
    );
  }

  // 5. Matching pairs.
  if (pairs.length >= 2) {
    final set = pairs.take(4).toList();
    out.add(
      PracticeExercise(PracticeStyle.matchPairs, {
        'pairs': [for (final p in set) [p.word, p.meaning]],
        'left': shuffled(set.map((p) => p.word)),
        'right': shuffled(set.map((p) => p.meaning)),
      }),
    );
  }

  // 6. Listen and choose.
  if (pairs.length >= 2) {
    final p = at(1);
    out.add(
      PracticeExercise(PracticeStyle.listenChoose, {
        'audio': p.word,
        'answer': p.meaning,
        'options': shuffled([p.meaning, ...distractors(p.meaning, meanings, 3)]),
      }),
    );
  }

  // 7. True / false with a line-art picture when available.
  {
    final truth = rng.nextBool();
    if (picEntries.isNotEmpty) {
      final e = picEntries[rng.nextInt(picEntries.length)];
      final shown = truth
          ? e.value
          : (distractors(e.value, pics.values, 1).firstOrNull ?? e.value);
      out.add(
        PracticeExercise(PracticeStyle.trueFalse, {
          'concept': e.key,
          'shown': shown,
          'answer': _norm(shown) == _norm(e.value),
          'truth': e.value,
        }),
      );
    } else if (pairs.length >= 2) {
      final p = at(2);
      final shown = truth
          ? p.meaning
          : (distractors(p.meaning, meanings, 1).firstOrNull ?? p.meaning);
      out.add(
        PracticeExercise(PracticeStyle.trueFalse, {
          'word': p.word,
          'shown': shown,
          'answer': _norm(shown) == _norm(p.meaning),
          'truth': p.meaning,
        }),
      );
    }
  }

  // 8. Fill in the blank.
  {
    final multi = pairs.where((p) => p.word.trim().contains(' ')).toList();
    if (multi.isNotEmpty && pairs.length >= 2) {
      final p = multi.first;
      final tokens = p.word.split(RegExp(r'\s+'));
      final idx = tokens.length - 1;
      final answer = tokens[idx];
      final pool = words
          .expand((w) => w.split(RegExp(r'\s+')))
          .where((t) => t.isNotEmpty);
      out.add(
        PracticeExercise(PracticeStyle.fillBlank, {
          'tokens': tokens,
          'blank': idx,
          'answer': answer,
          'meaning': p.meaning,
          'options': shuffled([answer, ...distractors(answer, pool, 2)]),
        }),
      );
    } else if (pairs.length >= 2) {
      final p = at(0);
      out.add(
        PracticeExercise(PracticeStyle.fillBlank, {
          'tokens': [p.word],
          'blank': 0,
          'answer': p.word,
          'meaning': p.meaning,
          'sentenceMeaning': true,
          'options': shuffled([p.word, ...distractors(p.word, words, 2)]),
        }),
      );
    }
  }

  // 9. Flashcard flip.
  {
    final p = at(2);
    out.add(
      PracticeExercise(PracticeStyle.flashcard, {
        'word': p.word,
        'meaning': p.meaning,
      }),
    );
  }

  // 10. Speaking drill.
  {
    final p = at(0);
    out.add(
      PracticeExercise(PracticeStyle.speak, {
        'word': p.word,
        'meaning': p.meaning,
      }),
    );
  }

  // 11. Photo-style speaking prompt (line art stands in for the photo).
  if (picEntries.isNotEmpty) {
    final e = picEntries.last;
    out.add(
      PracticeExercise(PracticeStyle.speakPhoto, {
        'concept': e.key,
        'word': e.value,
      }),
    );
  }

  final lines = dialogue
      .where((l) => l.text.trim().isNotEmpty)
      .toList(growable: false);

  // 12. Dialogue bubbles with a single reply bar.
  if (lines.length >= 2) {
    final reply = lines[1];
    final tokens = reply.text.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final pool = <String>[...tokens];
    for (final l in lines) {
      for (final t in l.text.split(RegExp(r'\s+'))) {
        if (pool.length >= tokens.length + 2) break;
        if (t.isNotEmpty && !pool.contains(t)) pool.add(t);
      }
    }
    out.add(
      PracticeExercise(PracticeStyle.dialogue, {
        'lines': [
          for (final l in lines.take(3)) [l.speaker, l.text, l.translation],
        ],
        'replyIndex': 1,
        'tokens': tokens,
        'bank': shuffled(pool),
      }),
    );
  }

  // 13. Native clip with phrase pills.
  {
    final pills = lines.isNotEmpty
        ? [for (final l in lines.take(3)) [l.text, l.translation]]
        : [for (final p in pairs.take(3)) [p.word, p.meaning]];
    out.add(PracticeExercise(PracticeStyle.nativeClip, {'pills': pills}));
  }

  // 14. Roleplay task checklist.
  {
    final tasks = lines.length >= 2
        ? [for (final l in lines.take(3)) l.text]
        : [for (final p in pairs.take(3)) p.word];
    out.add(
      PracticeExercise(PracticeStyle.roleplay, {
        'scene': lines.isNotEmpty ? 'Have this conversation' : 'Say each phrase',
        'tasks': tasks,
      }),
    );
  }

  // 15. Teach with instant check.
  {
    final p = at(1);
    if (pairs.length >= 2) {
      out.add(
        PracticeExercise(PracticeStyle.teachCheck, {
          'word': p.word,
          'meaning': p.meaning,
          'example': p.example,
          'options': shuffled([
            p.meaning,
            ...distractors(p.meaning, meanings, 2),
          ]),
        }),
      );
    }
  }

  // 16. Khan-style radio choices.
  if (pairs.length >= 2) {
    final p = at(3);
    out.add(
      PracticeExercise(PracticeStyle.choiceCheck, {
        'prompt': p.word,
        'answer': p.meaning,
        'options': shuffled([p.meaning, ...distractors(p.meaning, meanings, 3)]),
      }),
    );
  }
  return out;
}

/// Full-screen interactive Practice round (white Home v3 shell).
class InteractivePracticeScreen extends ConsumerStatefulWidget {
  const InteractivePracticeScreen({
    super.key,
    required this.language,
    required this.vocab,
    this.dialogue = const [],
    this.title = 'Practice',
    this.speak,
    this.only,
    this.childMode = false,
  });

  final String language;
  final List<PracticePair> vocab;
  final List<PracticeLine> dialogue;
  final String title;
  final PracticeSpeak? speak;

  /// Show only these styles (used for previews).
  final List<PracticeStyle>? only;

  /// Child-safe mode: no failure counts, "Practice to keep going".
  final bool childMode;

  @override
  ConsumerState<InteractivePracticeScreen> createState() =>
      _InteractivePracticeScreenState();
}

class _InteractivePracticeScreenState
    extends ConsumerState<InteractivePracticeScreen> {
  late List<PracticeExercise> _items;
  int _index = 0;
  int _correct = 0;
  int _mistakes = 0;
  int _xp = 0;
  LqVerdict? _verdict;
  bool _canCheck = false;
  bool Function()? _grader;
  int _attempt = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final all = buildPracticeRound(
      language: widget.language,
      vocab: widget.vocab,
      dialogue: widget.dialogue,
    );
    _items = widget.only == null
        ? all
        : [
            for (final s in widget.only!)
              ...all.where((e) => e.style == s).take(1),
          ];
  }

  Future<void> _speak(String text, {bool slow = false}) async {
    if (widget.speak != null) return widget.speak!(text, slow: slow);
    try {
      await ref
          .read(curriculumAudioServiceProvider)
          .speakPhrase(language: widget.language, text: text, slow: slow);
    } catch (_) {}
  }

  void _register(bool Function() grader, bool ready) {
    _grader = grader;
    if (ready != _canCheck && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _canCheck = ready);
      });
    }
  }

  void _auto(bool correct, {String? answer, String? why}) {
    if (_verdict != null) return;
    setState(() {
      _verdict = LqVerdict(correct: correct, correctAnswer: answer, why: why);
      if (correct) {
        _correct++;
        _xp += 10;
      } else {
        _mistakes++;
      }
    });
  }

  void _check() {
    final g = _grader;
    if (g == null) return;
    final ok = g();
    final ex = _items[_index];
    setState(() {
      _verdict = LqVerdict(
        correct: ok,
        correctAnswer: ok ? null : _answerText(ex),
        why: ok ? null : _whyText(ex),
      );
      if (ok) {
        _correct++;
        _xp += 10;
      } else {
        _mistakes++;
      }
    });
  }

  String? _answerText(PracticeExercise ex) {
    final d = ex.data;
    switch (ex.style) {
      case PracticeStyle.wordBank:
      case PracticeStyle.dialogue:
        return (d['tokens'] as List).join(' ');
      case PracticeStyle.pictureBuild:
      case PracticeStyle.fillBlank:
      case PracticeStyle.pictureChoice:
      case PracticeStyle.listenChoose:
      case PracticeStyle.choiceCheck:
        return d['answer'] as String?;
      case PracticeStyle.imageChoice:
        return d['prompt'] as String?;
      case PracticeStyle.teachCheck:
        return d['meaning'] as String?;
      default:
        return null;
    }
  }

  String? _whyText(PracticeExercise ex) {
    final d = ex.data;
    switch (ex.style) {
      case PracticeStyle.pictureChoice:
      case PracticeStyle.pictureBuild:
        return 'The picture shows "${d['concept']}".';
      case PracticeStyle.wordBank:
        return 'The phrase means "${d['prompt']}".';
      case PracticeStyle.imageChoice:
        return 'Look for the drawing of "${d['answer']}".';
      default:
        return null;
    }
  }

  void _retry() {
    setState(() {
      _verdict = null;
      _canCheck = false;
      _attempt++;
    });
  }

  void _next() {
    if (_index >= _items.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _verdict = null;
      _canCheck = false;
      _grader = null;
    });
  }

  bool _selfGraded(PracticeStyle s) =>
      s == PracticeStyle.matchPairs ||
      s == PracticeStyle.flashcard ||
      s == PracticeStyle.speak ||
      s == PracticeStyle.speakPhoto ||
      s == PracticeStyle.nativeClip ||
      s == PracticeStyle.roleplay ||
      s == PracticeStyle.trueFalse;

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        backgroundColor: LqColors.canvas,
        appBar: AppBar(
          backgroundColor: LqColors.canvas,
          foregroundColor: LqColors.ink,
          elevation: 0,
          title: Text(widget.title),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'This lesson has no words stored for Practice yet.',
              textAlign: TextAlign.center,
              style: lqText(16, color: LqColors.muted),
            ),
          ),
        ),
      );
    }
    if (_finished) return _summary();
    final ex = _items[_index];
    final v = _verdict;
    return Scaffold(
      backgroundColor: LqColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close Practice',
                    icon: const Icon(Icons.close_rounded, color: LqColors.muted),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: LqProgress(value: (_index + (v != null ? 1 : 0)) / _items.length),
                  ),
                  const SizedBox(width: 12),
                  LqPill(
                    text: widget.childMode
                        ? 'Practice'
                        : '${_mistakes == 0 ? 5 : math.max(0, 5 - _mistakes)}',
                    icon: widget.childMode
                        ? Icons.fitness_center_rounded
                        : Icons.favorite_rounded,
                    color: LqColors.accentTint,
                    ink: LqColors.accent,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ex.style.title.toUpperCase(),
                      style: lqText(
                        12,
                        weight: FontWeight.w800,
                        color: LqColors.accent,
                      ).copyWith(letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 10),
                    PracticeExerciseView(
                      key: ValueKey('$_index-$_attempt'),
                      exercise: ex,
                      speak: _speak,
                      verdict: v,
                      register: _register,
                      report: _auto,
                    ),
                  ],
                ),
              ),
            ),
            if (v != null)
              LqFeedbackSheet(
                verdict: v,
                actions: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      if (!v.correct) ...[
                        Expanded(
                          child: LqButton(
                            label: 'Try again',
                            outlined: true,
                            onPressed: _retry,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: LqButton(
                          label: _index >= _items.length - 1 ? 'Finish' : 'Continue',
                          onPressed: _next,
                          color: v.correct ? LqColors.gold : LqColors.accent,
                          foreground: v.correct ? LqColors.ink : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (!_selfGraded(ex.style))
              Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: LqColors.border)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: LqButton(
                  label: 'Check',
                  onPressed: _canCheck ? _check : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary() {
    final total = _items.length;
    final acc = total == 0 ? 0 : (_correct / total * 100).round();
    Widget tile(String label, String value, Color c, Color bg) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: LqColors.canvas,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: LqColors.border, width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(value, style: lqText(18, weight: FontWeight.w800, color: c)),
            ),
            const SizedBox(height: 6),
            Text(label, style: lqText(13, color: LqColors.muted)),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: LqColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(Icons.emoji_events_outlined, size: 64, color: LqColors.accent),
              const SizedBox(height: 12),
              Text(
                'Practice complete',
                textAlign: TextAlign.center,
                style: lqText(26, weight: FontWeight.w800),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  tile('XP', '+$_xp', LqColors.ink, LqColors.gold),
                  const SizedBox(width: 10),
                  tile('Accuracy', '$acc%', LqColors.accent, LqColors.accentTint),
                  const SizedBox(width: 10),
                  tile('Exercises', '$total', LqColors.ink, LqColors.warmTint),
                ],
              ),
              const Spacer(),
              LqButton(
                label: 'Done',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
