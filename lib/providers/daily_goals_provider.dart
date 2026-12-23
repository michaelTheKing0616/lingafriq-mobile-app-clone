import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'base_provider.dart';
import '../utils/structured_logger.dart';

final dailyGoalsProvider = NotifierProvider<DailyGoalsProvider, BaseProviderState>(() {
  return DailyGoalsProvider();
});

/// Returns a streak to persist when the backend included one; otherwise null
/// so local streak is left unchanged (including when `streak` is omitted).
@visibleForTesting
int? parseBackendDailyGoalsStreak(Map<String, dynamic> payload) {
  if (!payload.containsKey('streak')) return null;
  final value = payload['streak'];
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

/// Merges stored backend goal rows into [localGoals] for [today].
/// Skips rows without type, without progress/current, or without target.
@visibleForTesting
List<DailyGoal> mergeStoredBackendDailyGoals({
  required List<DailyGoal> localGoals,
  required List<dynamic> backendGoalsList,
  required DateTime today,
  required int? streakForGoals,
}) {
  final todayStart = DateTime(today.year, today.month, today.day);
  final merged = List<DailyGoal>.from(localGoals);
  var nextId = 1;
  for (final g in merged) {
    final id = g.id;
    if (id != null && id >= nextId) nextId = id + 1;
  }

  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  for (final raw in backendGoalsList) {
    if (raw is! Map) continue;
    final row = Map<String, dynamic>.from(raw);

    final typeRaw = row['type'];
    if (typeRaw == null || typeRaw.toString().isEmpty) continue;
    final goalType = typeRaw.toString();

    int? progress;
    if (row.containsKey('progress')) {
      final p = row['progress'];
      if (p is int) {
        progress = p;
      } else if (p is num) {
        progress = p.toInt();
      }
    }
    if (progress == null && row.containsKey('current')) {
      final c = row['current'];
      if (c is int) {
        progress = c;
      } else if (c is num) {
        progress = c.toInt();
      }
    }
    if (progress == null) continue;

    if (!row.containsKey('target')) continue;
    final targetRaw = row['target'];
    int? target;
    if (targetRaw is int) {
      target = targetRaw;
    } else if (targetRaw is num) {
      target = targetRaw.toInt();
    }
    if (target == null) continue;

    final index = merged.indexWhere(
      (g) => g.type == goalType && sameDay(g.date, todayStart),
    );

    final completed = progress >= target;
    if (index >= 0) {
      final local = merged[index];
      merged[index] = local.copyWith(
        current: progress,
        target: target,
        completed: completed,
      );
    } else {
      merged.add(
        DailyGoal(
          id: nextId++,
          type: goalType,
          target: target,
          current: progress,
          date: todayStart,
          completed: completed,
          streak: streakForGoals,
        ),
      );
    }
  }

  return merged;
}

/// Applies a local progress increment for [type] on [now]'s calendar day.
///
/// A new local row does not invent a default target. Missing current is not
/// treated as 0: a non-zero increment starts current at that increment; a
/// zero increment leaves current unlabeled. Stored 0 is kept as the base.
@visibleForTesting
List<DailyGoal> applyLocalDailyGoalProgress({
  required List<DailyGoal> goals,
  required String type,
  required int increment,
  required DateTime now,
  int? streak,
}) {
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  final merged = List<DailyGoal>.from(goals);
  final existingIndex = merged.indexWhere(
    (g) => g.type == type && sameDay(g.date, now),
  );

  int? nextCurrent(int? stored) {
    if (stored != null) return stored + increment;
    if (increment != 0) return increment;
    return null;
  }

  if (existingIndex < 0) {
    final current = nextCurrent(null);
    merged.add(
      DailyGoal(
        id: merged.length + 1,
        type: type,
        current: current,
        date: now,
        completed: false,
        streak: streak,
      ),
    );
    return merged;
  }

  final goal = merged[existingIndex];
  final current = nextCurrent(goal.current);
  final target = goal.target;
  final completed = target != null && current != null && current >= target;
  merged[existingIndex] = DailyGoal(
    id: goal.id,
    type: goal.type,
    target: target,
    current: current,
    date: goal.date,
    completed: completed,
    streak: goal.streak,
    lastCompletedDate: completed ? now : goal.lastCompletedDate,
  );
  return merged;
}

class DailyGoalsProvider extends Notifier<BaseProviderState> with BaseProviderMixin {
  final List<DailyGoal> _goals = [];
  int? _currentStreak;
  DateTime? _lastActivityDate;

  List<DailyGoal> get goals => List.unmodifiable(_goals);
  int? get currentStreak => _currentStreak;
  bool get hasActiveStreak {
    final streak = _currentStreak;
    return streak != null && streak > 0;
  }

  @override
  BaseProviderState build() {
    _loadGoals();
    _loadStreak();
    _initializeDailyGoals();
    unawaited(
      _syncWithBackend().catchError((Object e) {
        logger.error(
          'Error syncing daily goals with backend',
          tag: 'daily-goals',
          error: e,
        );
      }),
    );
    return BaseProviderState();
  }

  Future<void> _syncWithBackend() async {
    final backendGoals = await ref.read(apiProvider.notifier).getDailyGoals();

    final backendStreak = parseBackendDailyGoalsStreak(backendGoals);
    if (backendStreak != null) {
      _currentStreak = backendStreak;
      await _saveStreak();
    }

    if (backendGoals['goals'] is List) {
      final backendGoalsList = backendGoals['goals'] as List;
      final today = DateTime.now();
      final merged = mergeStoredBackendDailyGoals(
        localGoals: _goals,
        backendGoalsList: backendGoalsList,
        today: today,
        streakForGoals: _currentStreak,
      );
      _goals
        ..clear()
        ..addAll(merged);
      await _saveGoals();
    }
  }

  void _initializeDailyGoals() {
    // Do not invent today's goals on the phone. The screen shows an empty
    // state until saved or server rows exist.
    if (_goals.isNotEmpty && !_goals.any((g) => g.isToday)) {
      _goals.removeWhere((g) => !g.isToday);
    }
  }

  void updateGoalProgress(String type, int increment) {
    final updated = applyLocalDailyGoalProgress(
      goals: _goals,
      type: type,
      increment: increment,
      now: DateTime.now(),
      streak: _currentStreak,
    );
    _goals
      ..clear()
      ..addAll(updated);
    _saveGoals();
    state = state.copyWith();
  }

  Future<void> _saveGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = _goals.map((g) => g.toJson()).toList();
      await prefs.setStringList('daily_goals', goalsJson);
    } catch (e) {
      logger.error('Error saving daily goals', tag: 'daily-goals', error: e);
    }
  }

  Future<void> _loadGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = prefs.getStringList('daily_goals') ?? [];
      _goals.clear();
      _goals.addAll(goalsJson.map((json) => DailyGoal.fromJson(json)));
    } catch (e) {
      logger.error('Error loading daily goals', tag: 'daily-goals', error: e);
    }
  }

  Future<void> _saveStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final streak = _currentStreak;
      if (streak != null) {
        await prefs.setInt('current_streak', streak);
      }
      if (_lastActivityDate != null) {
        await prefs.setString('last_activity_date', _lastActivityDate!.toIso8601String());
      }
    } catch (e) {
      logger.error('Error saving streak', tag: 'daily-goals', error: e);
    }
  }

  Future<void> _loadStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentStreak = storedDailyGoalInt(prefs.getInt('current_streak'));
      final lastDateStr = prefs.getString('last_activity_date');
      if (lastDateStr != null) {
        _lastActivityDate = DateTime.parse(lastDateStr);
      }
    } catch (e) {
      logger.error('Error loading streak', tag: 'daily-goals', error: e);
    }
  }

  /// Refresh goals - reload from storage and sync with backend
  Future<void> refreshGoals() async {
    await _loadGoals();
    await _loadStreak();
    _initializeDailyGoals();
    await _syncWithBackend();
    state = state.copyWith();
  }
}