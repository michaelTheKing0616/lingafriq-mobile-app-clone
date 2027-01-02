import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:lingafriq/lessons/models/lesson_response.dart';
import 'package:lingafriq/providers/learning_path_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';

/// Key of the single milestone used when a path has no units.
const wholePathKey = 'whole-path';

/// What the learner chose for one path.
@immutable
class PlanChoice {
  const PlanChoice({required this.profile, this.targetKey});

  /// Goals, daily minutes and days a week, in the onboarding v2 shape.
  final LearnerProfile profile;

  /// Milestone the learner aims for. Null means the next one.
  final String? targetKey;

  /// Minutes of practice a week, or null until the learner set a pace.
  int? get weeklyMinutes {
    final m = profile.minutes, d = profile.daysPerWeek;
    return m == null || d == null ? null : m * d;
  }

  bool get isComplete => profile.goals.isNotEmpty && weeklyMinutes != null;
}

enum MilestoneState { done, current, ahead }

@immutable
class Milestone {
  const Milestone({
    required this.key,
    required this.number,
    required this.level,
    required this.canDo,
    required this.done,
    required this.total,
    required this.state,
    required this.fitsGoal,
    required this.weeks,
    required this.date,
  });

  final String key;

  /// 1-based position on the path.
  final int number;
  final String level;

  /// Empty when the curriculum gives none.
  final String canDo;
  final int done;
  final int total;
  final MilestoneState state;
  final bool fitsGoal;

  /// Weeks from now at the chosen pace. Null when done or no pace is set.
  final int? weeks;
  final DateTime? date;

  bool get isWholePath => key == wholePathKey;
}

@immutable
class MyPlan {
  const MyPlan({
    required this.milestones,
    required this.weeklyMinutes,
    required this.lessonsPerWeek,
    required this.target,
    required this.current,
    required this.currentIndex,
  });

  final List<Milestone> milestones;
  final int? weeklyMinutes;

  /// Whole lessons that fit in a week. 0 means less than one.
  final int? lessonsPerWeek;
  final Milestone? target;
  final Lesson? current;
  final int? currentIndex;

  List<Milestone> get open => [
    for (final m in milestones)
      if (m.state != MilestoneState.done) m,
  ];
}

bool _isDone(Lesson l) => l.count > 0 && l.completed >= l.count;

/// Same rule as the winding path: the first unfinished, unlocked lesson.
int? currentPathIndex(List<Lesson> lessons) {
  for (var i = 0; i < lessons.length; i++) {
    if (i > 0 && lessons[i - 1].count != lessons[i - 1].completed) return null;
    if (!_isDone(lessons[i])) return i;
  }
  return null;
}

const _topics = <Goal, String>{
  Goal.family:
      r'famil|home|parent|mother|father|elder|relative|child|grand|respect|greet',
  Goal.heritage:
      r'proverb|stor(y|ies)|cultur|tradition|festival|ceremon|histor|idiom|elder|music|song|heritage|community|custom',
  Goal.travel:
      r'travel|direction|location|transport|ride|market|buy|price|food|hotel|trip|order|shop|money|weather',
  Goal.work:
      r'work|job|meeting|professional|business|role|office|colleague|career|negotiat|email|present',
  Goal.school:
      r'school|class|exam|study|read|writ|number|count|debate|essay|teacher|learn|argu|news|discuss',
  Goal.partner: r'feel|emotion|love|famil|introduc|compliment|invit',
};

/// True when [text] names a topic that serves one of [goals].
bool fitsGoals(List<Goal> goals, String text) {
  final lower = text.toLowerCase();
  return goals.any((g) {
    final t = _topics[g];
    return t != null && RegExp('\\b($t)').hasMatch(lower);
  });
}

/// Builds the timeline from the same lessons and units the path draws.
/// [minutesFor] is the path's own estimate for one lesson.
MyPlan buildMyPlan({
  required List<Lesson> lessons,
  required List<PathUnitBannerData> units,
  required PlanChoice choice,
  required int Function(Lesson) minutesFor,
  required DateTime now,
}) {
  final groups = <(PathUnitBannerData, List<PathScrollNodeItem>)>[];
  for (final item in buildPathScrollItems(lessons: lessons, units: units)) {
    switch (item) {
      case PathScrollBannerItem(:final banner):
        groups.add((banner, []));
      case PathScrollNodeItem():
        if (groups.isEmpty) {
          groups.add((
            const PathUnitBannerData(
              unitKey: wholePathKey,
              unitName: '',
              cefrLevel: '',
              canDoStatement: '',
              firstLessonIndex: 0,
            ),
            [],
          ));
        }
        groups.last.$2.add(item);
    }
  }

  int left(Lesson l) {
    if (_isDone(l)) return 0;
    final full = minutesFor(l);
    if (l.count <= 0 || l.completed <= 0) return full;
    return (full * (l.count - l.completed) / l.count).ceil();
  }

  final current = currentPathIndex(lessons);
  final weekly = choice.weeklyMinutes;
  final remaining = lessons.where((l) => !_isDone(l)).toList();
  final totalLeft = remaining.fold(0, (n, l) => n + left(l));

  final milestones = <Milestone>[];
  var spent = 0;
  for (final (i, (unit, nodes)) in groups.indexed) {
    final done = nodes.where((n) => _isDone(n.lesson)).length;
    spent += nodes.fold(0, (n, e) => n + left(e.lesson));
    final finished = nodes.isNotEmpty && done == nodes.length;
    final weeks = finished || weekly == null
        ? null
        : math.max(1, (spent / weekly).ceil());
    final canDo = unit.canDoStatement.trim();
    milestones.add(
      Milestone(
        key: unit.unitKey,
        number: i + 1,
        level: unit.cefrLevel.trim(),
        canDo: canDo,
        done: done,
        total: nodes.length,
        state: finished
            ? MilestoneState.done
            : nodes.any((n) => n.lessonIndex == current)
            ? MilestoneState.current
            : MilestoneState.ahead,
        fitsGoal: fitsGoals(
          choice.profile.goals,
          [canDo, for (final n in nodes) n.lesson.name].join(' '),
        ),
        weeks: weeks,
        date: weeks == null
            ? null
            : DateTime(now.year, now.month, now.day + weeks * 7),
      ),
    );
  }

  final open = milestones.where((m) => m.state != MilestoneState.done);
  return MyPlan(
    milestones: milestones,
    weeklyMinutes: weekly,
    lessonsPerWeek: weekly == null || remaining.isEmpty
        ? null
        : (weekly * remaining.length / totalLeft).floor(),
    target:
        open.where((m) => m.key == choice.targetKey).firstOrNull ??
        open.firstOrNull,
    current: current == null ? null : lessons[current],
    currentIndex: current,
  );
}
