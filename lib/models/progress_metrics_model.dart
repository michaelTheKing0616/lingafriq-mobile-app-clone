import 'dart:convert';

/// On-device and server progress counters.
///
/// Numeric fields stay non-null so existing recorders can add to them.
/// Presence flags distinguish a stored 0 from a missing value. Callers that
/// paint Progress must use the flags and must not treat a missing count as 0.
class ProgressMetrics {
  final int wordsLearned;
  final double listeningHours;
  final double speakingHours;
  final double readingWords;
  final int writtenWords;
  final int knownWords;
  final double timeSpentMinutes;
  final DateTime? lastUpdated;
  final Map<String, int> wordsByLanguage; // language -> word count
  final Map<String, double> timeByActivity; // activity -> hours

  final bool hasWordsLearned;
  final bool hasListeningHours;
  final bool hasSpeakingHours;
  final bool hasReadingWords;
  final bool hasWrittenWords;
  final bool hasKnownWords;
  final bool hasTimeSpentMinutes;

  ProgressMetrics({
    required this.wordsLearned,
    required this.listeningHours,
    required this.speakingHours,
    required this.readingWords,
    required this.writtenWords,
    required this.knownWords,
    required this.timeSpentMinutes,
    required this.lastUpdated,
    this.wordsByLanguage = const {},
    this.timeByActivity = const {},
    this.hasWordsLearned = true,
    this.hasListeningHours = true,
    this.hasSpeakingHours = true,
    this.hasReadingWords = true,
    this.hasWrittenWords = true,
    this.hasKnownWords = true,
    this.hasTimeSpentMinutes = true,
  });

  /// No stored payload has been read yet. Counts are placeholders only.
  factory ProgressMetrics.missing() => ProgressMetrics(
    wordsLearned: 0,
    listeningHours: 0.0,
    speakingHours: 0.0,
    readingWords: 0.0,
    writtenWords: 0,
    knownWords: 0,
    timeSpentMinutes: 0.0,
    lastUpdated: null,
    hasWordsLearned: false,
    hasListeningHours: false,
    hasSpeakingHours: false,
    hasReadingWords: false,
    hasWrittenWords: false,
    hasKnownWords: false,
    hasTimeSpentMinutes: false,
  );

  bool get hasAnyStoredCount =>
      hasWordsLearned ||
      hasListeningHours ||
      hasSpeakingHours ||
      hasReadingWords ||
      hasWrittenWords ||
      hasKnownWords ||
      hasTimeSpentMinutes;

  double get timeSpentHours => timeSpentMinutes / 60.0;
  double get totalLearningTime =>
      listeningHours + speakingHours + (timeSpentMinutes / 60.0);

  Map<String, dynamic> toMap() => {
    if (hasWordsLearned) 'wordsLearned': wordsLearned,
    if (hasListeningHours) 'listeningHours': listeningHours,
    if (hasSpeakingHours) 'speakingHours': speakingHours,
    if (hasReadingWords) 'readingWords': readingWords,
    if (hasWrittenWords) 'writtenWords': writtenWords,
    if (hasKnownWords) 'knownWords': knownWords,
    if (hasTimeSpentMinutes) 'timeSpentMinutes': timeSpentMinutes,
    if (lastUpdated != null) 'lastUpdated': lastUpdated!.toIso8601String(),
    'wordsByLanguage': wordsByLanguage,
    'timeByActivity': timeByActivity,
  };

  factory ProgressMetrics.fromMap(Map<String, dynamic> map) {
    DateTime? lastUpdated;
    if (map.containsKey('lastUpdated') && map['lastUpdated'] != null) {
      lastUpdated = DateTime.parse(map['lastUpdated'].toString());
    }
    return ProgressMetrics(
      wordsLearned: _readInt(map, 'wordsLearned'),
      listeningHours: _readDouble(map, 'listeningHours'),
      speakingHours: _readDouble(map, 'speakingHours'),
      readingWords: _readDouble(map, 'readingWords'),
      writtenWords: _readInt(map, 'writtenWords'),
      knownWords: _readInt(map, 'knownWords'),
      timeSpentMinutes: _readDouble(map, 'timeSpentMinutes'),
      lastUpdated: lastUpdated,
      wordsByLanguage: _readIntMap(map['wordsByLanguage']),
      timeByActivity: _readDoubleMap(map['timeByActivity']),
      hasWordsLearned: _hasValue(map, 'wordsLearned'),
      hasListeningHours: _hasValue(map, 'listeningHours'),
      hasSpeakingHours: _hasValue(map, 'speakingHours'),
      hasReadingWords: _hasValue(map, 'readingWords'),
      hasWrittenWords: _hasValue(map, 'writtenWords'),
      hasKnownWords: _hasValue(map, 'knownWords'),
      hasTimeSpentMinutes: _hasValue(map, 'timeSpentMinutes'),
    );
  }

