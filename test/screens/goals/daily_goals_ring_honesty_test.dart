import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/daily_goal_model.dart';

void main() {
  final today = DateTime.now();
  final yesterday = today.subtract(const Duration(days: 1));

  DailyGoal goal({
    int? current,
    int? target,
    DateTime? date,
  }) =>
      DailyGoal(
        type: 'lessons',
        current: current,
        target: target,
        date: date ?? today,
        completed: false,
      );

  group('dailyGoalRingCountLabel', () {
    test('both missing stay unlabeled instead of null/null', () {
      expect(dailyGoalRingCountLabel(), '');
      expect(dailyGoalRingCountLabel(current: null, target: null), '');
    });

    test('missing current leaves that side unlabeled', () {
      expect(dailyGoalRingCountLabel(target: 3), '/3');
    });

    test('missing target leaves that side unlabeled', () {
      expect(dailyGoalRingCountLabel(current: 1), '1/');
    });

    test('stored 0 current and target stay visible', () {
      expect(dailyGoalRingCountLabel(current: 0, target: 0), '0/0');
      expect(dailyGoalRingCountLabel(current: 0, target: 3), '0/3');
    });

    test('stored current and target stay visible', () {
      expect(dailyGoalRingCountLabel(current: 1, target: 3), '1/3');
    });
  });

  group('dailyGoalsAverageProgress', () {
    test('empty today list stays 0', () {
      expect(dailyGoalsAverageProgress(const []), 0);
      expect(dailyGoalsAverageProgress([goal(current: 1, target: 2, date: yesterday)]), 0);
    });

    test('missing current or target does not invent 0 percent', () {
      expect(dailyGoalsAverageProgress([goal()]), isNull);
      expect(dailyGoalsAverageProgress([goal(current: 1)]), isNull);
      expect(dailyGoalsAverageProgress([goal(target: 3)]), isNull);
    });

    test('stored 0 current still measures as 0', () {
      expect(dailyGoalsAverageProgress([goal(current: 0, target: 3)]), 0);
    });

    test('stored current and target keep measured progress', () {
      expect(dailyGoalsAverageProgress([goal(current: 1, target: 2)]), 0.5);
    });
  });

  group('ring sources stay honest', () {
    test('dashboard goal ring does not interpolate null/null', () {
      final source = File(
        'lib/screens/dashboard/dashboard_screen_material3.dart',
      ).readAsStringSync();
      expect(source, contains('dailyGoalRingCountLabel'));
      expect(source, isNot(contains(r'${goal.current}/${goal.target}')));
      expect(source, isNot(contains('_getDefaultTarget')));
    });

    test('home goal ring does not invent 0% from missing counts', () {
      final source = File(
        'lib/screens/tabs_view/home/home_tab_material3.dart',
      ).readAsStringSync();
      expect(source, contains('dailyGoalsAverageProgress'));
      expect(source, isNot(contains(r'${goal.current}/${goal.target}')));
      expect(source, contains('percent == null'));
    });

    test('provider no longer invents a default target or coerces current to 0', () {
      final source = File(
        'lib/providers/daily_goals_provider.dart',
      ).readAsStringSync();
      expect(source, contains('applyLocalDailyGoalProgress'));
      expect(source, isNot(contains('_getDefaultTarget')));
      expect(source, isNot(contains('goal.current ?? 0')));
    });
  });
}
