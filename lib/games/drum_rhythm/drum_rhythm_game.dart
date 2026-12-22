import '../gamekit/game.dart';
import '../gamekit/game_engine.dart';
import '../gamekit/game_session.dart';
import '../gamekit/game_result.dart';
import '../gamekit/game_turn_context.dart';
import '../gamekit/game_animation_bridge.dart';
import '../gamekit/game_difficulty.dart';
import '../../services/polie_game_client.dart';
import 'drum_rhythm_models.dart';
import 'drum_rhythm_scoring.dart';
import 'drum_rhythm_feedback.dart';

/// Drum Rhythm game. Live rounds come from expert-reviewed packs only.
class DrumRhythmGame extends Game<DrumRhythmContent, DrumRhythmInput> {
  final PolieGameClient polieClient;
  final Future<List<DrumRhythmContent>> Function(String language)?
      reviewedItemsLoader;

  DrumRhythmGame({
    required GameEngine engine,
    required this.polieClient,
    this.reviewedItemsLoader,
  }) : super(engine);

  @override
  GameConfig get config => const GameConfig(
        gameId: 'drum_rhythm_shadowing',
        displayName: 'Drum Rhythm Shadowing',
        defaultCardCount: 5,
        supportsAudio: true,
        supportsVoiceInput: false,
      );

  @override
  Future<DrumRhythmContent> loadContent(GameSession session) async {
    // polieClient is retained for GameEngineService construction. Live play
    // does not call Polie to invent rounds.
    final loader = reviewedItemsLoader ?? loadDrumRhythmReviewedItems;
    final reviewed = await loader(session.language);
    final playable = reviewed.where((item) => item.hasStoredPlayFields).toList();
    if (playable.isEmpty) {
      throw StateError('No expert-reviewed Drum Rhythm pack is available.');
    }
    return playable.first;
  }

  @override
  Future<GameTurnResult> playTurn(
    DrumRhythmContent content,
    DrumRhythmInput input,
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

/// Factory to create Drum Rhythm game
class DrumRhythmGameFactory {
  static DrumRhythmGame create({
    required PolieGameClient polieClient,
    required GameAnimationBridge animationBridge,
    Future<List<DrumRhythmContent>> Function(String language)?
        reviewedItemsLoader,
  }) {
    final engine = GameEngine(
      scoring: DrumRhythmScoringEngine(polieClient: polieClient),
      difficulty: DefaultGameDifficultyEngine(),
      feedback: DrumRhythmFeedbackEngine(),
      animation: animationBridge,
    );

    return DrumRhythmGame(
      engine: engine,
      polieClient: polieClient,
      reviewedItemsLoader: reviewedItemsLoader,
    );
  }
}

/// Harvested rhythm cues for [TalkingDrumScreen] (P8-920 / ADR-036).
String drumRhythmShadowPatternForTurn(int seed) {
  const patterns = [
    'DUM · da-da · DUM',
    'da · DUM · da-da',
    'DUM-DUM · da · DUM',
    'da-da · DUM · da',
  ];
  return patterns[seed.abs() % patterns.length];
}
