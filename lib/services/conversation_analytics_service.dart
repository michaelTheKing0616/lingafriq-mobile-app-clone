// Conversation Analytics Service
// Tracks conversation metrics and reads scores only from a real scorer.
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../games/gamekit/game_scoring.dart';
import '../models/conversation_analytics_model.dart';
import '../providers/user_provider.dart';

import 'package:lingafriq/services/conversation_analytics_scope.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// What a Speak insights load is showing.
enum SpeakInsightStatus { loading, empty, error, offline, ready }

/// How a pronunciation or tone score may be painted.
enum ScorerReadoutKind { number, unsure, practice, hidden }

/// A scorer result the screen is allowed to paint.
///
/// [hidden] means the scorer was missing. [practice] means it was not the
/// real scorer. Neither carries a number.
class ScorerReadout {
  const ScorerReadout._(this.kind, this.percent);

  const ScorerReadout.number(int percent)
    : this._(ScorerReadoutKind.number, percent);

  const ScorerReadout.unsure() : this._(ScorerReadoutKind.unsure, null);

  const ScorerReadout.practice() : this._(ScorerReadoutKind.practice, null);

  const ScorerReadout.hidden() : this._(ScorerReadoutKind.hidden, null);

  final ScorerReadoutKind kind;
  final int? percent;
}

/// Metadata value that marks a score from [GameScoreSource.realScorer].
const String realScorerSource = 'real_scorer';

/// Storage failed, or the phone is offline. The screen drops what it showed.
class SpeakDataUnavailable implements Exception {
  const SpeakDataUnavailable({this.offline = false});

  final bool offline;
}

/// Percent from a real scorer result. Missing, unsure, unavailable, local,
/// and any other source return null so a screen cannot paint a stand-in.
int? shownScorerPercent(GameScore score) {
  if (score.source != GameScoreSource.realScorer) return null;
  if (score.isUnsure || score.honestPracticeMode) return null;
  final double accuracy = score.accuracy;
  if (!accuracy.isFinite || accuracy < 0 || accuracy > 1) return null;
  return (accuracy * 100).round();
}

/// Page readout for one scorer result. A null score is missing, so no number.
ScorerReadout scorerReadout(GameScore? score) {
  if (score == null) return const ScorerReadout.hidden();
  if (score.isUnsure) return const ScorerReadout.unsure();
  if (score.honestPracticeMode ||
      score.source == GameScoreSource.honestPractice ||
      score.source == GameScoreSource.scorerUnavailable ||
      score.source != GameScoreSource.realScorer) {
    return const ScorerReadout.practice();
  }
  final int? percent = shownScorerPercent(score);
  if (percent == null) return const ScorerReadout.practice();
  return ScorerReadout.number(percent);
}

/// Pronunciation or tone score stored on a session.
///
/// [kind] is `pronunciation` or `tone`. A fluency field with no real scorer
/// source is ignored, including when the stored number is 0, 80, or 100.
GameScore? scoreFromMetadata(Map<String, dynamic> metadata, String kind) {
  final String specific = metadata['${kind}_source']?.toString().trim() ?? '';
  final String shared = metadata['score_source']?.toString().trim() ?? '';
  final String source = specific.isNotEmpty ? specific : shared;
  if (source.isEmpty) return null;
  if (source == 'unsure') {
    return GameScore.unsure(message: 'unsure');
  }
  if (source == 'unavailable' || source == 'scorer_unavailable') {
    return GameScore.scorerError(message: 'unavailable');
  }
  if (source != realScorerSource) {
    return GameScore.honestPractice(message: 'not real');
  }
  final Object? raw = metadata['${kind}_accuracy'];
  if (raw is! num) return null;
  final double accuracy = raw.toDouble();
  if (!accuracy.isFinite || accuracy < 0 || accuracy > 1) return null;
  return GameScore(
    accuracy: accuracy,
    isPerfect: accuracy >= 1,
    isFail: accuracy < 0.4,
    countsForRewards: true,
    source: GameScoreSource.realScorer,
    scorerVersion: metadata['scorer_version']?.toString(),
  );
}

/// Account whose chat insights are in use. Null when signed out.
final conversationOwnerProvider = Provider<String?>(
  (ref) => ref.watch(userProvider.select((u) => u?.id.toString())),
);

