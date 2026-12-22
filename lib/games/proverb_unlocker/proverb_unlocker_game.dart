import '../gamekit/game.dart';
import '../gamekit/game_engine.dart';
import '../gamekit/game_session.dart';
import '../gamekit/game_result.dart';
import '../gamekit/game_turn_context.dart';
import '../gamekit/game_animation_bridge.dart';
import '../gamekit/game_difficulty.dart';
import '../../services/polie_game_client.dart';
import 'proverb_unlocker_catalog.dart';
import 'proverb_unlocker_models.dart';
import 'proverb_unlocker_scoring.dart';
import 'proverb_unlocker_feedback.dart';

/// Loads expert-reviewed Proverb Unlocker items for a language.
typedef ProverbUnlockerReviewedItemsLoader =
    Future<List<ProverbUnlockerReviewedItem>> Function(String language);

/// GameKit proverb unlocker.
///
/// Live play loads expert-reviewed packs through
/// [loadProverbUnlockerReviewedItems]. A reviewed item needs a stored proverb,
/// translation, meaning, and choices. The harvested catalog, unreviewed
/// bundled rows, invented proverbs, invented meanings, and invented accuracy
/// percents are not dealt.
///
/// [polieClient] is kept so [GameEngineService] can construct the game.
/// The played path does not ask Polie for a proverb.
class ProverbUnlockerGame extends Game<ProverbUnlockerContent, ProverbUnlockerInput> {
  final PolieGameClient polieClient;

  /// Test seam. Live play loads reviewed packs from the asset bundle.
  final ProverbUnlockerReviewedItemsLoader? reviewedItemsLoader;

  ProverbUnlockerGame({
    required GameEngine engine,
    required this.polieClient,
    this.reviewedItemsLoader,
  }) : super(engine);

  @override
  GameConfig get config => const GameConfig(
        gameId: 'proverb_unlocker',
        displayName: 'Proverb Unlocker',
        defaultCardCount: 6,
        supportsAudio: false,
        supportsVoiceInput: false,
      );

  @override
  Future<ProverbUnlockerContent> loadContent(GameSession session) async {
    final raw = session.metadata['seed'];
    final seed = raw is int
        ? raw
        : raw is num
            ? raw.toInt()
            : proverbUnlockerStableSeed(session.language, session.level);
    final roundRaw = session.metadata['round_index'];
    final roundIndex = roundRaw is int
        ? roundRaw
        : roundRaw is num
            ? roundRaw.toInt()
            : 0;

    final loader = reviewedItemsLoader ?? loadProverbUnlockerReviewedItems;
    final reviewed = await loader(session.language);
    final playable = reviewed
        .where(proverbUnlockerReviewedItemIsPlayable)
        .toList(growable: false);
    if (playable.isEmpty) {
      throw StateError(
        'Proverb Unlocker has no expert-reviewed pack for ${session.language}',
      );
    }

    final index = (seed.abs() + (roundIndex < 0 ? 0 : roundIndex)) %
        playable.length;
    return ProverbUnlockerContent.fromReviewedItem(
      playable[index],
      seed: seed,
      roundIndex: index,
    );
  }

  @override
  Future<GameTurnResult> playTurn(
    ProverbUnlockerContent content,
    ProverbUnlockerInput input,
    GameSession session,
  ) async {
    final context = GameTurnContext(
      content: content,
      input: input,
      session: session,
    );

    return engine.resolve(context);
  }
}

/// Factory to create ProverbUnlocker game
class ProverbUnlockerGameFactory {
  static ProverbUnlockerGame create({
    required PolieGameClient polieClient,
    required GameAnimationBridge animationBridge,
    ProverbUnlockerReviewedItemsLoader? reviewedItemsLoader,
  }) {
    final engine = GameEngine(
      scoring: ProverbUnlockerScoringEngine(polieClient: polieClient),
      difficulty: DefaultGameDifficultyEngine(),
      feedback: ProverbUnlockerFeedbackEngine(),
      animation: animationBridge,
    );

    return ProverbUnlockerGame(
      engine: engine,
      polieClient: polieClient,
      reviewedItemsLoader: reviewedItemsLoader,
    );
  }
}
