import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/game_catalog.dart';
import 'package:lingafriq/screens/games/game_router.dart';
import 'package:lingafriq/screens/games/games_screen.dart';
import 'package:lingafriq/screens/games/games_screen_enhanced_with_all_games.dart';
import 'package:lingafriq/screens/social/challenge_friend_screen.dart';
import 'package:lingafriq/screens/village/flashcard_focus_screen.dart';
import 'package:lingafriq/screens/village/matching_pairs_screen.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/widgets/error_boundary.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens a Play shelf game. Catalogue keys use [GameType.name].
class PlayGameLaunchPage extends ConsumerStatefulWidget {
  const PlayGameLaunchPage({
    required this.gameKey,
    required this.onBack,
    super.key,
  });

  final String gameKey;
  final VoidCallback onBack;

  static const Key pageKey = ValueKey<String>('play-game-launch');

  @override
  ConsumerState<PlayGameLaunchPage> createState() => _PlayGameLaunchPageState();
}

class _PlayGameLaunchPageState extends ConsumerState<PlayGameLaunchPage> {
  String? _language;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _language = resolveGamesPrefetchLanguageSync(prefs);
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    if (_error != null) {
      return Scaffold(
        key: PlayGameLaunchPage.pageKey,
        backgroundColor: palette.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.hubHPlayErrorWhat,
                  style: lingBody(palette.onSurface),
                ),
                const SizedBox(height: LingAfriqTokens.spacing16),
                TextButton(
                  onPressed: _loadLanguage,
                  child: Text(l10n.commonActionTryAgain),
                ),
                TextButton(
                  onPressed: widget.onBack,
                  child: Text(l10n.hubHPlayBack),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final String? language = _language;
    if (language == null) {
      return Scaffold(
        key: PlayGameLaunchPage.pageKey,
        backgroundColor: palette.surface,
        body: const SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }
    return KeyedSubtree(
      key: PlayGameLaunchPage.pageKey,
      child: _gameForKey(widget.gameKey, language),
    );
  }

  Widget _gameForKey(String key, String language) {
    switch (key) {
      case 'games':
      case 'games_enhanced_catalog':
        return const GamesScreenEnhanced();
      case 'games_api_languages':
        return const GamesScreen();
      case 'flashcard-focus':
        return const FlashcardFocusScreen();
      case 'matching-pairs':
        return const MatchingPairsScreen();
      case 'challenge-friend':
        return const ChallengeFriendScreen();
    }
    final GameType? type = GameCatalog.gameTypeFromPolieId(key);
    if (type == null || !kRoutedGameTypes.contains(type)) {
      final AppLocalizations l10n = l10nOf(context);
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(l10n.hubHPlayNotAvailableTitle),
                TextButton(
                  onPressed: widget.onBack,
                  child: Text(l10n.hubHPlayBack),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ErrorBoundary(
      errorMessage: 'This game could not load.',
      onRetry: widget.onBack,
      child: buildGameScreen(
        gameType: type,
        language: language,
        onBack: widget.onBack,
        ref: ref,
      ),
    );
  }
}
