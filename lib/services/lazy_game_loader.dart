import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';

import '../models/game/game_session_model.dart';

/// Optional hook used by tests to avoid real HTTP when exercising [LazyGameLoader].
typedef PrefetchGameCardsFn = Future<void> Function(
  GameType gameType, {
  required String language,
});

/// Result class for game loading operations
class GameLoadResult {
  final bool success;
  final String? errorMessage;
  final GameType gameType;

  const GameLoadResult({
    required this.success,
    required this.gameType,
    this.errorMessage,
  });

  factory GameLoadResult.success(GameType gameType) => GameLoadResult(
    success: true,
    gameType: gameType,
  );

  factory GameLoadResult.failure(GameType gameType, String message) => GameLoadResult(
    success: false,
    gameType: gameType,
    errorMessage: message,
  );
}

/// Lazy Game Loader Service
/// Optimizes game loading by preloading common games and lazy-loading others
class LazyGameLoader {
  // ignore: unused_field
  final Ref _ref;
  final PrefetchGameCardsFn? _prefetchCardsOverride;
  final Map<GameType, bool> _loadedGames = {};
  final Map<GameType, DateTime> _loadTimes = {};
  final Map<GameType, String> _loadErrors = {};
  static const Duration _preloadWindow = Duration(minutes: 5);

