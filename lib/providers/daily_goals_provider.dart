import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'base_provider.dart';
import '../utils/structured_logger.dart';

final dailyGoalsProvider = NotifierProvider<DailyGoalsProvider, BaseProviderState>(() {
  return DailyGoalsProvider();
});

class DailyGoalsProvider extends Notifier<BaseProviderState> with BaseProviderMixin {
  final List<DailyGoal> _goals = [];
  int _currentStreak = 0;
  DateTime? _lastActivityDate;

  List<DailyGoal> get goals => List.unmodifiable(_goals);
  int get currentStreak => _currentStreak;
  bool get hasActiveStreak => _currentStreak > 0;

  @override
  BaseProviderState build() {
    _loadGoals();
    _loadStreak();
    _initializeDailyGoals();
    _syncWithBackend();
    return BaseProviderState();
  }

  Future<void> _syncWithBackend() async {
    try {
      final backendGoals = await ref.read(apiProvider.notifier).getDailyGoals();
      if (backendGoals.containsKey('streak')) {
        final backendStreak = backendGoals['streak'] as int? ?? 0;
        _currentStreak = backendStreak;
        await _saveStreak();
      }
      
      // Sync individual goals if available from backend
      if (backendGoals.containsKey('goals') && backendGoals['goals'] is List) {
        final backendGoalsList = backendGoals['goals'] as List;
        final today = DateTime.now();
        final todayStart = DateTime(today.year, today.month, today.day);
        
        for (var backendGoal in backendGoalsList) {
          if (backendGoal is Map<String, dynamic>) {
            final goalType = backendGoal['type']?.toString();
            final backendProgress = (backendGoal['progress'] ?? backendGoal['current'] ?? 0).toInt();
            final backendTarget = (backendGoal['target'] ?? 0).toInt();
            
            if (goalType != null) {
              // Find matching local goal and sync if backend has more progress
              final localGoalIndex = _goals.indexWhere(
                (g) => g.type == goalType && 
                       g.date.year == today.year && 
                       g.date.month == today.month && 
                       g.date.day == today.day,
              );
              
              if (localGoalIndex >= 0) {
                final localGoal = _goals[localGoalIndex];
                if (backendProgress > localGoal.current) {
                  _goals[localGoalIndex] = localGoal.copyWith(
                    current: backendProgress.clamp(0, backendTarget),
                    completed: backendProgress >= backendTarget,
                  );
                }
              } else if (backendProgress > 0) {
                // Create goal from backend data if it doesn't exist locally
                _goals.add(DailyGoal(
                  id: _goals.length + 1,
                  type: goalType,
                  target: backendTarget > 0 ? backendTarget : _getDefaultTarget(goalType),
                  current: backendProgress,
                  date: todayStart,
                  completed: backendProgress >= backendTarget,
                  streak: _currentStreak,
                ));
              }
            }
          }
        }
        
        // Save synced goals
        await _saveGoals();
      }
    } catch (e) {
      logger.error('Error syncing daily goals with backend', tag: 'daily-goals', error: e);
      // Silently fail - local state is primary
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
    final today = DateTime.now();
    final goal = _goals.firstWhere(
      (g) => g.type == type && g.isToday,
      orElse: () => DailyGoal(
        id: _goals.length + 1,
        type: type,
        target: _getDefaultTarget(type),
        current: increment,
        date: today,
        completed: false,
        streak: _currentStreak,
      ),
    );

    final index = _goals.indexWhere((g) => g.id == goal.id && g.isToday);
    final updatedGoal = DailyGoal(
      id: goal.id,
      type: goal.type,
      target: goal.target,
      current: goal.current + increment,
      date: goal.date,
      completed: (goal.current + increment) >= goal.target,
      streak: goal.streak,
      lastCompletedDate: (goal.current + increment) >= goal.target ? DateTime.now() : goal.lastCompletedDate,
    );

    if (index >= 0) {
      _goals[index] = updatedGoal;
    } else {
      _goals.add(updatedGoal);
    }

    _saveGoals();
    state = state.copyWith();
  }


  int _getDefaultTarget(String type) {
    switch (type) {
      case 'lessons':
        return 3;
      case 'quizzes':
        return 2;
      case 'games':
        return 1;
      case 'chat_minutes':
        return 10;
      case 'words_learned':
        return 20;
      default:
        return 1;
    }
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
      await prefs.setInt('current_streak', _currentStreak);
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
      _currentStreak = prefs.getInt('current_streak') ?? 0;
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

