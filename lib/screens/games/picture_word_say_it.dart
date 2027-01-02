import 'package:dio/dio.dart';
import 'package:lingafriq/games/gamekit/game_scoring.dart';
import 'package:lingafriq/games/gamekit/game_session.dart' as gamekit;
import 'package:lingafriq/games/gamekit/game_turn_context.dart';
import 'package:lingafriq/services/lens/lens_scoring_client.dart';

/// F-060 AC2/AC3: outcome of one say-it attempt.
///
/// [bonusPoints] is set only when the server scorer returned a confident
/// result. Unavailable and unsure attempts stay practice with no number.
class PictureWordSayItOutcome {
  const PictureWordSayItOutcome.unavailable()
    : bonusPoints = null,
      isUnsure = false;

  const PictureWordSayItOutcome.unsure() : bonusPoints = null, isUnsure = true;

  const PictureWordSayItOutcome.verified(int points)
    : bonusPoints = points,
      isUnsure = false;

  final int? bonusPoints;
  final bool isUnsure;
}

typedef PictureWordSayItScorer =
    Future<PictureWordSayItOutcome> Function(
      String audioPath,
      String expectedText,
      String language,
    );

typedef PictureWordSayItRecorder = Future<String?> Function();

/// One bonus point for each syllable the server scorer marked correct.
///
/// Points stay inside this game. They never become XP or currency.
PictureWordSayItOutcome pictureWordSayItOutcomeFromScore(GameScore score) {
  if (score.isUnsure) return const PictureWordSayItOutcome.unsure();
  if (score.source != GameScoreSource.realScorer ||
      score.honestPracticeMode ||
      !score.countsForRewards) {
    return const PictureWordSayItOutcome.unavailable();
  }
  final trace = score.scorerTrace ?? const <String, dynamic>{};
  final syllables = trace['syllables'];
  if (syllables is! List) return const PictureWordSayItOutcome.unavailable();
  final scored = syllables
      .whereType<Map<dynamic, dynamic>>()
      .where((row) => row['unsure'] != true && row['correct'] is bool)
      .toList();
  if (scored.isEmpty) return const PictureWordSayItOutcome.unsure();
  final points = scored.where((row) => row['correct'] == true).length;
  return PictureWordSayItOutcome.verified(points);
}

bool _isFallbackReply(Object? data) =>
    data is Map &&
    (data['code'] == 'pronunciation_unavailable' ||
        data['model'] == 'fallback');

/// Reads a `/api/ai/score/utterance` reply through the shared GameKit gate.
PictureWordSayItOutcome pictureWordSayItOutcomeFromResponse(
  int? statusCode,
  Object? data,
) {
  if (statusCode != 200 || data is! Map || _isFallbackReply(data)) {
    return const PictureWordSayItOutcome.unavailable();
  }
  final body = Map<String, dynamic>.from(data);
  if (body['retryable'] == true || body['code'] == 'scorer_unavailable') {
    return const PictureWordSayItOutcome.unavailable();
  }
  return pictureWordSayItOutcomeFromScore(
    gameScoreFromScorerResponse(body: body, outcome: parseScoreBody(body)),
  );
}

/// Sends one recording to the server scorer through [RealScorerSpeakingEngine].
///
/// Side effect: uploads the audio at [audioPath]. Transport and parsing
/// errors reach the caller.
Future<PictureWordSayItOutcome> scorePictureWordSayIt({
  required LensScorePost post,
  required String audioPath,
  required String expectedText,
  required String language,
  String sessionId = '',
  String userId = '',
}) async {
  final expected = expectedText.trim();
  final lang = language.trim();
  if (expected.isEmpty || lang.isEmpty) {
    return const PictureWordSayItOutcome.unavailable();
  }
  var isFallback = false;
  final engine = RealScorerSpeakingEngine(
    post: (String path, FormData data) async {
      final response = await post(path, data);
      isFallback = _isFallbackReply(response.data);
      return response;
    },
  );
  final score = await engine.score(
    GameTurnContext(
      content: <String, String>{'expectedText': expected},
      input: GameSpeakingTurnInput(
        audioPath: audioPath,
        expectedText: expected,
        language: lang,
      ),
      session: gamekit.GameSession(
        sessionId: sessionId,
        userId: userId,
        gameId: 'picture_word_association',
        language: lang,
        startTime: DateTime.now(),
        metadata: const <String, dynamic>{'core_verb': 'speak'},
      ),
      metadata: const <String, dynamic>{
        'requiresServerScoring': true,
        'coreVerb': 'speak',
      },
    ),
  );
  if (isFallback) return const PictureWordSayItOutcome.unavailable();
  return pictureWordSayItOutcomeFromScore(score);
}
