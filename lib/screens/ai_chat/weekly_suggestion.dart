import 'package:flutter/foundation.dart';
import 'package:lingafriq/models/conversation_analytics_model.dart';

/// Messages needed before a suggestion says anything useful.
const suggestionMinMessages = 5;
const _shortMessageWords = 4;
const _shortChatMessages = 4;

/// Topics the chat tracker can spot, in the order they are offered.
const knownChatTopics = [
  'greeting',
  'family',
  'food',
  'travel',
  'shopping',
  'weather',
  'work',
  'health',
];

enum SuggestionKind { reuseFix, longerReplies, longerChats, newTopic, askBack }

/// The one thing to practice in a week.
@immutable
class WeeklySuggestion {
  const WeeklySuggestion(this.kind, {this.detail = '', this.count = 0});
  final SuggestionKind kind;

  /// The corrected sentence or the topic key.
  final String detail;

  /// The measured number behind the suggestion.
  final int count;

  @override
  bool operator ==(Object other) =>
      other is WeeklySuggestion &&
      other.kind == kind &&
      other.detail == detail &&
      other.count == count;

  @override
  int get hashCode => Object.hash(kind, detail, count);
}

/// Monday at midnight of the week holding [now].
DateTime weekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day - (now.weekday - 1));

int _messages(Iterable<ConversationSession> s) =>
    s.fold(0, (n, e) => n + e.messageCount);

/// Suggestion for the week holding [now], or null when there is too little
/// recent chat to base one on.
///
/// It is built from the week before, so it stays the same all week and
/// changes each Monday. A learner with too little chat last week gets one
/// from the first chats of this week that hold enough messages.
WeeklySuggestion? weeklySuggestion(
  List<ConversationSession> sessions,
  DateTime now,
) {
  final start = weekStart(now);
  final before = DateTime(start.year, start.month, start.day - 7);
  final chats = [
    for (final s in sessions)
      if (s.messageCount > 0 && !s.startTime.isAfter(now)) s,
  ]..sort((a, b) => a.startTime.compareTo(b.startTime));

  final lastWeek = [
    for (final s in chats)
      if (!s.startTime.isBefore(before) && s.startTime.isBefore(start)) s,
  ];
  if (_messages(lastWeek) >= suggestionMinMessages) return _pick(lastWeek);

  final thisWeek = <ConversationSession>[];
  for (final s in chats) {
    if (s.startTime.isBefore(start)) continue;
    thisWeek.add(s);
    if (_messages(thisWeek) >= suggestionMinMessages) return _pick(thisWeek);
  }
  return null;
}

WeeklySuggestion _pick(List<ConversationSession> chats) {
  final fixes = <String, int>{};
  for (final s in chats) {
    for (final c in s.corrections) {
      final fix = c.trim();
      if (fix.isNotEmpty) fixes[fix] = (fixes.remove(fix) ?? 0) + 1;
    }
  }
  if (fixes.isNotEmpty) {
    // Map order runs oldest to newest, so ties go to the newest fix.
    final top = fixes.entries.reduce((a, b) => b.value >= a.value ? b : a);
    return WeeklySuggestion(SuggestionKind.reuseFix, detail: top.key);
  }

  final messages = _messages(chats);
  final words = chats.fold(
    0,
    (n, s) => n + (s.wordCount < 0 ? 0 : s.wordCount),
  );
  if (words > 0 && words / messages < _shortMessageWords) {
    return WeeklySuggestion(
      SuggestionKind.longerReplies,
      count: (words / messages).round().clamp(1, _shortMessageWords),
    );
  }
  if (messages / chats.length < _shortChatMessages) {
    return const WeeklySuggestion(
      SuggestionKind.longerChats,
      count: suggestionMinMessages,
    );
  }

  final seen = {
    for (final s in chats)
      for (final t in s.topics) t.trim().toLowerCase(),
  };
  if (seen.any(knownChatTopics.contains)) {
    final next = knownChatTopics.where((t) => !seen.contains(t)).firstOrNull;
    if (next != null) {
      return WeeklySuggestion(SuggestionKind.newTopic, detail: next);
    }
  }
  return const WeeklySuggestion(SuggestionKind.askBack);
}
