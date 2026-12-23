import 'dart:convert';

/// Missing stored ints stay unlabeled. Stored 0 is kept.
int? storedDailyGoalInt(Object? raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return null;
}

/// Ring count as `current/target`. Missing sides stay empty (not `null` or
/// invented `0`). Both missing yields an empty string, not `null/null`.
/// Stored 0 stays `0`.
String dailyGoalRingCountLabel({int? current, int? target}) {
  final currentLabel = current == null ? '' : '$current';
  final targetLabel = target == null ? '' : '$target';
  if (currentLabel.isEmpty && targetLabel.isEmpty) return '';
  return '$currentLabel/$targetLabel';
}

/// Average progress of today's goals that have stored current and target.
///
/// Empty today list stays `0` (no goals yet). When today's goals exist but
/// current or target is missing, returns null so callers do not paint `0%`.
double? dailyGoalsAverageProgress(Iterable<DailyGoal> goals) {
  final todayGoals = goals.where((goal) => goal.isToday).toList();
  if (todayGoals.isEmpty) return 0;
  final measurable = todayGoals
      .where((goal) => goal.current != null && goal.target != null)
      .toList();
  if (measurable.isEmpty) return null;
  final total = measurable.fold<double>(0, (sum, goal) => sum + goal.progress);
  return (total / measurable.length).clamp(0.0, 1.0);
}

class DailyGoal {
  final int? id;
  final String type; // 'lessons', 'quizzes', 'games', 'chat_minutes', 'words_learned'
  final int? target;
  final int? current;
  final DateTime date;
  final bool completed;
  final int? streak;
  final DateTime? lastCompletedDate;

  DailyGoal({
    this.id,
    required this.type,
    this.target,
    this.current,
    required this.date,
    required this.completed,
    this.streak,
    this.lastCompletedDate,
  });

  double get progress {
    final t = target;
    final c = current;
    if (t == null || c == null || t <= 0) return 0.0;
    return (c / t).clamp(0.0, 1.0);
  }

  bool get isToday => date.year == DateTime.now().year &&
                      date.month == DateTime.now().month &&
                      date.day == DateTime.now().day;

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'type': type,
      'date': date.toIso8601String(),
      'completed': completed,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    if (target != null) map['target'] = target;
    if (current != null) map['current'] = current;
    if (streak != null) map['streak'] = streak;
    return map;
  }

  factory DailyGoal.fromMap(Map<String, dynamic> map) => DailyGoal(
    id: storedDailyGoalInt(map['id']),
    type: map['type'] ?? '',
    target: storedDailyGoalInt(map['target']),
    current: storedDailyGoalInt(map['current']),
    date: DateTime.parse(map['date']),
    completed: map['completed'] ?? false,
    streak: storedDailyGoalInt(map['streak']),
    lastCompletedDate: map['lastCompletedDate'] != null
        ? DateTime.parse(map['lastCompletedDate'])
        : null,
  );

  String toJson() => jsonEncode(toMap());
  factory DailyGoal.fromJson(String json) => DailyGoal.fromMap(jsonDecode(json));

  DailyGoal copyWith({
    int? id,
    String? type,
    int? target,
    int? current,
    DateTime? date,
    bool? completed,
    int? streak,
    DateTime? lastCompletedDate,
  }) {
    return DailyGoal(
      id: id ?? this.id,
      type: type ?? this.type,
      target: target ?? this.target,
      current: current ?? this.current,
      date: date ?? this.date,
      completed: completed ?? this.completed,
      streak: streak ?? this.streak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}
