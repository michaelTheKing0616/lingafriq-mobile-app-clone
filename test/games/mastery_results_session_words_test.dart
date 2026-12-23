import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart' as backend;
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/learning/spaced_repetition_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

backend.GameTurn _turn(
  String cardId,
  backend.GameResult result, {
  String? word,
  String? audio,
}) {
  return backend.GameTurn(
    cardId: cardId,
    result: result,
    durationMs: 500,
    feedback: {
      if (word != null) 'word': word,
      if (audio != null) 'audio_path': audio,
    },
  );
}

backend.GameSession _session(List<backend.GameTurn> turns) {
  return backend.GameSession(
    sessionId: 'mm-1',
    userId: 'u-words',
    gameType: 'memoryMap',
    language: 'yoruba',
    startTime: DateTime.utc(2026, 1, 1),
    turns: turns,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stored turn words split into matched and mistakes', () {
    final ended = withSessionWordsFromTurns(_session([
      _turn('a', backend.GameResult.incorrect, word: 'ilé', audio: 'a.mp3'),
      _turn('a', backend.GameResult.correct, word: 'ilé', audio: 'a.mp3'),
      _turn('b', backend.GameResult.incorrect, word: 'ọjà'),
      _turn('c', backend.GameResult.correct),
    ]));
    final matched = matchedWordsFromMetadata(ended.metadata);
    final mistakes = mistakeWordsFromMetadata(ended.metadata);
    expect(matched.map((w) => w.word), ['ilé']);
    expect(matched.single.audioPath, 'a.mp3');
    expect(mistakes.map((w) => w.word), ['ọjà']);
    expect(mistakes.single.audioPath, isNull);
  });

  test('turns without stored words add nothing', () {
    final ended = withSessionWordsFromTurns(_session([
      _turn('c', backend.GameResult.correct),
    ]));
    expect(ended.metadata.containsKey(kSessionMatchedWordsKey), isFalse);
  });

  testWidgets('summary shows matched words and mistakes with review action',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ended = withSessionWordsFromTurns(_session([
      _turn('a', backend.GameResult.correct, word: 'ilé'),
      _turn('b', backend.GameResult.incorrect, word: 'ọjà'),
    ]));
    await tester.pumpWidget(_host(GameMasteryResultsScreen(
      payload: GameMasteryResultsPayload.fromEndedBackendSession(ended),
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.matchedWordsKey), findsOneWidget);
    expect(find.text('ilé'), findsOneWidget);
    expect(find.byKey(GameMasteryResultsScreen.mistakesKey), findsOneWidget);
    expect(find.text('ọjà'), findsOneWidget);
    expect(find.text('Add to review'), findsOneWidget);
    expect(find.text('Play audio'), findsOneWidget);

    await tester.tap(find.text('Play audio'));
    await tester.pumpAndSettle();
    expect(find.text('Audio is unavailable for this word.'), findsOneWidget);

    await tester.tap(find.text('Add to review'));
    await tester.pumpAndSettle();
    expect(find.text('Added to review'), findsOneWidget);
    final due = SpacedRepetitionService().getDueCards('u-words');
    expect(due.map((c) => c.lessonItemId), contains('b'));
    SpacedRepetitionService().clearUserCards('u-words');
  });

  testWidgets('session without stored words shows no word sections',
      (tester) async {
    await tester.pumpWidget(_host(GameMasteryResultsScreen(
      payload: GameMasteryResultsPayload.fromEndedBackendSession(
        _session([_turn('c', backend.GameResult.correct)]),
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(GameMasteryResultsScreen.matchedWordsKey), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.mistakesKey), findsNothing);
  });
  turnWordHelperTests();
}

void turnWordHelperTests() {
  group('turnFeedbackWithWord', () {
    test('keeps existing feedback and stores the trimmed word', () {
      final fb = turnFeedbackWithWord({'event': 'x'}, word: '  ọjà ');
      expect(fb['event'], 'x');
      expect(fb['word'], 'ọjà');
      expect(fb.containsKey('audio_path'), isFalse);
    });

    test('stores a resolvable recording and drops a missing one', () {
      final withAudio = turnFeedbackWithWord(
        null,
        word: 'ilé',
        audioPath: 'https://cdn.example.com/ile.mp3',
      );
      expect(withAudio['audio_path'], 'https://cdn.example.com/ile.mp3');
      final noAudio = turnFeedbackWithWord(null, word: 'ilé', audioPath: '  ');
      expect(noAudio.containsKey('audio_path'), isFalse);
    });

    test('a blank word adds nothing', () {
      final fb = turnFeedbackWithWord({'a': 1}, word: ' ');
      expect(fb, {'a': 1});
    });

    test('stored words from other games reach the session metadata', () {
      final turns = [
        backend.GameTurn(
          cardId: 'ludo_1',
          result: backend.GameResult.incorrect,
          durationMs: 10,
          feedback: turnFeedbackWithWord(
            {'game': 'ludo', 'event': 'mcq_failed'},
            word: 'ilé',
          ),
        ),
      ];
      final words = sessionWordsFromBackendTurns(turns);
      expect(
        words[kSessionMistakeWordsKey]!.map((w) => w['word']),
        ['ilé'],
      );
    });
  });
}
