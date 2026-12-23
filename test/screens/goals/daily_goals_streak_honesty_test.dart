import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/screens/goals/daily_goals_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../compliance/golden_kit.dart';

final _today = DateTime(2026, 6, 15);

DailyGoal _goal({
  int? id = 1,
  int? current = 1,
  int? target = 3,
  int? streak = 5,
}) => DailyGoal(
  id: id,
  type: 'lessons',
  target: target,
  current: current,
  date: _today,
  completed: false,
  streak: streak,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('storedDailyGoalInt', () {
    test('missing, null, or non-numeric stays unlabeled', () {
      expect(storedDailyGoalInt(null), isNull);
      expect(storedDailyGoalInt('4'), isNull);
      expect(storedDailyGoalInt(true), isNull);
    });

    test('stored 0 and positive ints are kept', () {
      expect(storedDailyGoalInt(0), 0);
      expect(storedDailyGoalInt(4), 4);
      expect(storedDailyGoalInt(2.0), 2);
    });
  });

  group('DailyGoal.fromMap', () {
    test('missing streak, id, target, and current stay unlabeled', () {
      final goal = DailyGoal.fromMap({
        'type': 'lessons',
        'date': _today.toIso8601String(),
        'completed': false,
      });
      expect(goal.id, isNull);
      expect(goal.target, isNull);
      expect(goal.current, isNull);
      expect(goal.streak, isNull);
    });

    test('explicit null streak, id, target, and current stay unlabeled', () {
      final goal = DailyGoal.fromMap({
        'id': null,
        'type': 'lessons',
        'target': null,
        'current': null,
        'date': _today.toIso8601String(),
        'completed': false,
        'streak': null,
      });
      expect(goal.id, isNull);
      expect(goal.target, isNull);
      expect(goal.current, isNull);
      expect(goal.streak, isNull);
    });

    test('stored 0 streak, id, target, and current still load as 0', () {
      final goal = DailyGoal.fromMap({
        'id': 0,
        'type': 'lessons',
        'target': 0,
        'current': 0,
        'date': _today.toIso8601String(),
        'completed': false,
        'streak': 0,
      });
      expect(goal.id, 0);
      expect(goal.target, 0);
      expect(goal.current, 0);
      expect(goal.streak, 0);
    });

    test('round-trip omits unlabeled ints and keeps stored 0', () {
      final missing = DailyGoal(
        type: 'lessons',
        date: _today,
        completed: false,
      );
      final missingAgain = DailyGoal.fromJson(missing.toJson());
      expect(missingAgain.id, isNull);
      expect(missingAgain.target, isNull);
      expect(missingAgain.current, isNull);
      expect(missingAgain.streak, isNull);

      final zeros = DailyGoal.fromJson(_goal(
        id: 0,
        current: 0,
        target: 0,
        streak: 0,
      ).toJson());
      expect(zeros.id, 0);
      expect(zeros.target, 0);
      expect(zeros.current, 0);
      expect(zeros.streak, 0);
    });
  });

  group('local prefs streak', () {
    test('missing current_streak stays unlabeled', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(storedDailyGoalInt(prefs.getInt('current_streak')), isNull);
    });

    test('stored 0 current_streak still loads as 0', () async {
      SharedPreferences.setMockInitialValues({'current_streak': 0});
      final prefs = await SharedPreferences.getInstance();
      expect(storedDailyGoalInt(prefs.getInt('current_streak')), 0);
    });
  });

  group('DailyGoalsScreen streak', () {
    final base = goldenVariants.first;

    Future<void> pumpScreen(WidgetTester tester, {required int? streak}) async {
      await pumpVariant(
        tester,
        base,
        const DailyGoalsScreen(),
        overrides: [
          dailyGoalsViewProvider.overrideWithValue(
            DailyGoalsView(goals: const [], streak: streak),
          ),
          dailyGoalsRefreshProvider.overrideWithValue(() async {}),
        ],
      );
    }

    testWidgets('missing stored streak stays unlabeled and is not shown as 0', (
      tester,
    ) async {
      await pumpScreen(tester, streak: null);

      expect(find.byKey(const Key('dg-streak')), findsNothing);
      expect(find.text('0-day streak'), findsNothing);
      expect(find.textContaining('0-day'), findsNothing);
      expect(find.text('Finish one goal today to start a streak.'), findsNothing);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsNothing);
    });

    testWidgets('stored 0 streak still shows 0', (tester) async {
      await pumpScreen(tester, streak: 0);

      expect(find.byKey(const Key('dg-streak')), findsOneWidget);
      expect(find.text('0-day streak'), findsOneWidget);
      expect(find.text('Finish one goal today to start a streak.'), findsOneWidget);
    });
  });
}
