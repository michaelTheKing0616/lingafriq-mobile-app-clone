import 'package:flutter/foundation.dart';
import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
import 'package:lingafriq/screens/onboarding/v2/starter_content.dart';

@immutable
class PlanUnit {
  const PlanUnit({
    required this.number,
    required this.theme,
    required this.words,
  });

  /// 1-based position in this learner's path.
  final int number;
  final StarterTheme theme;
  final List<StarterWord> words;

  /// Stable across reordering.
  String get id => theme.name;
}

/// The learner's plan, derived from typed answers.
@immutable
class LearningPlan {
  const LearningPlan({
    required this.language,
    required this.units,
    required this.startUnit,
    required this.minutes,
    required this.minutesSuggested,
    required this.daysPerWeek,
    required this.level,
    required this.familyFirst,
  });

  final StarterLanguage language;
  final List<PlanUnit> units;
  final int startUnit;
  final int minutes;
  final bool minutesSuggested;
  final int daysPerWeek;
  final String level;
  final bool familyFirst;

  int get weeklyMinutes => minutes * daysPerWeek;
  int get wordCount => units.fold(0, (n, u) => n + u.words.length);

  /// Units in the order the learner will meet them.
  List<PlanUnit> get path => [
    ...units.skip(startUnit - 1),
    ...units.take(startUnit - 1),
  ];

  PlanUnit? nextAfter(Set<String> done) =>
      path.where((u) => !done.contains(u.id)).firstOrNull;

  static List<StarterTheme> orderFor(LearnerProfile p) {
    final order = <StarterTheme>[
      if (p.familyFirst) StarterTheme.family,
      StarterTheme.greeting,
      if (p.goals.contains(Goal.travel)) ...[
        StarterTheme.travel,
        StarterTheme.market,
      ],
      if (p.goals.contains(Goal.work)) StarterTheme.market,
      ...StarterTheme.values,
    ];
    final unique = order.toSet().toList();
    final known = p.placement?.knownThemes ?? const [];
    // Recognised themes move later, except the one the learner came for.
    final pinned = p.familyFirst ? StarterTheme.family : null;
    return [
      for (final t in unique)
        if (t == pinned || !known.contains(t.name)) t,
      for (final t in unique)
        if (t != pinned && known.contains(t.name)) t,
    ];
  }

  factory LearningPlan.build(LearnerProfile p, StarterLanguage language) {
    final units = <PlanUnit>[];
    for (final t in orderFor(p)) {
      final words = language.themed(t);
      if (words.isNotEmpty) {
        units.add(PlanUnit(number: units.length + 1, theme: t, words: words));
      }
    }
    final start = p.startUnit ?? p.placement?.startUnit ?? 1;
    return LearningPlan(
      language: language,
      units: units,
      startUnit: units.isEmpty ? 1 : start.clamp(1, units.length),
      minutes: p.minutes ?? suggestedMinutes,
      minutesSuggested: p.minutes == null,
      daysPerWeek: p.daysPerWeek ?? suggestedDays,
      level: p.placement?.level ?? 'A1',
      familyFirst: p.familyFirst,
    );
  }
}

enum ExerciseKind { learn, meaning, recall, listen, speak }

@immutable
class Exercise {
  const Exercise(this.kind, this.word, [this.options = const []]);
  final ExerciseKind kind;
  final StarterWord word;
  final List<StarterWord> options;

  bool get isChoice => options.isNotEmpty;
}

/// Builds a short, deterministic lesson for one unit.
List<Exercise> buildLesson(
  PlanUnit unit,
  StarterLanguage language, {
  int minutes = suggestedMinutes,
}) {
  const maxWords = 4;
  final words = unit.words.take(maxWords).toList();
  List<StarterWord> options(StarterWord w, int salt) =>
      choicesFor(w, [...unit.words, ...language.words], salt);
  final out = <Exercise>[];
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    out.add(Exercise(ExerciseKind.learn, w));
    out.add(
      Exercise(
        w.hasAudio ? ExerciseKind.listen : ExerciseKind.meaning,
        w,
        options(w, i),
      ),
    );
  }
  final reviews = minutes <= 5 ? 1 : 2;
  for (var i = 0; i < reviews && i < words.length; i++) {
    out.add(Exercise(ExerciseKind.recall, words[i], options(words[i], i + 1)));
  }
  if (words.isNotEmpty) out.add(Exercise(ExerciseKind.speak, words.first));
  return out;
}

/// [answer] plus two distinct distractors, rotated by [salt].
List<StarterWord> choicesFor(
  StarterWord answer,
  List<StarterWord> pool,
  int salt, {
  int count = 3,
}) {
  final seen = {answer.gloss.of('en').toLowerCase()};
  final texts = {answer.text.toLowerCase()};
  final others = <StarterWord>[];
  final start = pool.isEmpty ? 0 : salt % pool.length;
  for (var k = 0; k < pool.length && others.length < count - 1; k++) {
    final w = pool[(start + k) % pool.length];
    if (seen.contains(w.gloss.of('en').toLowerCase()) ||
        texts.contains(w.text.toLowerCase())) {
      continue;
    }
    seen.add(w.gloss.of('en').toLowerCase());
    texts.add(w.text.toLowerCase());
    others.add(w);
  }
  others.insert((salt * 2 + 1) % (others.length + 1), answer);
  return others;
}

/// Fixed warm-up used when no calibrated bank exists. One item per theme,
/// then one spoken item. It is never scored (C15).
List<Exercise> buildLadder(StarterLanguage language) {
  final out = <Exercise>[];
  var i = 0;
  for (final t in [
    StarterTheme.family,
    StarterTheme.market,
    StarterTheme.travel,
  ]) {
    final words = language.themed(t);
    if (words.isEmpty) continue;
    final w = words.last;
    out.add(
      Exercise(
        w.hasAudio ? ExerciseKind.listen : ExerciseKind.meaning,
        w,
        choicesFor(w, language.words, i++),
      ),
    );
  }
  final g = language.themed(StarterTheme.greeting);
  if (g.isNotEmpty) out.add(Exercise(ExerciseKind.speak, g.last));
  return out;
}
