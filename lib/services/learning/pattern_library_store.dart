import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A grammar pattern unlocked by solving a Grammar Detective case that stored
/// that pattern (F-065 AC2). Only the stored pattern text is kept.
class UnlockedGrammarPattern {
  const UnlockedGrammarPattern({
    required this.pattern,
    required this.language,
    required this.caseId,
    required this.unlockedAt,
  });

  final String pattern;
  final String language;
  final String caseId;
  final DateTime unlockedAt;

  Map<String, dynamic> toJson() => {
        'pattern': pattern,
        'language': language,
        'case_id': caseId,
        'unlocked_at': unlockedAt.toUtc().toIso8601String(),
      };

  static UnlockedGrammarPattern? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final pattern = raw['pattern']?.toString().trim() ?? '';
    final unlockedAt =
        DateTime.tryParse(raw['unlocked_at']?.toString() ?? '');
    if (pattern.isEmpty || unlockedAt == null) return null;
    return UnlockedGrammarPattern(
      pattern: pattern,
      language: raw['language']?.toString() ?? '',
      caseId: raw['case_id']?.toString() ?? '',
      unlockedAt: unlockedAt,
    );
  }
}

/// Local Pattern Library of unlocked grammar patterns.
class PatternLibraryStore {
  PatternLibraryStore._();

  static const String prefsKey = 'pattern_library_unlocked_v1';

  static Future<List<UnlockedGrammarPattern>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (UnlockedGrammarPattern.fromJson(item) case final p?) p,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Unlocks [pattern] for [language] once. Returns true when newly unlocked.
  /// A blank pattern unlocks nothing.
  static Future<bool> unlock({
    required String? pattern,
    required String language,
    required String caseId,
    DateTime? now,
  }) async {
    final text = pattern?.trim() ?? '';
    if (text.isEmpty) return false;
    final current = await load();
    final exists = current.any(
      (p) =>
          p.pattern == text &&
          p.language.toLowerCase() == language.trim().toLowerCase(),
    );
    if (exists) return false;
    final next = [
      ...current,
      UnlockedGrammarPattern(
        pattern: text,
        language: language.trim(),
        caseId: caseId,
        unlockedAt: now ?? DateTime.now(),
      ),
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      prefsKey,
      jsonEncode([for (final p in next) p.toJson()]),
    );
    return true;
  }
}