  /// Returns a trimmed language, or `null` when the caller left it missing.
  static String? labeledLanguage(String? language) {
    final trimmed = language?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Returns a trimmed stored level, or `null` when none is stored.
  /// Does not invent A1 or any other default level.
  static String? labeledLevel(String? level) {
    final trimmed = level?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Query for GET `/api/games/cards`.
  ///
  /// Missing, null, or blank [level] omits `difficulty`. A stored A1 or B1 is
  /// sent as that level. Does not invent A1.
  static Map<String, dynamic> buildCardsPrefetchQuery({
    required String language,
    required String gameId,
    String? level,
    int count = 3,
  }) {
    final query = <String, dynamic>{
      'language': language,
      'game_id': gameId,
      'count': count,
    };
    final storedLevel = labeledLevel(level);
    if (storedLevel != null) {
      query['difficulty'] = storedLevel;
    }
    return query;
  }

  LazyGameLoader(
    this._ref, {
    PrefetchGameCardsFn? prefetchCards,
  }) : _prefetchCardsOverride = prefetchCards;

  /// Get the last error for a game type (if any)
  String? getLastError(GameType gameType) => _loadErrors[gameType];

  /// Check if a game had a loading error
  bool hasError(GameType gameType) => _loadErrors.containsKey(gameType);

  /// Clear error for a game (before retry)
  void clearError(GameType gameType) => _loadErrors.remove(gameType);

  /// Preload commonly used games.
  ///
  /// A missing or blank [language] skips the request. The loader does not
  /// invent a default language. A missing or blank [level] omits difficulty
  /// and does not invent A1.
  Future<List<GameLoadResult>> preloadCommonGames({
    String? language,
    String? level,
  }) async {
    final labeled = labeledLanguage(language);
    if (labeled == null) {
      return const <GameLoadResult>[];
    }
    final storedLevel = labeledLevel(level);

    final commonGames = [
      GameType.wordMatchAudio,
      GameType.pronunciationDuel,
      GameType.proverbUnlocker,
      GameType.drumRhythmShadowing,
    ];

    final results = <GameLoadResult>[];

    for (final gameType in commonGames) {
      if (_loadedGames[gameType] != true) {
        try {
          await _preloadGame(gameType, language: labeled, level: storedLevel);
          _loadedGames[gameType] = true;
          _loadTimes[gameType] = DateTime.now();
          _loadErrors.remove(gameType); // Clear any previous error
          results.add(GameLoadResult.success(gameType));
        } catch (e) {
          final errorMsg = 'Failed to preload ${gameType.displayName}: $e';
          debugPrint('⚠️ LazyGameLoader: $errorMsg');
          _loadErrors[gameType] = e.toString();
          results.add(GameLoadResult.failure(gameType, errorMsg));
        }
      } else {
        results.add(GameLoadResult.success(gameType));
      }
    }
    
    return results;
  }

  /// Preload a specific game
  Future<void> _preloadGame(
    GameType gameType, {
    required String language,
    String? level,
  }) async {
    try {
      await _prefetchCardsFromBackend(
        gameType,
        language: language,
        level: level,
      );
      debugPrint('Successfully preloaded game: ${gameType.displayName}');
    } catch (e) {
      debugPrint('Error preloading game ${gameType.displayName}: $e');
      rethrow;
    }
  }

  /// Warms Polie-backed card payloads via the legacy GET `/api/games/cards` route
  /// (see `node-backend-safe-push` `getGameCards`).
  ///
  /// A missing or blank [level] omits `difficulty`. Does not invent A1.
  Future<void> _prefetchCardsFromBackend(
    GameType gameType, {
    required String language,
    String? level,
  }) async {
    if (_prefetchCardsOverride != null) {
      return _prefetchCardsOverride(gameType, language: language);
    }
    final res = await ApiService.get(
      ApiContract.url(ApiContract.games.cards),
      queryParameters: buildCardsPrefetchQuery(
        language: language,
        gameId: gameType.name,
        level: level,
      ),
    );
    if (res.statusCode != 200) {
      throw Exception('Game prefetch HTTP ${res.statusCode}');
    }
  }

  /// Check if game is loaded
  bool isGameLoaded(GameType gameType) {
    return _loadedGames[gameType] ?? false;
  }

  /// Load game on demand - returns result with success/failure status.
  ///
  /// A missing or blank [language] skips the request and leaves the game
  /// unloaded. The loader does not invent a default language. A missing or
  /// blank [level] omits difficulty and does not invent A1.
  Future<GameLoadResult> loadGameOnDemand(
    GameType gameType, {
    String? language,
    String? level,
  }) async {
    final labeled = labeledLanguage(language);
    if (labeled == null) {
      return GameLoadResult.failure(gameType, 'Missing language');
    }
    final storedLevel = labeledLevel(level);

    if (_loadedGames[gameType] ?? false) {
      // Check if still fresh
      final loadTime = _loadTimes[gameType];
      if (loadTime != null && DateTime.now().difference(loadTime) < _preloadWindow) {
        return GameLoadResult.success(gameType); // Already loaded and fresh
      }
    }

    try {
      await _preloadGame(gameType, language: labeled, level: storedLevel);
      _loadedGames[gameType] = true;
      _loadTimes[gameType] = DateTime.now();
      _loadErrors.remove(gameType); // Clear any previous error
      return GameLoadResult.success(gameType);
    } catch (e) {
      final errorMsg = 'Failed to load ${gameType.displayName}: $e';
      debugPrint('⚠️ LazyGameLoader: $errorMsg');
      _loadErrors[gameType] = e.toString();
      return GameLoadResult.failure(gameType, errorMsg);
    }
  }

  /// Retry loading a game that previously failed.
  ///
  /// A missing or blank [language] skips the request. The loader does not
  /// invent a default language. A missing or blank [level] omits difficulty
  /// and does not invent A1.
  Future<GameLoadResult> retryGameLoad(
    GameType gameType, {
    String? language,
    String? level,
  }) async {
    clearError(gameType);
    _loadedGames.remove(gameType);
    return loadGameOnDemand(gameType, language: language, level: level);
  }

  /// Clear loaded games (memory management)
  void clearLoadedGames() {
    _loadedGames.clear();
    _loadTimes.clear();
  }

  /// Get loading statistics
  Map<String, dynamic> getLoadingStats() {
    return {
      'loaded_games': _loadedGames.length,
      'games': _loadedGames.keys.map((g) => g.displayName).toList(),
    };
  }
}

final lazyGameLoaderProvider = Provider<LazyGameLoader>((ref) {
  return LazyGameLoader(ref);
});