typedef ConversationSyncQueue = Future<void> Function(Map<String, dynamic>);

final conversationSyncQueueProvider = Provider<ConversationSyncQueue>(
  (ref) =>
      (data) => PersistedOutboxService.instance.enqueue(
        type: 'progress_sync',
        data: data,
      ),
);

/// A new service for each account, so no cache crosses accounts.
final conversationAnalyticsServiceProvider =
    Provider<ConversationAnalyticsService>((ref) {
      final owner = ref.watch(conversationOwnerProvider);
      final container = ref.container;
      final service = ConversationAnalyticsService(
        owner,
        ref.read(conversationSyncQueueProvider),
        // Riverpod may rebuild late, so ask who is signed in right now.
        isCurrent: () => container.read(conversationOwnerProvider) == owner,
      );
      ref.onDispose(service.close);
      return service;
    });

/// Deletes [account]'s chat insights on this device, queued uploads too.
/// Never throws, so it cannot stop a sign-out.
Future<void> forgetConversationAnalytics(String? account) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final owner = account ?? JourneyAccountScope(prefs).owner;
    if (owner == null) {
      await ConversationAnalyticsScope.discardLegacy(prefs);
      return;
    }
    await ConversationAnalyticsScope.forget(prefs, owner);
    await PersistedOutboxService.instance.discardWhere(
      (type, data) => ConversationAnalyticsScope.isSyncOf(owner, type, data),
    );
  } catch (e) {
    logger.error('chat insights not deleted', tag: _tag, error: e);
  }
}

const _tag = 'conversation_analytics';

/// Chat insights of one account. Without an account nothing is kept.
class ConversationAnalyticsService {
  ConversationAnalyticsService(this.owner, this._queue, {this.isCurrent});

  final String? owner;
  final bool Function()? isCurrent;
  final ConversationSyncQueue _queue;
  ConversationAnalytics? _cachedAnalytics;
  bool _closed = false;
  Future<void> _writes = Future<void>.value();

  /// Stops this service once its account signed out or was replaced.
  void close() {
    _closed = true;
    _cachedAnalytics = null;
  }

  String? get _account {
    final o = owner;
    if (_closed || o == null || ConversationAnalyticsScope.isForgotten(o)) {
      return null;
    }
    if (isCurrent?.call() == false) {
      close();
      return null;
    }
    return o;
  }

  Future<SharedPreferences> _prefs() async {
    final prefs = await SharedPreferences.getInstance();
    await ConversationAnalyticsScope.discardLegacy(prefs);
    return prefs;
  }

  /// Saved analytics for [language]. Null means nothing is stored.
  ///
  /// Throws when storage cannot be read so the screen can show an error
  /// instead of a made-up count.
  Future<ConversationAnalytics?> readStored(String language) async {
    final String name = language.trim();
    final SharedPreferences prefs = await _prefs();
    if (name.isEmpty) return null;
    final account = _account;
    if (account == null) return null;
    final String? raw = prefs.getString(
      ConversationAnalyticsScope.keyFor(account, name),
    );
    if (raw == null || raw.trim().isEmpty) return null;
    final ConversationAnalytics parsed = ConversationAnalytics.fromJsonString(
      raw,
    );
    _cachedAnalytics = parsed;
    if (parsed.sessions.isEmpty) return null;
    final String storedLanguage = parsed.language.trim();
    if (storedLanguage.isNotEmpty && storedLanguage != name) return null;
    return parsed;
  }

  /// Saved analytics for any language. Null means nothing is stored.
  ///
  /// Used when Speak opens Coach insights without a language argument.
  Future<ConversationAnalytics?> readAnyStored() async {
    final SharedPreferences prefs = await _prefs();
    final account = _account;
    if (account == null) return null;
    final prefix = ConversationAnalyticsScope.prefixFor(account);
    ConversationAnalytics? latest;
    DateTime? latestAt;
    for (final String key in prefs.getKeys()) {
      if (!key.startsWith(prefix)) continue;
      final String language = key.substring(prefix.length);
      if (language.trim().isEmpty) continue;
      final ConversationAnalytics? stored = await readStored(language);
      if (stored == null) continue;
      final DateTime? at = stored.lastActivity;
      if (latest == null ||
          (at != null && (latestAt == null || at.isAfter(latestAt)))) {
        latest = stored;
        latestAt = at;
      }
    }
    return _account == null ? null : latest;
  }

