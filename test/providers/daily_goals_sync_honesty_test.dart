import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/providers/daily_goals_provider.dart';
import 'package:lingafriq/utils/api.dart';

void main() {
  final today = DateTime(2026, 6, 15, 14, 30);

  group('daily goals API paths', () {
    test('Api.dailyGoals and ApiContract.gamification.dailyGoals match contract', () {
      expect(Api.dailyGoals, equals('api/gamification/goals'));
      expect(ApiContract.gamification.dailyGoals, equals('/api/gamification/goals'));
    });
  });

  group('parseBackendDailyGoalsStreak', () {
    test('omitted streak leaves parse result null', () {
      expect(parseBackendDailyGoalsStreak({'goals': <dynamic>[]}), isNull);
    });

    test('stored zero streak is accepted', () {
      expect(parseBackendDailyGoalsStreak({'goals': [], 'streak': 0}), equals(0));
    });

    test('stored positive streak is accepted', () {
      expect(parseBackendDailyGoalsStreak({'streak': 4}), equals(4));
    });

    test('null streak field does not become zero', () {
      expect(parseBackendDailyGoalsStreak({'streak': null}), isNull);
    });
  });

  group('mergeStoredBackendDailyGoals', () {
    DailyGoal localLessons({int current = 1, int target = 3}) => DailyGoal(
          id: 1,
          type: 'lessons',
          target: target,
          current: current,
          date: today,
          completed: current >= target,
          streak: 2,
        );

    test('skips row without type', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: [localLessons()],
        backendGoalsList: [
          {'current': 2, 'target': 3},
        ],
        today: today,
        streakForGoals: 2,
      );
      expect(merged, hasLength(1));
      expect(merged.single.current, equals(1));
    });

    test('skips row when progress and current are missing', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: [localLessons()],
        backendGoalsList: [
          {'type': 'lessons', 'target': 3},
        ],
        today: today,
        streakForGoals: 2,
      );
      expect(merged.single.current, equals(1));
    });

    test('skips row when target is missing (no invented default)', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: [localLessons()],
        backendGoalsList: [
          {'type': 'lessons', 'current': 2},
        ],
        today: today,
        streakForGoals: 2,
      );
      expect(merged.single.target, equals(3));
      expect(merged.single.current, equals(1));
    });

    test('syncs stored type, current, and target from backend', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: [localLessons(current: 1, target: 3)],
        backendGoalsList: [
          {'type': 'lessons', 'current': 2, 'target': 5},
        ],
        today: today,
        streakForGoals: 2,
      );
      expect(merged.single.current, equals(2));
      expect(merged.single.target, equals(5));
      expect(merged.single.completed, isFalse);
    });

    test('reads progress alias when current is absent', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: const [],
        backendGoalsList: [
          {'type': 'quizzes', 'progress': 1, 'target': 2},
        ],
        today: today,
        streakForGoals: 0,
      );
      expect(merged, hasLength(1));
      expect(merged.single.type, equals('quizzes'));
      expect(merged.single.current, equals(1));
      expect(merged.single.target, equals(2));
    });

    test('adds stored backend row without inventing local defaults', () {
      final merged = mergeStoredBackendDailyGoals(
        localGoals: const [],
        backendGoalsList: [
          {'type': 'games', 'current': 1, 'target': 1},
        ],
        today: today,
        streakForGoals: 3,
      );
      expect(merged.single.type, equals('games'));
      expect(merged.single.target, equals(1));
      expect(merged.single.streak, equals(3));
    });
  });
}