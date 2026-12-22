import '../gamekit/game_feedback.dart';
import '../gamekit/game_turn_context.dart';
import '../gamekit/game_scoring.dart';
import 'drum_rhythm_models.dart';

/// Drum Rhythm feedback engine. Messages name stored match results only.
class DrumRhythmFeedbackEngine implements GameFeedbackEngine {
  @override
  Future<GameFeedback> generate(GameTurnContext context, GameScore score) async {
    final content = context.content as DrumRhythmContent;

    if (score.isCorrect) {
      return GameFeedback.success(
        message: 'That matches the stored word for this rhythm.',
        animationEvent: AnimationEvent.happy,
        metadata: {
          'pattern': content.pattern,
          'correct_word': content.correctWord,
        },
      );
    }

    return GameFeedback.failure(
      message: 'That does not match the stored word for this rhythm.',
      animationEvent: AnimationEvent.encouraging,
      metadata: {
        'correct_word': content.correctWord,
        'pattern': content.pattern,
      },
    );
  }
}
