import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/services/content/curriculum_audio_service.dart';

import 'practice_exercise_views.dart';
import 'picture_vocab.dart';
import 'line_art.dart' show kPictureQuizPhotos;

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

/// One graded exercise result, reported through
/// [InteractivePracticeScreen.onExerciseResult] so spaced-repetition / review
/// services can record word mastery and misses.
class PracticeOutcome {
  const PracticeOutcome({
    required this.style,
    required this.item,
    required this.correct,
    this.review = false,
    this.nearMiss = false,
    this.vocabulary = const [],
  });

  /// Target-language words or phrases saved to the learner's review store.
  final List<PracticePair> vocabulary;

  final PracticeStyle style;

  /// The word, phrase or concept the exercise practised.
  final String item;

  /// Whether the learner's first attempt on this presentation was correct.
  final bool correct;

  /// True when this presentation was a re-queued "Review mistake" item.
  final bool review;

  /// True when a wrong answer differed from the answer only by diacritics.
  final bool nearMiss;
}

/// Result of a finished round, reported through
/// [InteractivePracticeScreen.onRoundComplete].
class PracticeRoundSummary {
  const PracticeRoundSummary({
    required this.outcomes,
    required this.correct,
    required this.total,
    required this.xp,
    required this.bestStreak,
  });

  final List<PracticeOutcome> outcomes;
  final int correct;
  final int total;
  final int xp;
  final int bestStreak;

  /// Items missed on their first attempt (original presentations only).
  List<String> get missedItems => [
    for (final o in outcomes)
      if (!o.correct && !o.review) o.item,
  ];
}

/// Base XP for a correct first attempt.
const int kPracticeBaseXp = 10;

/// Combo bonus on top of [kPracticeBaseXp]: +1 XP from the 3rd consecutive
/// correct first attempt, growing by 1 every 2 further correct answers, capped
/// at +5 so base XP stays the main reward.
int practiceComboBonus(int streak) =>
    streak < 3 ? 0 : math.min(5, 1 + (streak - 3) ~/ 2);

const Map<int, String> _baseLetters = {
  0x00E0: 'a', 0x00E1: 'a', 0x00E2: 'a', 0x00E3: 'a', 0x00E4: 'a', 0x00E5: 'a',
  0x00E8: 'e', 0x00E9: 'e', 0x00EA: 'e', 0x00EB: 'e', 0x1EB9: 'e',
  0x00EC: 'i', 0x00ED: 'i', 0x00EE: 'i', 0x00EF: 'i',
  0x00F2: 'o', 0x00F3: 'o', 0x00F4: 'o', 0x00F5: 'o', 0x00F6: 'o', 0x1ECD: 'o',
  0x00F9: 'u', 0x00FA: 'u', 0x00FB: 'u', 0x00FC: 'u',
  0x00F1: 'n', 0x0144: 'n', 0x01F9: 'n', 0x1E63: 's', 0x00E7: 'c',
  0x1E3F: 'm',
};

/// Lower-cased letters/digits with every diacritic (tone marks, underdots)
/// removed, handling both precomposed (NFC) and decomposed text.
String practiceBaseLetters(String s) {
  final buf = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    if (r >= 0x0300 && r <= 0x036F) continue;
    final mapped = _baseLetters[r];
    if (mapped != null) {
      buf.write(mapped);
    } else {
      buf.writeCharCode(r);
    }
  }
  return buf.toString().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');
}

/// True when [attempt] and [answer] share the same base letters but differ
/// only in diacritics / tone marks.
bool isDiacriticNearMiss(String attempt, String answer) {
  final a = practiceBaseLetters(attempt), b = practiceBaseLetters(answer);
  return a.isNotEmpty && a == b && _norm(attempt) != _norm(answer);
}

