import '../gamekit/game_scoring.dart';
import '../gamekit/game_turn_context.dart';
import 'drum_rhythm_models.dart';
import '../../services/polie_game_client.dart' show PolieGameClient;

/// Drum Rhythm scoring engine. Compares the selected word to the stored
/// reviewed correct word. Does not invent scores or accuracy percents.
class DrumRhythmScoringEngine extends GameScoringEngine {
  final PolieGameClient polieClient;

  DrumRhythmScoringEngine({required this.polieClient});

  @override
  Future<GameScore> score(GameTurnContext context) async {
    final content = context.content as DrumRhythmContent;
    final input = context.input as DrumRhythmInput;

    final isCorrect = input.selectedWord == content.correctWord;
    return GameScore(
      accuracy: isCorrect ? 1.0 : 0.0,
      isPerfect: isCorrect,
      isFail: !isCorrect,
      details: {
        'correct': isCorrect,
        'selected': input.selectedWord,
        'correct_word': content.correctWord,
      },
    );
  }
}