  String toJson() => jsonEncode(toMap());
  factory ProgressMetrics.fromJson(String json) =>
      ProgressMetrics.fromMap(jsonDecode(json) as Map<String, dynamic>);

  /// Overlay [incoming] stored fields onto this snapshot. Missing incoming
  /// fields keep the previously stored value.
  ProgressMetrics mergeStored(ProgressMetrics incoming) => ProgressMetrics(
    wordsLearned: incoming.hasWordsLearned
        ? incoming.wordsLearned
        : wordsLearned,
    listeningHours: incoming.hasListeningHours
        ? incoming.listeningHours
        : listeningHours,
    speakingHours: incoming.hasSpeakingHours
        ? incoming.speakingHours
        : speakingHours,
    readingWords: incoming.hasReadingWords
        ? incoming.readingWords
        : readingWords,
    writtenWords: incoming.hasWrittenWords
        ? incoming.writtenWords
        : writtenWords,
    knownWords: incoming.hasKnownWords ? incoming.knownWords : knownWords,
    timeSpentMinutes: incoming.hasTimeSpentMinutes
        ? incoming.timeSpentMinutes
        : timeSpentMinutes,
    lastUpdated: incoming.lastUpdated ?? lastUpdated,
    wordsByLanguage: incoming.wordsByLanguage.isNotEmpty
        ? incoming.wordsByLanguage
        : wordsByLanguage,
    timeByActivity: incoming.timeByActivity.isNotEmpty
        ? incoming.timeByActivity
        : timeByActivity,
    hasWordsLearned: hasWordsLearned || incoming.hasWordsLearned,
    hasListeningHours: hasListeningHours || incoming.hasListeningHours,
    hasSpeakingHours: hasSpeakingHours || incoming.hasSpeakingHours,
    hasReadingWords: hasReadingWords || incoming.hasReadingWords,
    hasWrittenWords: hasWrittenWords || incoming.hasWrittenWords,
    hasKnownWords: hasKnownWords || incoming.hasKnownWords,
    hasTimeSpentMinutes: hasTimeSpentMinutes || incoming.hasTimeSpentMinutes,
  );

  ProgressMetrics copyWith({
    int? wordsLearned,
    double? listeningHours,
    double? speakingHours,
    double? readingWords,
    int? writtenWords,
    int? knownWords,
    double? timeSpentMinutes,
    DateTime? lastUpdated,
    Map<String, int>? wordsByLanguage,
    Map<String, double>? timeByActivity,
  }) => ProgressMetrics(
    wordsLearned: wordsLearned ?? this.wordsLearned,
    listeningHours: listeningHours ?? this.listeningHours,
    speakingHours: speakingHours ?? this.speakingHours,
    readingWords: readingWords ?? this.readingWords,
    writtenWords: writtenWords ?? this.writtenWords,
    knownWords: knownWords ?? this.knownWords,
    timeSpentMinutes: timeSpentMinutes ?? this.timeSpentMinutes,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    wordsByLanguage: wordsByLanguage ?? this.wordsByLanguage,
    timeByActivity: timeByActivity ?? this.timeByActivity,
    hasWordsLearned: wordsLearned != null || hasWordsLearned,
    hasListeningHours: listeningHours != null || hasListeningHours,
    hasSpeakingHours: speakingHours != null || hasSpeakingHours,
    hasReadingWords: readingWords != null || hasReadingWords,
    hasWrittenWords: writtenWords != null || hasWrittenWords,
    hasKnownWords: knownWords != null || hasKnownWords,
    hasTimeSpentMinutes: timeSpentMinutes != null || hasTimeSpentMinutes,
  );
}

bool _hasValue(Map<String, dynamic> map, String key) =>
    map.containsKey(key) && map[key] != null;

int _readInt(Map<String, dynamic> map, String key) {
  if (!_hasValue(map, key)) return 0;
  final value = map[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('ProgressMetrics.$key is not a stored number');
}

double _readDouble(Map<String, dynamic> map, String key) {
  if (!_hasValue(map, key)) return 0;
  final value = map[key];
  if (value is num) return value.toDouble();
  throw FormatException('ProgressMetrics.$key is not a stored number');
}

Map<String, int> _readIntMap(dynamic raw) {
  if (raw == null) return {};
  if (raw is! Map) {
    throw const FormatException('ProgressMetrics map field is malformed');
  }
  return raw.map((key, value) {
    if (value is! num) {
      throw const FormatException('ProgressMetrics map field is malformed');
    }
    return MapEntry(key.toString(), value.toInt());
  });
}

Map<String, double> _readDoubleMap(dynamic raw) {
  if (raw == null) return {};
  if (raw is! Map) {
    throw const FormatException('ProgressMetrics map field is malformed');
  }
  return raw.map((key, value) {
    if (value is! num) {
      throw const FormatException('ProgressMetrics map field is malformed');
    }
    return MapEntry(key.toString(), value.toDouble());
  });
}
