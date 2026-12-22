import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/progress_metrics_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'base_provider.dart';
import '../utils/structured_logger.dart';

final progressTrackingProvider = NotifierProvider<ProgressTrackingProvider, BaseProviderState>(() {
  return ProgressTrackingProvider();
});

class ProgressTrackingProvider extends Notifier<BaseProviderState> with BaseProviderMixin {
  ProgressMetrics _metrics = ProgressMetrics.missing();

  final List<ProgressMetrics> _history = []; // Daily history for charts

  bool _hasStoredPayload = false;
  Object? _loadError;

  ProgressMetrics get metrics => _metrics;
  List<ProgressMetrics> get history => List.unmodifiable(_history);
  bool get hasStoredPayload => _hasStoredPayload;
  Object? get loadError => _loadError;

  /// Completes once the on-device metrics and history have been read.
  Future<void> get loaded => _loaded;
  Future<void> _loaded = Future.value();

  @override
  BaseProviderState build() {
    _loaded = _bootstrap();
    ref.onDispose(() {
      _outboxMergeTimer?.cancel();
      if (_pendingOutboxMerge.isNotEmpty) {
        unawaited(_flushPendingOutboxMerge());
      }
    });
    return BaseProviderState();
  }

  /// Re-reads stored metrics. Used by Progress Retry after a failed load.
  Future<void> reload() {
    _metrics = ProgressMetrics.missing();
    _history.clear();
    _hasStoredPayload = false;
    _loadError = null;
    _loaded = _bootstrap();
    return _loaded;
  }

  Future<void> _bootstrap() async {
    try {
      await Future.wait([_loadMetrics(), _loadHistory()]);
      if (!_hasStoredPayload) {
        await _syncWithBackend(requiredWhenEmpty: true);
      } else {
        unawaited(_syncWithBackend(requiredWhenEmpty: false));
      }
    } catch (e) {
      _loadError = e;
      rethrow;
    }
  }

  Future<void> _syncWithBackend({required bool requiredWhenEmpty}) async {
    try {
      final backendMetrics = await _fetchBackendMetrics();
      if (backendMetrics.isNotEmpty) {
        final incoming = ProgressMetrics.fromMap(backendMetrics);
        _metrics = _hasStoredPayload ? _metrics.mergeStored(incoming) : incoming;
        _hasStoredPayload = _hasStoredPayload || incoming.hasAnyStoredCount || incoming.lastUpdated != null;
        await _saveMetrics();
        state = state.copyWith();
      }
    } catch (e) {
      logger.error('Error syncing progress metrics with backend', tag: 'progress-tracking', error: e);
      if (requiredWhenEmpty && !_hasStoredPayload) {
        _loadError = e;
        rethrow;
      }
    }
  }

