import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

GameMasterySessionRecord _record({
  required String gameId,
  required DateTime at,
  List<String> skills = const [],
  List<GameMasterySkillDelta> deltas = const [],
  String learnerId = '7',
}) {
  return GameMasterySessionRecord(
    sessionId: 'sess-' + at.millisecondsSinceEpoch.toString(),
    gameId: gameId,
    learnerId: learnerId,
    language: 'yoruba',
    completedAt: at,
    practiceNotScored: false,
    skillIdsTouched: skills,
    skillDeltas: deltas,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chip shows current learner model mastery after a recorded attempt',
      () async {
    SharedPreferences.setMockInitialValues({});
    final model = LearnerModelService.instance;
    await model.initialize();
    await model.recordAttempt(
      learnerId: '7',
      skillId: 'yo_tone_arcade_test',
      wasCorrect: true,
    );
    final state = model.getState(learnerId: '7', skillId: 'yo_tone_arcade_test');
    final chips = arcadeMasteryChipsByGame(
      learnerId: '7',
      records: [
        _record(
          gameId: 'tone_forge',
          at: DateTime.utc(2026, 1, 2),
          skills: ['yo_tone_arcade_test'],
        ),
      ],
      learnerModel: model,
    );
    final tone = arcadeMasteryChipsFor(chips, 'tone-forge');
    expect(tone, hasLength(1));
    expect(tone.single.percent, (state.mastery.clamp(0.0, 1.0) * 100).round());
  });

  test('latest session wins and other learners are ignored', () {
    final model = LearnerModelService.instance;
    final chips = arcadeMasteryChipsByGame(
      learnerId: '7',
      records: [
        _record(
          gameId: 'memoryMap',
          at: DateTime.utc(2026, 1, 1),
          deltas: const [
            GameMasterySkillDelta(
              skillId: 'yo_vocab_old',
              masteryBefore: 0.1,
              masteryAfter: 0.2,
            ),
          ],
        ),
        _record(
          gameId: 'memoryMap',
          at: DateTime.utc(2026, 1, 3),
          deltas: const [
            GameMasterySkillDelta(
              skillId: 'yo_vocab_new',
              masteryBefore: 0.3,
              masteryAfter: 0.45,
            ),
          ],
        ),
        _record(
          gameId: 'wordMatch',
          at: DateTime.utc(2026, 1, 4),
          learnerId: '8',
          deltas: const [
            GameMasterySkillDelta(
              skillId: 'yo_vocab_other',
              masteryBefore: 0.3,
              masteryAfter: 0.9,
            ),
          ],
        ),
      ],
      learnerModel: model,
    );
    final memory = arcadeMasteryChipsFor(chips, 'memoryMap');
    expect(memory.map((c) => c.skillId), ['yo_vocab_new']);
    expect(memory.single.percent, 45);
    expect(arcadeMasteryChipsFor(chips, 'wordMatch'), isEmpty);
  });

  test('skill without attempts or measured mastery gets no chip', () {
    final chips = arcadeMasteryChipsByGame(
      learnerId: '7',
      records: [
        _record(
          gameId: 'speedChallenge',
          at: DateTime.utc(2026, 1, 5),
          skills: ['yo_unmeasured_arcade_test'],
        ),
      ],
      learnerModel: LearnerModelService.instance,
    );
    expect(arcadeMasteryChipsFor(chips, 'speedChallenge'), isEmpty);
    expect(arcadeMasteryChipsFor(chips, 'grammarDetective'), isEmpty);
  });
}
