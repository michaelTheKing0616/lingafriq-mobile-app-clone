import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:lingafriq/models/game/game_session_model.dart' as backend;
import 'package:shared_preferences/shared_preferences.dart';

backend.GameTurn _turn(String cardId, backend.GameResult result) {
  return backend.GameTurn(
    cardId: cardId,
    result: result,
    durationMs: 400,
    timestamp: DateTime.utc(2026, 12, 23, 12),
  );
}

backend.GameSession _session(
  List<backend.GameTurn> turns, {
  String userId = 'learner-7',
  String sessionId = 'sess-verified-1',
  Map<String, dynamic> metadata = const {},
}) {
  return backend.GameSession(
    sessionId: sessionId,
    userId: userId,
    gameType: 'story_builder',
    language: 'yoruba',
    startTime: DateTime.utc(2026, 12, 23, 11),
    endTime: DateTime.utc(2026, 12, 23, 12),
    turns: turns,
    metadata: metadata,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ended session writes one verified learner event per answered turn', () async {
    final model = LearnerModelService.instance;
    await model.initialize();
    final session = _session([
      _turn('card_a', backend.GameResult.correct),
      _turn('card_b', backend.GameResult.incorrect),
      _turn('card_c', backend.GameResult.skipped),
    ]);

    final written = await writeVerifiedPlayEventsForEndedSession(
      session,
      learnerModel: model,
    );

    final events = model.eventsForSession('sess-verified-1');
    expect(events.map((e) => e.itemId).toSet(), {'card_a', 'card_b'});
    expect(events.firstWhere((e) => e.itemId == 'card_a').wasCorrect, isTrue);
    expect(events.firstWhere((e) => e.itemId == 'card_b').wasCorrect, isFalse);
    expect(events.every((e) => e.learnerId == 'learner-7'), isTrue);
    final snapshots = written.metadata['skill_mastery_snapshots'] as Map;
    expect(snapshots.keys.toSet(), {'card_a', 'card_b'});
    expect(
      GameMasteryResultsPayload.fromEndedBackendSession(written).skillDeltas.length,
      2,
    );

    // Running again does not record the same turns twice.
    await writeVerifiedPlayEventsForEndedSession(written, learnerModel: model);
    expect(model.eventsForSession('sess-verified-1').length, 2);
  });

  test('ended session without a stored learner id fails instead of inventing one', () async {
    final model = LearnerModelService.instance;
    await model.initialize();
    await expectLater(
      writeVerifiedPlayEventsForEndedSession(
        _session(
          [_turn('card_z', backend.GameResult.correct)],
          userId: ' ',
          sessionId: 'sess-verified-2',
        ),
        learnerModel: model,
      ),
      throwsStateError,
    );
    expect(model.eventsForSession('sess-verified-2'), isEmpty);
  });
}
