import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart' as backend;
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/screens/games/victory_results_screen.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

GameMasteryResultsPayload _payloadWithSnapshots() {
  final session = GameSession(
    sessionId: 's1',
    userId: 'u1',
    gameId: 'tone_trainer',
    language: 'yo',
    startTime: DateTime.utc(2026, 1, 1),
    metadata: {
      'skill_mastery_snapshots': {
        'yo_vocab': {'before': 0.5, 'after': 0.5},
        'yo_tone': {'before': 0.2, 'after': 0.25},
      },
    },
  );
  return GameMasteryResultsPayload.fromSession(session);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('flat mastery is no change, not improved', () {
    const delta = GameMasterySkillDelta(
      skillId: 'yo_vocab',
      masteryBefore: 0.42,
      masteryAfter: 0.42,
    );
    expect(delta.changeKind, GameMasteryChangeKind.noChange);
    expect(delta.improved, isFalse);
  });

  test('skillDeltasFromGameSession reads learner snapshots', () {
    final session = GameSession(
      sessionId: 's1',
      userId: 'u1',
      gameId: 'tone_trainer',
      language: 'yo',
      startTime: DateTime.utc(2026, 1, 1),
      metadata: {
        'skill_mastery_snapshots': {
          'yo_tone': {'before': 0.2, 'after': 0.25},
          'yo_vocab': {'before': 0.5, 'after': 0.5},
        },
      },
    );
    final deltas = skillDeltasFromGameSession(session);
    expect(deltas.length, 2);
    final vocab = deltas.firstWhere((d) => d.skillId == 'yo_vocab');
    expect(vocab.changeKind, GameMasteryChangeKind.noChange);
    final tone = deltas.firstWhere((d) => d.skillId == 'yo_tone');
    expect(tone.changeKind, GameMasteryChangeKind.improved);
  });

  test('ended backend session does not invent skill deltas or kit turns', () {
    final ended = backend.GameSession(
      sessionId: 'backend-1',
      userId: 'u1',
      gameType: 'wordMatchAudio',
      language: 'yoruba',
      startTime: DateTime.utc(2026, 1, 1),
      endTime: DateTime.utc(2026, 1, 1, 0, 1),
      turns: [
        backend.GameTurn(
          cardId: 'c1',
          result: backend.GameResult.correct,
          durationMs: 800,
        ),
      ],
    );
    final payload = GameMasteryResultsPayload.fromEndedBackendSession(ended);
    expect(payload.session.turns, isEmpty);
    expect(payload.skillDeltas, isEmpty);
    expect(payload.session.sessionId, 'backend-1');
  });

  test('retry after finish reuses the ended session without a second endGame',
      () async {
    final ended = backend.GameSession(
      sessionId: 'backend-ended',
      userId: 'u1',
      gameType: 'wordMatchAudio',
      language: 'yoruba',
      startTime: DateTime.utc(2026, 1, 1),
      endTime: DateTime.utc(2026, 1, 1, 0, 1),
    );
    var endGameCalls = 0;
    final payload = await recoverMasteryResultsAfterFinishFailure(
      alreadyEndedSession: ended,
      endGame: () async {
        endGameCalls += 1;
        throw StateError('No active session');
      },
    );
    expect(endGameCalls, 0);
    expect(payload.session.sessionId, 'backend-ended');
    expect(payload.skillDeltas, isEmpty);
  });

  testWidgets('shared mastery results list real skill snapshots', (tester) async {
    await tester.pumpWidget(
      _host(GameMasteryResultsScreen(payload: _payloadWithSnapshots())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.text('Skills this round'), findsOneWidget);
    expect(find.text('yo tone'), findsOneWidget);
    expect(find.text('Improved'), findsOneWidget);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('finished session without mastery data is unavailable', (
    tester,
  ) async {
    final ended = backend.GameSession(
      sessionId: 'backend-2',
      userId: 'u1',
      gameType: 'wordMatchAudio',
      language: 'yoruba',
      startTime: DateTime.utc(2026, 1, 1),
      endTime: DateTime.utc(2026, 1, 1, 0, 1),
    );
    await tester.pumpWidget(
      _host(
        GameMasteryResultsScreen(
          payload: GameMasteryResultsPayload.fromEndedBackendSession(ended),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.unavailableKey), findsOneWidget);
    expect(
      find.text('Mastery details are not available for this round.'),
      findsOneWidget,
    );
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
  });

  testWidgets('missing results stay empty and failed loads can retry', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const GameMasteryResultsScreen.play()));
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.emptyKey), findsOneWidget);
    expect(find.text('No round is ready.'), findsOneWidget);

    var attempts = 0;
    await tester.pumpWidget(
      _host(
        GameMasteryResultsScreen.play(
          loadPayload: () async {
            attempts += 1;
            if (attempts == 1) {
              throw const MasteryResultsUnavailable();
            }
            return _payloadWithSnapshots();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.errorKey), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Skills this round'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('retry after a cleared session shows the ended round', (
    tester,
  ) async {
    final ended = backend.GameSession(
      sessionId: 'backend-retry',
      userId: 'u1',
      gameType: 'wordMatchAudio',
      language: 'yoruba',
      startTime: DateTime.utc(2026, 1, 1),
      endTime: DateTime.utc(2026, 1, 1, 0, 1),
      metadata: {
        'skill_mastery_snapshots': {
          'yo_tone': {'before': 0.2, 'after': 0.25},
        },
      },
    );
    var attempts = 0;
    var endGameCalls = 0;
    await tester.pumpWidget(
      _host(
        GameMasteryResultsScreen.play(
          loadPayload: () async {
            attempts += 1;
            if (attempts == 1) {
              throw const MasteryResultsUnavailable();
            }
            return recoverMasteryResultsAfterFinishFailure(
              alreadyEndedSession: ended,
              endGame: () async {
                endGameCalls += 1;
                throw StateError('No active session');
              },
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.errorKey), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(endGameCalls, 0);
    expect(find.text('Skills this round'), findsOneWidget);
    expect(find.text('yo tone'), findsOneWidget);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
  });

  testWidgets('offline result load shows retry', (tester) async {
    await tester.pumpWidget(
      _host(
        GameMasteryResultsScreen.play(
          loadPayload: () async {
            throw const MasteryResultsUnavailable(offline: true);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.offlineKey), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('legacy victory route opens shared mastery results', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        VictoryResultsScreen(
          xpEarned: 12,
          vocabularyLearned: 3,
          finalScore: 90,
          masteryPercent: 80,
          griotRank: 'Griot',
          idiomsLearnt: 1,
          onClaimRewards: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.byKey(GameMasteryResultsScreen.emptyKey), findsOneWidget);
    expect(find.text('90'), findsNothing);
    expect(find.text('80%'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
