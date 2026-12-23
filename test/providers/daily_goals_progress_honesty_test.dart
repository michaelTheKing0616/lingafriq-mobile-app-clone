import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/providers/daily_goals_provider.dart';

void main() {
  final now = DateTime(2026, 6, 15, 14, 30);

  DailyGoal localLessons({
    int? current = 1,
    int? target = 3,
    DateTime? date,
    bool completed = false,
  }) =>
      DailyGoal(
        id: 1,
        type: 'lessons',
        target: target,
        current: current,
        date: date ?? now,
        completed: completed,
        streak: 2,
      );

  group('applyLocalDailyGoalProgress', () {
    test('new local row does not invent a default target', () {
      final updated = applyLocalDailyGoalProgress(
        goals: const [],
        type: 'lessons',
        increment: 1,
        now: now,
        streak: 2,
      );

      expect(updated, hasLength(1));
      expect(updated.single.type, 'lessons');
      expect(updated.single.target, isNull);
      expect(updated.single.current, 1);
      expect(updated.single.completed, isFalse);
      expect(updated.single.streak, 2);
    });

    test('new local row with a zero increment leaves current unlabeled', () {
      final updated = applyLocalDailyGoalProgress(
        goals: const [],
        type: 'quizzes',
        increment: 0,
        now: now,
      );

      expect(updated.single.target, isNull);
      expect(updated.single.current, isNull);
      expect(updated.single.completed, isFalse);
    });

    test('missing stored current starts from the increment, not from 0', () {
      final updated = applyLocalDailyGoalProgress(
        goals: [localLessons(current: null, target: 3)],
        type: 'lessons',
        increment: 1,
        now: now,
      );

      expect(updated.single.current, 1);
      expect(updated.single.target, 3);
      expect(updated.single.completed, isFalse);
    });

    test('missing current stays unlabeled when the increment is 0', () {
      final updated = applyLocalDailyGoalProgress(
        goals: [localLessons(current: null, target: 3)],
        type: 'lessons',
        increment: 0,
        now: now,
      );

      expect(updated.single.current, isNull);
      expect(updated.single.target, 3);
    });

    test('stored 0 current is kept as the increment base', () {
      final updated = applyLocalDailyGoalProgress(
        goals: [localLessons(current: 0, target: 3)],
        type: 'lessons',
        increment: 1,
        now: now,
      );

      expect(updated.single.current, 1);
      expect(updated.single.target, 3);
    });

    test('stored target is kept and completion uses stored values only', () {
      final updated = applyLocalDailyGoalProgress(
        goals: [localLessons(current: 2, target: 3)],
        type: 'lessons',
        increment: 1,
        now: now,
      );

      expect(updated.single.current, 3);
      expect(updated.single.target, 3);
      expect(updated.single.completed, isTrue);
    });

    test('missing target is not invented even after the learner progresses', () {
      final updated = applyLocalDailyGoalProgress(
        goals: [localLessons(current: 2, target: null)],
        type: 'lessons',
        increment: 1,
        now: now,
      );

      expect(updated.single.current, 3);
      expect(updated.single.target, isNull);
      expect(updated.single.completed, isFalse);
    });
  });
}
