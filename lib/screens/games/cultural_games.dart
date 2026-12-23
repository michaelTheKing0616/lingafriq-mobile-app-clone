// Barrel: canonical cultural game screens (one implementation per game).
// Router and hub should import from here or from `cultural/*` directly.
export 'cultural/food_quest_game.dart';
export 'cultural/call_response_game.dart';
export 'cultural/phrase_sniper_game.dart';
export 'cultural/liar_liar_game.dart';
export 'cultural/village_quest_game.dart';
export 'cultural/accent_puzzle_game.dart';
export 'cultural/flashcard_safari_game.dart';
export 'cultural/tongue_twister_game.dart';
export 'cultural/rhythm_typing_game.dart';
export 'cultural/multilingual_relay_game.dart';
export 'cultural/cultural_etiquette_game.dart';
export 'cultural/drum_word_game.dart';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/game_catalog.dart';
import 'package:lingafriq/screens/games/game_catalog_l10n.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Games per page on the Cultural Games shelf.
const int kCulturalGamesCollectionPageSize = 6;

/// Catalog cultural games that the Play hub can launch.
///
/// Launchable means the game is listed in [GameCatalog] as cultural and has a
/// catalog entry. This does not claim reviewed packs, recordings, or scores.
List<GameType> launchableCulturalGames() {
  return GameCatalog.bySection(GameCatalogSection.cultural)
      .map((entry) => entry.type)
      .where((type) => GameCatalog.byType.containsKey(type))
      .toList(growable: false);
}

enum _CulturalCollectionStatus { loading, empty, unavailable, ready }

/// Cultural Games collection launcher for the Play language-games list.
///
/// Lists launchable cultural games from the catalog. Does not invent scores,
/// accuracy percents, reviewed-pack claims, or recordings.
class CulturalGamesCollection extends HookConsumerWidget {
  const CulturalGamesCollection({
    super.key,
    required this.selectedLanguage,
    required this.onGameSelected,
    this.launchableGamesResolver,
  });

  static const Key emptyKey = Key('cultural-games-collection-empty');
  static const Key unavailableKey = Key('cultural-games-collection-unavailable');
  static const Key shelfKey = Key('cultural-games-collection-shelf');

  final String selectedLanguage;
  final ValueChanged<GameType> onGameSelected;

  /// Optional override used by tests. Production uses [launchableCulturalGames].
  final Future<List<GameType>> Function(String language)? launchableGamesResolver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nOf(context);
    final status = useState(_CulturalCollectionStatus.loading);
    final games = useState<List<GameType>>(const []);
    final page = useState(0);
    final reloadTick = useState(0);

    Future<void> load() async {
      status.value = _CulturalCollectionStatus.loading;
      try {
        final resolver = launchableGamesResolver;
        final loaded = resolver != null
            ? await resolver(selectedLanguage)
            : launchableCulturalGames();
        games.value = List<GameType>.unmodifiable(loaded);
        page.value = 0;
        status.value = loaded.isEmpty
            ? _CulturalCollectionStatus.empty
            : _CulturalCollectionStatus.ready;
      } catch (_) {
        games.value = const [];
        status.value = _CulturalCollectionStatus.unavailable;
      }
    }

    useEffect(() {
      load();
      return null;
    }, [selectedLanguage, reloadTick.value]);

    switch (status.value) {
      case _CulturalCollectionStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        );
      case _CulturalCollectionStatus.empty:
        return LingEmptyState(
          key: emptyKey,
          title: l10n.culturalGames082UnderReview,
          whatHappened: l10n.culturalGames082EmptyWhat,
          why: l10n.culturalGames082EmptyWhy,
          whatToDo: l10n.culturalGames082EmptyNext,
          actionLabel: l10n.culturalGames082Retry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: () => reloadTick.value++,
        );
      case _CulturalCollectionStatus.unavailable:
        return LingErrorState(
          key: unavailableKey,
          whatHappened: l10n.culturalGames082UnavailableWhat,
          why: l10n.culturalGames082UnavailableWhy,
          whatToDo: l10n.culturalGames082UnavailableNext,
          actionLabel: l10n.culturalGames082Retry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: () => reloadTick.value++,
        );
      case _CulturalCollectionStatus.ready:
        break;
    }

    final visibleCount =
        ((page.value + 1) * kCulturalGamesCollectionPageSize).clamp(
      0,
      games.value.length,
    );
    final visible = games.value.take(visibleCount).toList(growable: false);
    final hasMore = visible.length < games.value.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      key: shelfKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
          child: Text(
            l10n.culturalGames082Title,
            style: PanAfricanTypography.titleLarge(context),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
          child: Text(
            l10n.culturalGames082Honesty,
            style: PanAfricanTypography.bodySmall(context).copyWith(
              color: isDark
                  ? PanAfricanColors.textSecondaryDark
                  : PanAfricanColors.textSecondaryLight,
            ),
          ),
        ),
        ...visible.map(
          (game) => Padding(
            padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
            child: _CulturalGameLaunchCard(
              game: game,
              onTap: () => onGameSelected(game),
            ),
          ),
        ),
        if (hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: FilledButton.icon(
              onPressed: () => page.value++,
              icon: const Icon(Icons.expand_more),
              label: Text(l10n.culturalGames082LoadMore),
              style: FilledButton.styleFrom(
                backgroundColor: ModernGriotColors.brandOrange.withValues(alpha: 0.1),
                foregroundColor: ModernGriotColors.brandOrange,
              ),
            ),
          ),
      ],
    );
  }
}

class _CulturalGameLaunchCard extends StatelessWidget {
  const _CulturalGameLaunchCard({
    required this.game,
    required this.onTap,
  });

  final GameType game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entry = GameCatalog.byType[game];
    final icon = entry?.icon ?? Icons.sports_esports_rounded;
    final borderColor =
        isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight;
    final colorScheme = Theme.of(context).colorScheme;

    return PanAfricanCard(
      onTap: onTap,
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      backgroundColor:
          isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      hasHoverEffect: true,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.sm),
            decoration: BoxDecoration(
              color: PanAfricanColors.ankaraPurple.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(PanAfricanRadius.md),
              border: Border.all(color: borderColor.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: colorScheme.primary, size: 28),
          ),
          SizedBox(width: PanAfricanSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedGameName(l10n, game),
                  style: PanAfricanTypography.titleMedium(context),
                ),
                SizedBox(height: PanAfricanSpacing.xxs),
                Text(
                  localizedGameDescription(l10n, game),
                  style: PanAfricanTypography.bodySmall(context).copyWith(
                    color: isDark
                        ? PanAfricanColors.textSecondaryDark
                        : PanAfricanColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: PanAfricanSpacing.sm),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: isDark
                ? PanAfricanColors.textSecondaryDark
                : PanAfricanColors.textSecondaryLight,
          ),
        ],
      ),
    );
  }
}
