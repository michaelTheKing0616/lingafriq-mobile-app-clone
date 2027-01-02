import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart'
    show ReviewedPlacementItem, parseReviewedPlacementItems;
import 'package:lingafriq/services/journey_platform.dart'
    show journeyStatusOptions;
import 'package:lingafriq/utils/structured_logger.dart';

/// Loads reviewed, calibrated placement items for a language code.
///
/// Each item has `id` (String), `skill` (`listening`, `reading` or
/// `speaking`), `prompt` (String), `options` (List<String>), `answer` (int
/// index, -1 for speaking), `a` and `b` (double), `audio` (String?) and
/// `level` (CEFR String). An empty list means no usable items.
typedef JourneyPlacementLoader =
    Future<List<Map<String, Object?>>> Function(String language);

abstract class JourneyPlacementSource {
  /// Never throws. Any failure yields an empty list.
  Future<List<Map<String, Object?>>> load(String language);
}

/// Fetches the raw response body, or null when the server refused.
typedef JourneyPlacementFetch = Future<Object?> Function(String language);

class ApiJourneyPlacementSource implements JourneyPlacementSource {
  const ApiJourneyPlacementSource(
    this._fetch, {
    this.timeout = const Duration(seconds: 3),
  });

  final JourneyPlacementFetch _fetch;

  /// Kept short: the bundled warm-up is ready and the learner is waiting.
  final Duration timeout;

  @override
  Future<List<Map<String, Object?>>> load(String language) async {
    final code = language.trim();
    if (code.isEmpty) return const [];
    try {
      final body = await _fetch(code).timeout(timeout);
      return normalizeJourneyPlacementItems(body, language: code);
    } catch (error) {
      logger.warn(
        'placement items unavailable',
        tag: 'placement',
        error: error,
      );
      return const [];
    }
  }
}

/// Applies the filter of [parseReviewedPlacementItems] and reshapes each
/// kept row. Throws when `questions` is present but not a list.
List<Map<String, Object?>> normalizeJourneyPlacementItems(
  Object? root, {
  required String language,
}) {
  final payload = root is Map ? (root['data'] ?? root) : root;
  if (payload is! Map) return const [];
  final rows = (payload['questions'] as List?) ?? const [];
  final items = <Map<String, Object?>>[];
  for (final row in rows) {
    if (row is! Map) continue;
    // One row at a time, so the raw level stays paired with its item.
    final kept = parseReviewedPlacementItems({
      'questions': [row],
    }, language: language);
    for (final item in kept) {
      items.add(_normalize(item, row));
    }
  }
  return items;
}

Map<String, Object?> _normalize(ReviewedPlacementItem item, Map row) {
  final audio = item.audioUrl;
  return {
    'id': item.id,
    'skill': item.isSpeaking || item.isListening ? item.skill : 'reading',
    'prompt': item.prompt,
    'options': List<String>.unmodifiable(item.options),
    'answer': item.isSpeaking ? -1 : item.correctIndex,
    'a': item.a,
    'b': item.b,
    'audio': audio == null || audio.isEmpty ? null : audio,
    'level': _level(row, item.b),
  };
}

const List<String> _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

/// Upper bounds of A1 to C1, matching the bands in `CatEngine`.
const List<double> _levelCeilings = [-1.5, -0.5, 0.5, 1.5, 2.5];

String _level(Map row, double difficulty) {
  final raw = (row['level'] ?? row['cefr_level'] ?? row['cefr'])
      ?.toString()
      .trim()
      .toUpperCase();
  if (raw != null && _levels.contains(raw)) return raw;
  for (var i = 0; i < _levelCeilings.length; i++) {
    if (difficulty < _levelCeilings[i]) return _levels[i];
  }
  return _levels.last;
}

final journeyPlacementSourceProvider = Provider<JourneyPlacementLoader>((ref) {
  final source = ApiJourneyPlacementSource((language) async {
    final response = await ref
        .read(client)
        .get<dynamic>(
          ApiContract.url(ApiContract.onboarding.placementTestGenerate),
          queryParameters: {'language': language},
          options: journeyStatusOptions(),
        );
    return response.statusCode == 200 ? response.data : null;
  });
  return source.load;
});