  /// Load conversation analytics from local storage
  Future<ConversationAnalytics> loadAnalytics(String language) async {
    final empty = ConversationAnalytics(language: language);
    if (_account == null) return empty;
    if (_cachedAnalytics != null && _cachedAnalytics!.language == language) {
      return _cachedAnalytics!;
    }

    try {
      final prefs = await _prefs();
      final account = _account;
      if (account == null) return empty;
      final analyticsJson = prefs.getString(
        ConversationAnalyticsScope.keyFor(account, language),
      );

      if (analyticsJson != null && analyticsJson.isNotEmpty) {
        final parsed = ConversationAnalytics.fromJsonString(analyticsJson);
        if (parsed.language == language) {
          _cachedAnalytics = parsed;
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('Error loading conversation analytics: $e');
    }

    if (_account != null) _cachedAnalytics = empty;
    return empty;
  }

  /// Save conversation analytics to local storage
  Future<void> saveAnalytics(
    ConversationAnalytics analytics, {
    bool sync = true,
  }) async {
    try {
      if (_account == null) return;
      final prefs = await _prefs();
      final account = _account;
      if (account == null) return;
      await prefs.setString(
        ConversationAnalyticsScope.keyFor(account, analytics.language),
        analytics.toJsonString(),
      );
      if (_account == null) return;
      _cachedAnalytics = analytics;

      // Sync to backend
      if (sync) await _syncToBackend(account, analytics);
    } catch (e) {
      debugPrint('Error saving conversation analytics: $e');
    }
  }

  /// Record a conversation session. A session with a known id replaces the
  /// stored one. Writes run one at a time so none is lost.
  Future<void> recordSession(ConversationSession session, {bool sync = true}) {
    final write = _writes.then((_) => _record(session, sync));
    _writes = write.catchError((Object e) {
      debugPrint('Error recording conversation session: $e');
    });
    return write;
  }

  Future<void> _record(ConversationSession session, bool sync) async {
    final analytics = await loadAnalytics(session.language);

    // Add session
    final updatedSessions = [
      session,
      ...analytics.sessions.where(
        (s) => session.sessionId.isEmpty || s.sessionId != session.sessionId,
      ),
    ].take(50).toList(); // Keep last 50

    // Recalculate analytics
    final updatedAnalytics = ConversationAnalytics.fromJson({
      'language': analytics.language,
      'sessions': updatedSessions.map((s) => s.toJson()).toList(),
      'last_activity': DateTime.now().toIso8601String(),
    });

    await saveAnalytics(updatedAnalytics, sync: sync);
  }

  /// Get topic suggestions based on conversation history
  Future<List<String>> getTopicSuggestions(String language) async {
    final analytics = await loadAnalytics(language);

    // Get topics that haven't been covered much
    final allCommonTopics = [
      'Greetings',
      'Weather',
      'Food',
      'Travel',
      'Hobbies',
      'Family',
      'Work',
      'Shopping',
      'Health',
      'Education',
      'Entertainment',
      'Sports',
      'Technology',
      'Culture',
      'History',
    ];

    // Find topics with low frequency
    final suggestions = <String>[];
    for (final topic in allCommonTopics) {
      final frequency = analytics.topicFrequency[topic] ?? 0;
      if (frequency < 3) {
        suggestions.add(topic);
      }
    }

    // If all topics are covered, suggest new ones
    if (suggestions.isEmpty) {
      suggestions.addAll([
        'Future Plans',
        'Opinions',
        'Comparisons',
        'Hypotheticals',
        'Stories',
      ]);
    }

    return suggestions.take(5).toList();
  }

  /// Queues [analytics] for [account], the owner of the data.
  Future<void> _syncToBackend(
    String account,
    ConversationAnalytics analytics,
  ) async {
    try {
      if (_account != account) return;
      await _queue({
        'user_id': account,
        JourneyAccountScope.outboxOwnerField: account,
        'type': ConversationAnalyticsScope.syncType,
        'language': analytics.language,
        'analytics': analytics.toJson(),
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error syncing conversation analytics: $e');
    }
  }

  /// Clear cached analytics
  void clearCache() {
    _cachedAnalytics = null;
  }
}
