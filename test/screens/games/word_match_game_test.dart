import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/screens/games/word_match_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Language _hausa() {
  return Language(
    id: 1,
    total_score: 0,
    total_count: 0,
    completed: 0,
    name: 'Hausa',
    background: '',
    Inrtoduction: '',
    is_published: true,
    is_featured: false,
    level_language: 'beginner',
  );
}

LocalVocabulary _word({
  required String id,
  required String word,
  required String translation,
}) {
  return LocalVocabulary(
    id: id,
    word: word,
    translation: translation,
    language: 'Hausa',
    lastReviewedAt: DateTime.utc(2026, 1, 1),
    totalReviews: 1,
  );
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('empty due and reviewed words show retry and no sample pool', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        WordMatchGame(
          language: _hausa(),
          dueWordsResolver: (_) => const [],
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(WordMatchGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('Final Score'), findsNothing);
  });

  testWidgets('store failure shows unavailable with retry', (tester) async {
    await tester.pumpWidget(
      _host(
        WordMatchGame(
          language: _hausa(),
          dueWordsResolver: (_) => throw StateError('store closed'),
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(WordMatchGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
  });

  testWidgets('ending a real round opens shared mastery results', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final words = [
      _word(id: '1', word: 'Ruwa', translation: 'Water'),
      _word(id: '2', word: 'Abinci', translation: 'Food'),
    ];
    await tester.pumpWidget(
      _host(
        WordMatchGame(
          language: _hausa(),
          dueWordsResolver: (_) => words,
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Score'), findsNothing);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);

    Future<void> tapWord(String label) async {
      final finder = find.text(label);
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pump();
    }

    await tapWord('Water');
    await tapWord('Ruwa');
    await tapWord('Food');
    await tapWord('Abinci');
    await tester.pumpAndSettle();

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.textContaining('Final Score'), findsNothing);
    expect(find.text('Congratulations!'), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
  });
  test('finished round writes verified vocabulary events per stored word id', () async {
    final model = LearnerModelService.instance;
    await model.initialize();
    final metadata = await wordMatchVocabularyWritebackMetadata(
      sessionId: 'wm_sess_unit_1',
      learnerId: '7',
      outcomes: const [
        (vocabId: 'wm_v1', correct: false),
        (vocabId: 'wm_v1', correct: true),
        (vocabId: 'wm_v2', correct: true),
      ],
      base: const {'practice_not_scored': true},
      learnerModel: model,
    );
    final events = model.eventsForSession('wm_sess_unit_1');
    expect(events.map((e) => e.skillId).toList(), ['wm_v1', 'wm_v1', 'wm_v2']);
    expect(events.map((e) => e.wasCorrect).toList(), [false, true, true]);
    expect(events.every((e) => e.learnerId == '7'), isTrue);
    expect(metadata['practice_not_scored'], isTrue);
    final session = GameSession(
      sessionId: 'wm_sess_unit_1',
      userId: '7',
      gameId: 'word_match',
      language: 'hausa',
      startTime: DateTime.utc(2026, 12, 23),
      metadata: metadata,
    );
    expect(
      skillDeltasFromGameSession(session).map((d) => d.skillId).toSet(),
      {'wm_v1', 'wm_v2'},
    );
  });

  test('no stored learner id writes nothing and claims no progress', () async {
    final model = LearnerModelService.instance;
    await model.initialize();
    final metadata = await wordMatchVocabularyWritebackMetadata(
      sessionId: 'wm_sess_unit_2',
      learnerId: null,
      outcomes: const [(vocabId: 'wm_v3', correct: true)],
      base: const {'practice_not_scored': true},
      learnerModel: model,
    );
    expect(model.eventsForSession('wm_sess_unit_2'), isEmpty);
    expect(metadata.containsKey('skill_mastery_snapshots'), isFalse);
  });

  toneTwinTests();
}

void toneTwinTests() {
  WordPair p(String w, [String? audio]) =>
      WordPair(english: 'x', translation: w, audioPath: audio);

  test('tone base removes tone marks but keeps dot-below letters', () {
    expect(wordMatchToneBase('ìgbà'), wordMatchToneBase('igba'));
    expect(wordMatchToneBase('i\u0300gba'), 'igba');
    expect(wordMatchToneBase('ọkọ'), isNot(wordMatchToneBase('oko')));
  });

  test('tone twins need same letters, different tones, and real audio', () {
    final groups = wordMatchToneTwinGroups([
      p('igba', 'https://cdn.example/a.mp3'),
      p('ìgbà', 'https://cdn.example/b.mp3'),
      p('igba', 'https://cdn.example/dup.mp3'),
      p('oko', 'https://cdn.example/c.mp3'),
      p('ọkọ', 'https://cdn.example/d.mp3'),
      p('owo'),
      p('owó', 'https://cdn.example/e.mp3'),
    ]);
    expect(groups.length, 1);
    expect(groups.single.map((w) => w.translation), ['igba', 'ìgbà']);
  });
}