int _editDistance(String a, String b) {
  final m = a.runes.toList(), n = b.runes.toList();
  var prev = List<int>.generate(n.length + 1, (j) => j);
  for (var i = 1; i <= m.length; i++) {
    final cur = List<int>.filled(n.length + 1, 0)..[0] = i;
    for (var j = 1; j <= n.length; j++) {
      final cost = m[i - 1] == n[j - 1] ? 0 : 1;
      cur[j] = math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
    }
    prev = cur;
  }
  return prev[n.length];
}

/// How confusable [candidate] is with [correct]: tone/diacritic minimal pairs
/// rank highest, then same length, shared first letter and small edit distance.
int practiceConfusability(String correct, String candidate) {
  final a = _norm(correct), b = _norm(candidate);
  if (a.isEmpty || b.isEmpty) return 0;
  var score = 0;
  final ba = practiceBaseLetters(correct), bb = practiceBaseLetters(candidate);
  if (ba == bb) {
    score += 6;
  } else {
    final d = _editDistance(ba, bb);
    if (d == 1) {
      score += 3;
    } else if (d == 2) {
      score += 1;
    }
  }
  if ((a.runes.length - b.runes.length).abs() <= 1) score += 2;
  if (ba.isNotEmpty && bb.isNotEmpty && ba.runes.first == bb.runes.first) {
    score += 1;
  }
  return score;
}

int _freshSeed() =>
    DateTime.now().microsecondsSinceEpoch ^
    math.Random().nextInt(0x7fffffff) ^
    identityHashCode(Object());

