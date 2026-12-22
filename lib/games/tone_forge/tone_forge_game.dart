import '../gamekit/game.dart';
import '../gamekit/game_engine.dart';
import '../gamekit/game_session.dart';
import '../gamekit/game_result.dart';
import '../gamekit/game_turn_context.dart';
import '../gamekit/game_animation_bridge.dart';
import '../gamekit/game_difficulty.dart';
import '../../learning/pronunciation/tone_models.dart';
import '../../services/polie_game_client.dart';
import 'tone_forge_models.dart';
import 'tone_forge_scoring.dart';
import 'tone_forge_feedback.dart';

/// Tone Forge GameKit adapter.
///
/// [polieClient] is kept so [GameEngineService] can construct the game.
/// Live rounds come from verified tone-marked lexemes and the existing
/// tone-model inventories. Polie is not asked to invent rounds, and a
/// missing pool does not become fallback text or an invented contour.
class ToneForgeGame extends Game<ToneForgeContent, ToneForgeInput> {
  final PolieGameClient polieClient;
  final Future<ToneModelsCatalog> Function()? catalogLoader;
  final Future<ToneGamePoolBuildResult> Function({
    required ToneModelsCatalog catalog,
    required String languageCode,
    required int fetchLimit,
  })?
  poolLoader;

  ToneForgeGame({
    required GameEngine engine,
    required this.polieClient,
    this.catalogLoader,
    this.poolLoader,
  }) : super(engine);

  @override
  GameConfig get config => const GameConfig(
        gameId: 'tone_forge',
        displayName: 'Tone Forge',
        defaultCardCount: 10,
        supportsAudio: true,
        supportsVoiceInput: true,
        requiredPermissions: ['microphone'],
      );

  @override
  Future<ToneForgeContent> loadContent(GameSession session) async {
    final language = toneForgeModelCodeForPlayLanguage(session.language);
    final catalog = await (catalogLoader ?? loadToneModelsCatalogFromAsset)();
    if (!isToneTrainerAvailable(catalog, language)) {
      throw StateError(
        'No verified Tone Forge inventory is available for $language.',
      );
    }

    final pool = await (poolLoader ?? _defaultPoolLoader)(
      catalog: catalog,
      languageCode: language,
      fetchLimit: config.defaultCardCount,
    );
    if (pool.lexemes.isEmpty ||
        pool.options.isEmpty ||
        pool.inventory == null) {
      throw StateError('No verified Tone Forge lexemes are available.');
    }

    final lexeme = pool.lexemes.first;
    if (lexeme.toneMarkedForm.trim().isEmpty || lexeme.tonePattern.isEmpty) {
      throw StateError('Verified Tone Forge lexeme is missing tone marks.');
    }
    return ToneForgeContent.fromVerifiedLexeme(lexeme);
  }

  Future<ToneGamePoolBuildResult> _defaultPoolLoader({
    required ToneModelsCatalog catalog,
    required String languageCode,
    required int fetchLimit,
  }) {
    return buildToneGamePool(
      catalog: catalog,
      languageCode: languageCode,
      fetchLimit: fetchLimit,
    );
  }

  @override
  Future<GameTurnResult> playTurn(
    ToneForgeContent content,
    ToneForgeInput input,
    GameSession session,
  ) async {
    final context = GameTurnContext(
      content: content,
      input: input,
      session: session,
    );

    return await engine.resolve(context);
  }
}

/// Factory to create ToneForge game with default engine
class ToneForgeGameFactory {
  static ToneForgeGame create({
    required PolieGameClient polieClient,
    required GameAnimationBridge animationBridge,
  }) {
    final engine = GameEngine(
      scoring: ToneForgeScoringEngine(),
      difficulty: DefaultGameDifficultyEngine(),
      feedback: const ToneForgeFeedbackEngine(),
      animation: animationBridge,
    );

    return ToneForgeGame(
      engine: engine,
      polieClient: polieClient,
    );
  }
}

