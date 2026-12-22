import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/tribe_vs_tribe_model.dart';
import 'base_provider.dart';
import 'dio_provider.dart';
import 'package:lingafriq/config/api_contract.dart';
import '../utils/structured_logger.dart';

final tribeVsTribeProvider =
    NotifierProvider<TribeVsTribeProvider, BaseProviderState>(() {
  return TribeVsTribeProvider();
});

String? _nonEmpty(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

int? _optionalScore(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

DateTime? _optionalDate(dynamic value) {
  final text = _nonEmpty(value);
  if (text == null) return null;
  return DateTime.tryParse(text);
}

/// Tribe vs Tribe Events Provider
class TribeVsTribeProvider extends Notifier<BaseProviderState>
    with BaseProviderMixin {
  TribeVsTribeEvent? _currentEvent;
  final Map<String, int> _tribeScores = {}; // tribeId -> score

  TribeVsTribeEvent? get currentEvent => _currentEvent;
  Map<String, int> get tribeScores => Map.unmodifiable(_tribeScores);

  @override
  BaseProviderState build() {
    Future<void>.microtask(loadCurrentEvent);
    return BaseProviderState();
  }

  void _clearEvent() {
    _currentEvent = null;
    _tribeScores.clear();
  }

  /// Load current event from GET /api/tribes/events/current.
  /// Missing or failed payloads stay empty. No fallback names, tribes, or scores.
  Future<void> loadCurrentEvent() async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await ref.read(client).get(
            ApiContract.url(ApiContract.tribes.eventsCurrent),
          );

      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        final nested = data['data'];
        final source = nested is Map
            ? Map<String, dynamic>.from(nested)
            : data;

        final id = _nonEmpty(source['id'] ?? source['_id'] ?? data['id']);
        final name = _nonEmpty(source['name'] ?? data['name']);
        final startDate = _optionalDate(
          source['start_date'] ?? source['startDate'] ?? data['start_date'],
        );
        final endDate = _optionalDate(
          source['end_date'] ?? source['endDate'] ?? data['end_date'],
        );

        if (id == null || name == null || startDate == null || endDate == null) {
          _clearEvent();
        } else {
          final participating = (source['participating_tribes'] ??
                  source['participatingTribes'] ??
                  data['participating_tribes']) as List<dynamic>?;
          _currentEvent = TribeVsTribeEvent(
            id: id,
            name: name,
            description: _nonEmpty(
                  source['description'] ?? data['description'],
                ) ??
                '',
            startDate: startDate,
            endDate: endDate,
            participatingTribes: participating
                    ?.map((e) => e.toString().trim())
                    .where((e) => e.isNotEmpty)
                    .toList() ??
                [],
          );

          _tribeScores.clear();
          final scores = source['scores'] ?? data['scores'];
          if (scores is Map) {
            scores.forEach((tribeId, score) {
              final idKey = _nonEmpty(tribeId);
              final parsed = _optionalScore(score);
              if (idKey == null || parsed == null) return;
              _tribeScores[idKey] = parsed;
            });
          }
        }
      } else {
        _clearEvent();
      }
    } catch (e) {
      logger.error('Error loading tribe vs tribe event',
          tag: 'tribe-vs-tribe', error: e);
      _clearEvent();
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Contribute XP to tribe. Local scores update only from a server total.
  Future<void> contributeToTribe(String tribeId, int xp) async {
    try {
      final response = await ref.read(client).post(
            ApiContract.url(ApiContract.tribes.depositXp(tribeId)),
            data: {
              'xp': xp,
              'event_id': _currentEvent?.id,
            },
          );

      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        final total = _optionalScore(data['total_xp'] ?? data['totalXp']);
        if (total != null) {
          _tribeScores[tribeId] = total;
          state = state.copyWith();
        }
      }
    } catch (e) {
      logger.error('Error contributing to tribe',
          tag: 'tribe-vs-tribe', error: e);
      rethrow;
    }
  }

  /// Get leaderboard from scores that the API actually returned.
  List<MapEntry<String, int>> getLeaderboard() {
    final entries = _tribeScores.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }
}
