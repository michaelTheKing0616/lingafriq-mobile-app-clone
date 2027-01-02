import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:lingafriq/navigation/unlock_stages.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lessons finished on this device and the one-time prompts tied to them.
class JourneyRecord {
  const JourneyRecord({
    this.joined = false,
    this.guest = false,
    this.lessons = const [],
    this.lastLessonAt,
    this.avatarOffered = false,
    this.avatarChosen = false,
    this.validatedLevel,
    this.validatedLanguage,
    this.reports = const [],
  });

  /// True once the learner came through onboarding v2.
  final bool joined;
  final bool guest;
  final List<String> lessons;
  final DateTime? lastLessonAt;
  final bool avatarOffered;
  final bool avatarChosen;

  /// Server-validated level from a retake (F-012 AC3).
  final String? validatedLevel;
  final String? validatedLanguage;

  /// The validated level when it belongs to [language].
  String? levelFor(String? language) {
    if (validatedLanguage == null || language == null) return validatedLevel;
    return journeyLanguageCode(language) == validatedLanguage
        ? validatedLevel
        : null;
  }

  final List<String> reports;

  int get lessonsDone => lessons.length;

  bool get avatarOpen =>
      AvatarUnlock.isOpen(joinedInV2: joined, lessonsDone: lessonsDone);

  bool get avatarDue => joined && avatarOpen && !avatarOffered && !avatarChosen;

  Set<String> doneIn(String code) => {
    for (final l in lessons)
      if (l.startsWith('$code:')) l.substring(code.length + 1),
  };

  JourneyRecord copyWith({
    bool? joined,
    bool? guest,
    List<String>? lessons,
    DateTime? lastLessonAt,
    bool? avatarOffered,
    bool? avatarChosen,
    String? validatedLevel,
    String? validatedLanguage,
    List<String>? reports,
  }) => JourneyRecord(
    joined: joined ?? this.joined,
    guest: guest ?? this.guest,
    lessons: lessons ?? this.lessons,
    lastLessonAt: lastLessonAt ?? this.lastLessonAt,
    avatarOffered: avatarOffered ?? this.avatarOffered,
    avatarChosen: avatarChosen ?? this.avatarChosen,
    validatedLevel: validatedLevel ?? this.validatedLevel,
    validatedLanguage: validatedLanguage ?? this.validatedLanguage,
    reports: reports ?? this.reports,
  );

  Map<String, Object?> toJson() => {
    'joined': joined,
    'guest': guest,
    'lessons': lessons,
    if (lastLessonAt != null) 'last_lesson_at': lastLessonAt!.toIso8601String(),
    'avatar_offered': avatarOffered,
    'avatar_chosen': avatarChosen,
    if (validatedLevel != null) 'validated_level': validatedLevel,
    if (validatedLanguage != null) 'validated_language': validatedLanguage,
    'reports': reports,
  };

  factory JourneyRecord.fromJson(Map<String, dynamic> j) {
    List<String> list(Object? v) => v is List
        ? [
            for (final e in v)
              if (e is String) e,
          ]
        : const [];
    return JourneyRecord(
      joined: j['joined'] == true,
      guest: j['guest'] == true,
      lessons: list(j['lessons']),
      lastLessonAt: DateTime.tryParse('${j['last_lesson_at']}'),
      avatarOffered: j['avatar_offered'] == true,
      avatarChosen: j['avatar_chosen'] == true,
      validatedLevel: j['validated_level'] is String
          ? j['validated_level'] as String
          : null,
      validatedLanguage: j['validated_language'] is String
          ? j['validated_language'] as String
          : null,
      reports: list(j['reports']),
    );
  }
}

/// ISO code for a code or a curriculum name such as `yoruba`.
String journeyLanguageCode(String raw) {
  final v = raw.trim().toLowerCase();
  if (v == 'nigerian_pidgin' || v == 'nigerian pidgin') return 'pcm';
  return SupportedLanguages.getLanguageCode(v);
}

/// Server-validated level for the path of [language], if any.
Future<String?> readPathLevel(String? language) async {
  final prefs = await SharedPreferences.getInstance();
  return JourneyProgressStore(prefs).read().levelFor(language);
}

class JourneyProgressStore {
  const JourneyProgressStore(this._prefs);
  static const key = 'onboarding_v2_progress';
  static const _maxReports = 50;
  final SharedPreferences _prefs;

  /// Ticks after every write, so open screens can refresh.
  static final changes = ValueNotifier<int>(0);

  JourneyRecord read() {
    final raw = _prefs.get(key);
    if (raw is! String) return const JourneyRecord();
    try {
      final j = jsonDecode(raw);
      if (j is Map<String, dynamic>) return JourneyRecord.fromJson(j);
    } on FormatException catch (e) {
      logger.warn('progress unreadable', tag: 'onboarding_v2', error: e);
    }
    return const JourneyRecord();
  }

  Future<JourneyRecord> update(
    JourneyRecord Function(JourneyRecord) change,
  ) async {
    final next = change(read());
    if (!await _prefs.setString(key, jsonEncode(next.toJson()))) {
      throw StateError('progress_not_saved');
    }
    changes.value++;
    return next;
  }

  Future<JourneyRecord> recordLesson(String id, DateTime at) => update(
    (p) => p.copyWith(
      lessons: p.lessons.contains(id) ? p.lessons : [...p.lessons, id],
      lastLessonAt: at,
    ),
  );

  Future<JourneyRecord> report(String wordId) => update(
    (p) => p.reports.contains(wordId) || p.reports.length >= _maxReports
        ? p
        : p.copyWith(reports: [...p.reports, wordId]),
  );

  /// Hook for lessons finished elsewhere in the app. Only v2 learners are
  /// counted, and a storage failure never breaks the lesson.
  static Future<void> noteAppLesson(String id) async {
    try {
      final store = JourneyProgressStore(await SharedPreferences.getInstance());
      if (store.read().joined) {
        await store.recordLesson('app:$id', DateTime.now());
      }
    } catch (e) {
      logger.warn('lesson not counted', tag: 'onboarding_v2', error: e);
    }
  }

  /// Counts each server lesson once, from its completion endpoint.
  static Future<void> noteCompletedEndpoint(String endpoint) async {
    final m = RegExp(r'lessons/([^/]+)/lessons/').firstMatch(endpoint);
    if (m != null) await noteAppLesson(m[1]!);
  }

  static Future<void> noteValidatedLevel(
    String level, [
    String? language,
  ]) async {
    try {
      final store = JourneyProgressStore(await SharedPreferences.getInstance());
      await store.update(
        (p) => p.copyWith(
          validatedLevel: level.trim().toUpperCase(),
          validatedLanguage: language == null
              ? null
              : journeyLanguageCode(language),
        ),
      );
    } catch (e) {
      logger.warn('level not saved', tag: 'onboarding_v2', error: e);
    }
  }
}