  /// GET stored server metrics. Failures throw so an empty local store cannot
  /// be painted as a zero dashboard.
  Future<Map<String, dynamic>> _fetchBackendMetrics() async {
    final res = await ref.read(client).get(
      ApiContract.url(ApiContract.gamification.progress),
    );
    if (res.statusCode == 200 && res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    throw StateError('Progress metrics request failed');
  }

  void recordWordsLearned(int count, {String? language}) {
    _metrics = _metrics.copyWith(
      wordsLearned: _metrics.wordsLearned + count,
      knownWords: _metrics.knownWords + count,
      lastUpdated: DateTime.now(),
      wordsByLanguage: {
        ..._metrics.wordsByLanguage,
        if (language != null)
          language: (_metrics.wordsByLanguage[language] ?? 0) + count,
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    _scheduleDebouncedProgressOutbox({
      'words_learned': count,
      'known_words': count,
      if (language != null) 'words_by_language': {language: count},
    });
    state = state.copyWith();
  }

  void recordListeningTime(double minutes) {
    _metrics = _metrics.copyWith(
      listeningHours: _metrics.listeningHours + (minutes / 60.0),
      timeSpentMinutes: _metrics.timeSpentMinutes + minutes,
      lastUpdated: DateTime.now(),
      timeByActivity: {
        ..._metrics.timeByActivity,
        'listening': (_metrics.timeByActivity['listening'] ?? 0.0) + (minutes / 60.0),
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    final lh = minutes / 60.0;
    _scheduleDebouncedProgressOutbox({
      'listening_hours': lh,
      'time_spent_minutes': minutes,
      'time_by_activity': {'listening': lh},
    });
    state = state.copyWith();
  }

  void recordSpeakingTime(double minutes) {
    _metrics = _metrics.copyWith(
      speakingHours: _metrics.speakingHours + (minutes / 60.0),
      timeSpentMinutes: _metrics.timeSpentMinutes + minutes,
      lastUpdated: DateTime.now(),
      timeByActivity: {
        ..._metrics.timeByActivity,
        'speaking': (_metrics.timeByActivity['speaking'] ?? 0.0) + (minutes / 60.0),
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    final sh = minutes / 60.0;
    _scheduleDebouncedProgressOutbox({
      'speaking_hours': sh,
      'time_spent_minutes': minutes,
      'time_by_activity': {'speaking': sh},
    });
    state = state.copyWith();
  }

  void recordReadingWords(int count) {
    _metrics = _metrics.copyWith(
      readingWords: _metrics.readingWords + count,
      timeSpentMinutes: _metrics.timeSpentMinutes + (count / 200.0), // Estimate: 200 words/min
      lastUpdated: DateTime.now(),
      timeByActivity: {
        ..._metrics.timeByActivity,
        'reading': (_metrics.timeByActivity['reading'] ?? 0.0) + (count / 200.0 / 60.0),
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    final readAct = count / 200.0 / 60.0;
    _scheduleDebouncedProgressOutbox({
      'reading_words': count,
      'time_spent_minutes': count / 200.0,
      'time_by_activity': {'reading': readAct},
    });
    state = state.copyWith();
  }

  void recordWrittenWords(int count) {
    _metrics = _metrics.copyWith(
      writtenWords: _metrics.writtenWords + count,
      timeSpentMinutes: _metrics.timeSpentMinutes + (count / 50.0), // Estimate: 50 words/min
      lastUpdated: DateTime.now(),
      timeByActivity: {
        ..._metrics.timeByActivity,
        'writing': (_metrics.timeByActivity['writing'] ?? 0.0) + (count / 50.0 / 60.0),
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    final wAct = count / 50.0 / 60.0;
    _scheduleDebouncedProgressOutbox({
      'written_words': count,
      'time_spent_minutes': count / 50.0,
      'time_by_activity': {'writing': wAct},
    });
    state = state.copyWith();
  }

  void recordActivityTime(String activity, double minutes) {
    _metrics = _metrics.copyWith(
      timeSpentMinutes: _metrics.timeSpentMinutes + minutes,
      lastUpdated: DateTime.now(),
      timeByActivity: {
        ..._metrics.timeByActivity,
        activity: (_metrics.timeByActivity[activity] ?? 0.0) + (minutes / 60.0),
      },
    );
    _hasStoredPayload = true;
    _saveMetrics();
    _updateDailyHistory();
    final actHours = minutes / 60.0;
    _scheduleDebouncedProgressOutbox({
      'time_spent_minutes': minutes,
      'time_by_activity': {activity: actHours},
    });
    state = state.copyWith();
  }

  /// Pending incremental payload for `POST /api/v2/sync/outbox/push` (`progress_metrics_merge`).
  final Map<String, dynamic> _pendingOutboxMerge = {};
  Timer? _outboxMergeTimer;

  static const Duration _outboxMergeDebounce = Duration(seconds: 5);

  void _scheduleDebouncedProgressOutbox(Map<String, dynamic> delta) {
    _mergeIntoPendingOutbox(delta);
    _outboxMergeTimer?.cancel();
    _outboxMergeTimer = Timer(_outboxMergeDebounce, () {
      unawaited(_flushPendingOutboxMerge());
    });
  }

  void _mergeIntoPendingOutbox(Map<String, dynamic> delta) {
    for (final e in delta.entries) {
      final k = e.key;
      final v = e.value;
      if (k == 'words_by_language' && v is Map) {
        final cur = Map<String, dynamic>.from(
          (_pendingOutboxMerge['words_by_language'] as Map?)?.cast<String, dynamic>() ?? {},
        );
        v.forEach((lang, n) {
          if (n is num) {
            cur[lang.toString()] = (cur[lang.toString()] as num? ?? 0) + n;
          }
        });
        _pendingOutboxMerge['words_by_language'] = cur;
      } else if (k == 'time_by_activity' && v is Map) {
        final cur = Map<String, dynamic>.from(
          (_pendingOutboxMerge['time_by_activity'] as Map?)?.cast<String, dynamic>() ?? {},
        );
        v.forEach((act, n) {
          if (n is num) {
            cur[act.toString()] = (cur[act.toString()] as num? ?? 0) + n;
          }
        });
        _pendingOutboxMerge['time_by_activity'] = cur;
      } else if (v is num) {
        _pendingOutboxMerge[k] = (_pendingOutboxMerge[k] as num? ?? 0) + v;
      }
    }
  }

  Future<void> _flushPendingOutboxMerge() async {
    if (_pendingOutboxMerge.isEmpty) return;
    final user = ref.read(userProvider);
    if (user == null) {
      _pendingOutboxMerge.clear();
      return;
    }

    final payload = Map<String, dynamic>.from(_pendingOutboxMerge);
    _pendingOutboxMerge.clear();

    try {
      await PersistedOutboxService.instance.ensureOpen();
      await PersistedOutboxService.instance.enqueue(
        type: 'progress_metrics_merge',
        payload: payload,
      );
    } catch (e) {
      logger.error('Error enqueueing progress_metrics_merge', tag: 'progress-tracking', error: e);
    }
  }

  void _updateDailyHistory() {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month}-${today.day}';
    
    // Remove today's entry if exists
    _history.removeWhere((m) {
      final mDate = m.lastUpdated;
      if (mDate == null) return false;
      final mStr = '${mDate.year}-${mDate.month}-${mDate.day}';
      return mStr == todayStr;
    });

    // Add today's metrics
    _history.add(_metrics);
    
    // Keep only last 30 days
    if (_history.length > 30) {
      _history.removeRange(0, _history.length - 30);
    }

    _saveHistory();
  }

  Future<void> _saveMetrics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('progress_metrics', _metrics.toJson());
    } catch (e) {
      logger.error('Error saving progress metrics', tag: 'progress-tracking', error: e);
    }
  }

  Future<void> _loadMetrics() async {
    final prefs = await SharedPreferences.getInstance();
    final metricsJson = prefs.getString('progress_metrics');
    if (metricsJson != null) {
      _hasStoredPayload = true;
      _metrics = ProgressMetrics.fromJson(metricsJson);
    }
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = _history.map((m) => m.toJson()).toList();
      await prefs.setStringList('progress_history', historyJson);
    } catch (e) {
      logger.error('Error saving progress history', tag: 'progress-tracking', error: e);
    }
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('progress_history')) return;
    final historyJson = prefs.getStringList('progress_history') ?? [];
    _hasStoredPayload = true;
    _history
      ..clear()
      ..addAll(historyJson.map((json) => ProgressMetrics.fromJson(json)));
  }
}
