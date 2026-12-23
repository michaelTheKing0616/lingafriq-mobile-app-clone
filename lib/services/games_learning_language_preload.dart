import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/user_provider.dart';
import 'lazy_game_loader.dart';
import '../utils/games_prefetch_language.dart';

/// Clears lazy-load memory and warms common games using current prefs (fire-and-forget).
///
/// A missing or blank [level] omits difficulty. Does not invent A1.
void scheduleGamesPreloadWithLoader(
  LazyGameLoader loader, {
  String? level,
}) {
  Future<void>(() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = resolveGamesPrefetchLanguageSync(prefs);
      loader.clearLoadedGames();
      if (lang.isEmpty) return;
      await loader.preloadCommonGames(
        language: lang,
        level: LazyGameLoader.labeledLevel(level),
      );
    } catch (e, st) {
      debugPrint('scheduleGamesPreloadWithLoader: $e $st');
    }
  });
}

/// Same as [scheduleGamesPreloadWithLoader] using [lazyGameLoaderProvider].
void scheduleGamesPreloadAfterLearningLanguageSaved(
  WidgetRef ref, {
  String? level,
}) {
  scheduleGamesPreloadWithLoader(
    ref.read(lazyGameLoaderProvider),
    level: level ?? ref.read(userProvider)?.level,
  );
}