/// Builds the interactive Practice round for a lesson from its own words and
/// dialogue. Styles whose content is missing are skipped (sensible fallback:
/// the round simply uses the styles the content supports).
List<PracticeExercise> buildPracticeRound({
  required String language,
  required List<PracticePair> vocab,
  List<PracticeLine> dialogue = const [],
  int? seed,
}) {
  // Explicit seeds stay fully deterministic (tests, previews); otherwise every
  // session gets a fresh shuffle and a fresh pick of pictures.
  final rng = math.Random(seed ?? _freshSeed());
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
  // Pictures whose word appears in this lesson come first; within each group
  // the order is shuffled so the round does not always open on the same picture.
  final inLesson = pics.entries
      .where((e) => lessonWords.contains(_norm(e.value)))
      .toList()
    ..shuffle(rng);
  final notInLesson = pics.entries
      .where((e) => !lessonWords.contains(_norm(e.value)))
      .toList()
    ..shuffle(rng);
  final picEntries = [...inLesson, ...notInLesson];
  final lessonPicCount = inLesson.length;
  final out = <PracticeExercise>[];

  /// Smart distractors: strictly deduplicated after [_norm] (and never equal
  /// to [correct] or to each other), ranked by confusability
  /// (tone/diacritic minimal pairs, same length, shared first letter), with a
  /// seeded shuffle breaking ties.
  List<String> distractors(String correct, Iterable<String> pool, int n) {
    final seen = <String>{_norm(correct)};
    final list = <String>[];
    final shuffledPool = pool.toList()..shuffle(rng);
    for (final x in shuffledPool) {
      final k = _norm(x);
      if (k.isEmpty || !seen.add(k)) continue;
      list.add(x);
    }
    // Rank by confusability; stable because the pool was pre-shuffled.
    final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
    indexed.sort((p, q) {
      final c = practiceConfusability(correct, q.$2)
          .compareTo(practiceConfusability(correct, p.$2));
      return c != 0 ? c : p.$1.compareTo(q.$1);
    });
    final out = <String>[];
    for (final (_, x) in indexed) {
      if (out.length >= n) break;
      out.add(x);
    }
    return out;
  }

  /// Picture distractor concepts for [concept]: same semantic category first,
  /// and when the lesson's own pictures can fill [n] slots only those are used
  /// (no unrelated concepts from outside the lesson).
  List<String> pictureConceptDistractors(String concept, int n) {
    var pool = pictureDistractorConcepts(concept, pics, kPictureQuizPhotos);
    if (lessonPicCount >= n + 1 ||
        (lessonWords.contains(_norm(pics[concept] ?? '')) &&
            inLesson.where((e) => pool.contains(e.key)).length >= n)) {
      final lessonOnly = [
        for (final e in inLesson)
          if (pool.contains(e.key)) e.key,
      ];
      if (lessonOnly.length >= n) pool = lessonOnly;
    }
    final cat = pictureCategoryOf(concept);
    final same = pool.where((c) => pictureCategoryOf(c) == cat).toList()
      ..shuffle(rng);
    final other = pool.where((c) => pictureCategoryOf(c) != cat).toList()
      ..shuffle(rng);
    // Same-category first; within the category prefer confusable words.
    final ranked = distractors(pics[concept] ?? '', [
      for (final c in same) pics[c]!,
    ], same.length);
    final orderedSame = [
      for (final w in ranked)
        same.firstWhere((c) => _norm(pics[c]!) == _norm(w)),
    ];
    return [...orderedSame, ...other].take(n).toList();
  }

  /// Picture-word distractors (the words shown as text options).
  List<String> pictureWordDistractors(String concept, int n) {
    final chosen = pictureConceptDistractors(concept, n);
    final words = [for (final c in chosen) pics[c]!];
    if (words.length < n && pairs.length >= 3) {
      // Top up from the lesson's own words before unrelated pictures.
      for (final w in distractors(pics[concept] ?? '', [for (final p in pairs) p.word], n)) {
        if (words.length >= n) break;
        if (words.any((x) => _norm(x) == _norm(w))) continue;
        words.add(w);
      }
    }
    return words;
  }


  List<String> shuffled(Iterable<String> xs) => xs.toList()..shuffle(rng);

  // 1. Line-art picture quiz: pick what the picture is called.
  if (picEntries.isNotEmpty) {
    final e = picEntries.first;
    final options = shuffled([
      e.value,
      ...pictureWordDistractors(e.key, 3),
    ]);
    if (options.length >= 2 &&
        options.map(_norm).toSet().length == options.length) {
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
    final tiles = [target.key, ...pictureConceptDistractors(target.key, 3)];
    if (tiles.length >= 2) {
    tiles.shuffle(rng);
    out.add(
      PracticeExercise(PracticeStyle.imageChoice, {
        'prompt': target.value,
        'answer': target.key,
        'tiles': tiles,
      }),
    );
    }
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
    final set = <PracticePair>[];
    final seenMeanings = <String>{};
    for (final p in pairs) {
      if (set.length >= 4) break;
      // Two tiles with the same meaning would make matching ambiguous.
      if (!seenMeanings.add(_norm(p.meaning))) continue;
      set.add(p);
    }
    if (set.length >= 2) {
    out.add(
      PracticeExercise(PracticeStyle.matchPairs, {
        'pairs': [for (final p in set) [p.word, p.meaning]],
        'left': shuffled(set.map((p) => p.word)),
        'right': shuffled(set.map((p) => p.meaning)),
      }),
    );
    }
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
          : (pictureWordDistractors(e.key, 1).firstOrNull ?? e.value);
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
  // Empty/single-option guard: a choice with nothing to choose between is
  // never shown.
  return [
    for (final ex in out)
      if (!_tooFewChoices(ex)) ex,
  ];
}

bool _tooFewChoices(PracticeExercise ex) {
  for (final key in const ['options', 'tiles']) {
    final v = ex.data[key];
    if (v is List && v.length < 2) return true;
  }
  return false;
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
    this.seed,
    this.onExerciseResult,
    this.onRoundComplete,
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

  /// Optional fixed seed for the round shuffle. When null (default) every
  /// session gets a fresh order and picture selection.
  final int? seed;

  /// Called once per exercise presentation with the first-attempt result, so
  /// a spaced-repetition / review service can record mastery or misses.
  final void Function(PracticeOutcome outcome)? onExerciseResult;

  /// Called once when the round finishes (after any re-queued reviews).
  final void Function(PracticeRoundSummary summary)? onRoundComplete;

  @override
  ConsumerState<InteractivePracticeScreen> createState() =>
      _InteractivePracticeScreenState();
}

class _InteractivePracticeScreenState
    extends ConsumerState<InteractivePracticeScreen> {
  late List<PracticeExercise> _items;
  late List<bool> _review;
  final Set<int> _requeued = {};
  final List<PracticeOutcome> _outcomes = [];
  int _planned = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _missedCurrent = false;
  bool _recordedCurrent = false;
  String Function()? _attemptText;
  static Future<void>? _reviewWrites;
  final Set<String> _missedWords = {};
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
      seed: widget.seed,
    );
    _items = widget.only == null
        ? all
        : [
            for (final s in widget.only!)
              ...all.where((e) => e.style == s).take(1),
          ];
    _items = [..._items];
    _review = List<bool>.filled(_items.length, false, growable: true);
    _planned = _items.length;
  }

  String _itemKey(PracticeExercise ex) {
    final d = ex.data;
    for (final k in const ['word', 'audio', 'prompt', 'answer', 'concept', 'truth']) {
      final v = d[k];
      if (v is String && v.trim().isNotEmpty) return v;
    }
    final pairs = d['pairs'];
    if (pairs is List && pairs.isNotEmpty) {
      return [for (final p in pairs) (p as List).first].join(', ');
    }
    final toks = d['tokens'];
    if (toks is List) return toks.join(' ');
    return ex.style.title;
  }

  List<PracticePair> _reviewVocabulary(PracticeExercise ex) {
    final d = ex.data;
    String str(String key) => d[key] is String ? (d[key] as String).trim() : '';
    String tokens() => (d['tokens'] as List?)?.join(' ') ?? '';
    final result = <PracticePair>[];

    void add(Object? word, [Object? meaning]) {
      final w = word is String ? word.trim() : '';
      if (w.isEmpty) return;
      var m = meaning is String ? meaning.trim() : '';
      for (final pair in widget.vocab) {
        if (_norm(pair.word) == _norm(w) && pair.meaning.trim().isNotEmpty) {
          m = pair.meaning.trim();
          break;
        }
      }
      result.add(PracticePair(w, m));
    }

    switch (ex.style) {
      case PracticeStyle.pictureChoice:
      case PracticeStyle.pictureBuild:
        add(str('answer'), str('concept'));
      case PracticeStyle.imageChoice:
      case PracticeStyle.choiceCheck:
        add(str('prompt'), str('answer'));
      case PracticeStyle.listenChoose:
        add(str('audio'), str('answer'));
      case PracticeStyle.wordBank:
        add(tokens(), str('prompt'));
      case PracticeStyle.dialogue:
        final lines = d['lines'] as List?;
        final index = d['replyIndex'];
        String? meaning;
        if (lines != null && index is int && index >= 0 && index < lines.length) {
          final line = lines[index] as List;
          if (line.length > 2 && line[2] is String) meaning = line[2] as String;
        }
        add(tokens(), meaning);
      case PracticeStyle.matchPairs:
        for (final pair in (d['pairs'] as List? ?? const [])) {
          final values = pair as List;
          if (values.length >= 2) add(values[0], values[1]);
        }
      case PracticeStyle.trueFalse:
        if (str('word').isNotEmpty) {
          add(str('word'), str('truth'));
        } else {
          add(str('truth'), str('concept'));
        }
      case PracticeStyle.fillBlank:
        add(tokens(), str('meaning'));
      case PracticeStyle.flashcard:
      case PracticeStyle.speak:
      case PracticeStyle.teachCheck:
        add(str('word'), str('meaning'));
      case PracticeStyle.speakPhoto:
        add(str('word'), str('concept'));
      case PracticeStyle.nativeClip:
        for (final pill in (d['pills'] as List? ?? const [])) {
          final values = pill as List;
          if (values.isNotEmpty) {
            add(values[0], values.length > 1 ? values[1] : null);
          }
        }
      case PracticeStyle.roleplay:
        for (final task in (d['tasks'] as List? ?? const [])) {
          add(task);
        }
    }
    return List.unmodifiable(result);
  }

  void _queueReviewWrite(Future<void> Function(VocabularyStore, String) write) {
    final requestedLanguage = widget.language.trim();
    Future<void> run() async {
      try {
        final language = requestedLanguage.isNotEmpty
            ? requestedLanguage
            : (await resolveNamedRouteStoredLearnerLanguage() ?? '');
        if (language.isEmpty) return;
        await LocalDatabaseService().init();
        await write(VocabularyStore(), language);
      } catch (e, stack) {
        logger.error(
          'Could not save interactive practice to the review store',
          error: e,
          stackTrace: stack,
        );
      }
    }

    // Serialize writes across Practice screens, including one just closed.
    final previous = _reviewWrites;
    final current = previous == null ? run() : previous.then((_) => run());
    _reviewWrites = current;
    current.whenComplete(() {
      if (identical(_reviewWrites, current)) _reviewWrites = null;
    });
  }

  LocalVocabulary? _storedReviewWord(
    VocabularyStore store,
    String language,
    PracticePair pair,
  ) {
    for (final word in store.getVocabularyByLanguage(language)) {
      if (_norm(word.word) == _norm(pair.word)) return word;
    }
    return null;
  }

  LocalVocabulary _newReviewWord(String language, PracticePair pair) =>
      LocalVocabulary(
        id: 'practice_${Uri.encodeComponent(language.toLowerCase())}_${Uri.encodeComponent(_norm(pair.word))}',
        word: pair.word,
        translation: pair.meaning,
        language: language,
      );

  Future<void> _ensureReviewDue(
    VocabularyStore store,
    String language,
    PracticePair pair,
  ) async {
    final existing = _storedReviewWord(store, language, pair);
    final now = DateTime.now();
    if (existing == null) {
      await store.addWord(
        _newReviewWord(language, pair).copyWith(nextReviewDate: now),
      );
    } else if (existing.nextReviewDate != null &&
        existing.nextReviewDate!.isAfter(now)) {
      await store.addWord(existing.copyWith(nextReviewDate: now));
    }
  }

  void _saveExerciseToReview(PracticeOutcome outcome) {
    if (outcome.vocabulary.isEmpty) return;
    final keys = {for (final pair in outcome.vocabulary) _norm(pair.word)};
    if (!outcome.correct) _missedWords.addAll(keys);
    final missed = {for (final key in keys) if (_missedWords.contains(key)) key};
    _queueReviewWrite((store, language) async {
      for (final pair in outcome.vocabulary) {
        if (outcome.review) {
          // Keep the original mistake due for a later review.
          await _ensureReviewDue(store, language, pair);
          continue;
        }
        var existing = _storedReviewWord(store, language, pair);
        if (existing == null) {
          existing = _newReviewWord(language, pair);
          await store.addWord(existing);
        }
        await store.reviewWord(existing.id, outcome.correct ? 5 : 0);
        if (!outcome.correct || missed.contains(_norm(pair.word))) {
          await _ensureReviewDue(store, language, pair);
        }
      }
    });
  }

  void _saveRoundToReview(PracticeRoundSummary summary) {
    final missed = <PracticePair>[
      for (final outcome in summary.outcomes)
        if (!outcome.correct) ...outcome.vocabulary,
    ];
    if (missed.isEmpty) return;
    _queueReviewWrite((store, language) async {
      for (final pair in missed) {
        await _ensureReviewDue(store, language, pair);
      }
    });
  }

  /// Records the first attempt on the current presentation: stats, combo XP,
  /// mistake flag for re-queueing, and the SRS hook.
  void _recordFirst(bool correct, {bool nearMiss = false}) {
    if (_recordedCurrent) return;
    _recordedCurrent = true;
    final review = _review[_index];
    if (correct) {
      _streak++;
      if (_streak > _bestStreak) _bestStreak = _streak;
      _xp += kPracticeBaseXp + practiceComboBonus(_streak);
    } else {
      _streak = 0;
      if (!review) _missedCurrent = true;
    }
    final outcome = PracticeOutcome(
      style: _items[_index].style,
      item: _itemKey(_items[_index]),
      correct: correct,
      review: review,
      nearMiss: !correct && nearMiss,
      vocabulary: _reviewVocabulary(_items[_index]),
    );
    _outcomes.add(outcome);
    _saveExerciseToReview(outcome);
    widget.onExerciseResult?.call(outcome);
  }

  Future<void> _speak(String text, {bool slow = false}) async {
    if (widget.speak != null) return widget.speak!(text, slow: slow);
    try {
      await ref
          .read(curriculumAudioServiceProvider)
          .speakPhrase(language: widget.language, text: text, slow: slow);
    } catch (_) {}
  }

  void _register(
    bool Function() grader,
    bool ready, {
    String Function()? attempt,
  }) {
    _grader = grader;
    _attemptText = attempt;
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
        if (_recordedCurrent) {
          _xp += kPracticeBaseXp;
        }
      } else {
        _mistakes++;
      }
      _recordFirst(correct);
    });
  }

  void _check() {
    final g = _grader;
    if (g == null) return;
    final ok = g();
    final ex = _items[_index];
    final answer = _answerText(ex);
    final attempt = _attemptText?.call();
    final nearMiss = !ok &&
        attempt != null &&
        answer != null &&
        isDiacriticNearMiss(attempt, answer);
    setState(() {
      _verdict = LqVerdict(
        correct: ok,
        correctAnswer: ok ? null : answer,
        why: ok
            ? null
            : nearMiss
            ? l10nOf(context).practiceAlmostWatchToneMarks
            : _whyText(ex),
      );
      if (ok) {
        _correct++;
        if (_recordedCurrent) {
          _xp += kPracticeBaseXp;
        }
      } else {
        _mistakes++;
      }
      _recordFirst(ok, nearMiss: nearMiss);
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
        return l10nOf(context).practiceLookForPhoto('${d['answer']}');
      default:
        return null;
    }
  }

  void _retry() {
    setState(() {
      _attemptText = null;
      _verdict = null;
      _canCheck = false;
      _attempt++;
    });
  }

  bool get _willReviewCurrent =>
      _missedCurrent && !_review[_index] && !_requeued.contains(_index);

  void _next() {
    // Re-queue a missed exercise once at the end of the round.
    if (_willReviewCurrent && _requeued.add(_index)) {
      _items.add(_items[_index]);
      _review.add(true);
    }
    _missedCurrent = false;
    if (_index >= _items.length - 1) {
      setState(() => _finished = true);
      final summary = PracticeRoundSummary(
        outcomes: List.unmodifiable(_outcomes),
        correct: _correct,
        total: _planned,
        xp: _xp,
        bestStreak: _bestStreak,
      );
      _saveRoundToReview(summary);
      widget.onRoundComplete?.call(summary);
      return;
    }
    setState(() {
      _index++;
      _verdict = null;
      _canCheck = false;
      _grader = null;
      _attemptText = null;
      _recordedCurrent = false;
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
                    if (_review[_index]) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: LqPill(
                          key: const ValueKey('practice-review-mistake'),
                          text: l10nOf(context).practiceReviewMistake,
                          icon: Icons.replay_rounded,
                          color: LqColors.warmTint,
                          ink: LqColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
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
                          label: _index < _items.length - 1
                            ? 'Continue'
                            : _willReviewCurrent
                            ? l10nOf(context).practiceReviewNext
                            : 'Finish',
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
    final total = _planned == 0 ? _items.length : _planned;
    final acc = total == 0 ? 0 : (math.min(_correct, total) / total * 100).round();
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
