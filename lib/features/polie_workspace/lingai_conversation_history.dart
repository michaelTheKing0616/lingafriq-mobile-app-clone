import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A compact record of a real LingAI Conversation session.
@immutable
class LingAiConversationSession {
  const LingAiConversationSession({
    required this.id,
    required this.language,
    required this.startedAtIso,
    required this.userTurns,
    required this.aiTurns,
    required this.preview,
    required this.correctionsCount,
    required this.samplePhrases,
  });

  final String id;
  final String language;
  final String startedAtIso;
  final int userTurns;
  final int aiTurns;
  final String preview;
  final int correctionsCount;
  final List<String> samplePhrases;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'language': language,
        'startedAtIso': startedAtIso,
        'userTurns': userTurns,
        'aiTurns': aiTurns,
        'preview': preview,
        'correctionsCount': correctionsCount,
        'samplePhrases': samplePhrases,
      };

  static LingAiConversationSession? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString().trim();
    if (id.isEmpty) return null;
    final phrasesRaw = raw['samplePhrases'];
    return LingAiConversationSession(
      id: id,
      language: (raw['language'] ?? '').toString(),
      startedAtIso: (raw['startedAtIso'] ?? '').toString(),
      userTurns: (raw['userTurns'] is num) ? (raw['userTurns'] as num).toInt() : 0,
      aiTurns: (raw['aiTurns'] is num) ? (raw['aiTurns'] as num).toInt() : 0,
      preview: (raw['preview'] ?? '').toString(),
      correctionsCount: (raw['correctionsCount'] is num)
          ? (raw['correctionsCount'] as num).toInt()
          : 0,
      samplePhrases: phrasesRaw is List
          ? phrasesRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).take(5).toList()
          : const <String>[],
    );
  }

  /// Summarizes only the actual turns in [messages]. Never invents scores.
  static LingAiConversationSession fromTurns({
    required String id,
    required String language,
    required List<ConversationTurn> messages,
    DateTime? at,
  }) {
    var userTurns = 0;
    var aiTurns = 0;
    var correctionsCount = 0;
    var preview = '';
    final phrases = <String>[];

    for (final turn in messages) {
      if ((turn.userText ?? '').trim().isNotEmpty) {
        userTurns++;
        if (preview.isEmpty) {
          preview = turn.userText!.trim();
        }
      }
      final ai = turn.ai;
      if (ai != null) {
        aiTurns++;
        final target = ai.messageTarget.trim();
        if (target.isNotEmpty && phrases.length < 5 && !phrases.contains(target)) {
          phrases.add(target);
        }
        if (ai.correction.hasCorrection) {
          correctionsCount++;
        }
      }
    }

    return LingAiConversationSession(
      id: id,
      language: language,
      startedAtIso: (at ?? DateTime.now()).toIso8601String(),
      userTurns: userTurns,
      aiTurns: aiTurns,
      preview: preview.length > 90 ? '${preview.substring(0, 90)}…' : preview,
      correctionsCount: correctionsCount,
      samplePhrases: phrases,
    );
  }
}

/// Persists recent LingAI Conversation session summaries locally.
class LingAiConversationHistoryStore {
  LingAiConversationHistoryStore._();

  static const String _prefsKey = 'lingai_conversation_sessions_v1';
  static const int _maxSessions = 20;

  static Future<List<LingAiConversationSession>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return const <LingAiConversationSession>[];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <LingAiConversationSession>[];
      return decoded
          .map(LingAiConversationSession.fromJson)
          .whereType<LingAiConversationSession>()
          .toList();
    } catch (_) {
      return const <LingAiConversationSession>[];
    }
  }

  static Future<void> saveSession(LingAiConversationSession session) async {
    if (session.userTurns == 0 && session.aiTurns == 0) return;
    try {
      final existing = await load();
      final next = <LingAiConversationSession>[
        session,
        ...existing.where((s) => s.id != session.id),
      ].take(_maxSessions).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(next.map((s) => s.toJson()).toList()),
      );
    } catch (_) {
      // Non-fatal persistence helper.
    }
  }
}
