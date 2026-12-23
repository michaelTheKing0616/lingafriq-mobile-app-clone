import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/screens/games/speed_challenge_game.dart';
import 'package:lingafriq/screens/games/speed_round_game.dart';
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
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => const [],
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(SpeedChallengeGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('Points Earned'), findsNothing);
    expect(find.textContaining('Final Score'), findsNothing);
  });

  testWidgets('store failure shows unavailable with retry', (tester) async {
    await tester.pumpWidget(
      _host(
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => throw StateError('store closed'),
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(SpeedChallengeGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Score'), findsNothing);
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
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => words,
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Score'), findsNothing);
    expect(find.byKey(SpeedChallengeGame.startKey), findsOneWidget);
    await tester.tap(find.byKey(SpeedChallengeGame.startKey));
    await tester.pump();

    expect(find.byKey(SpeedChallengeGame.countdownKey), findsOneWidget);
    expect(find.text('Score'), findsNothing);

    Future<void> answerCurrent() async {
      final waterPrompt = find.text('What is "Water"?');
      final foodPrompt = find.text('What is "Food"?');
      if (waterPrompt.evaluate().isNotEmpty) {
        await tester.tap(find.text('Ruwa'));
      } else if (foodPrompt.evaluate().isNotEmpty) {
        await tester.tap(find.text('Abinci'));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await answerCurrent();
    await answerCurrent();
    await tester.pumpAndSettle();

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.textContaining('Final Score'), findsNothing);
    expect(find.textContaining('Points Earned'), findsNothing);
    expect(find.text('Congratulations!'), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
  });

  testWidgets('calm mode hides the countdown and still opens shared results', (
    tester,
  ) async {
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
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => words,
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SpeedChallengeGame.calmModeKey));
    await tester.pump();
    await tester.tap(find.byKey(SpeedChallengeGame.startKey));
    await tester.pump();

    expect(find.byKey(SpeedChallengeGame.countdownKey), findsNothing);

    // Well past the timed round length: calm mode must not end the round.
    await tester.pump(const Duration(seconds: kSpeedChallengeRoundSeconds + 5));
    expect(find.byType(GameMasteryResultsScreen), findsNothing);

    Future<void> answerCurrent() async {
      if (find.text('What is "Water"?').evaluate().isNotEmpty) {
        await tester.tap(find.text('Ruwa'));
      } else if (find.text('What is "Food"?').evaluate().isNotEmpty) {
        await tester.tap(find.text('Abinci'));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await answerCurrent();
    await answerCurrent();
    await tester.pumpAndSettle();

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
  });

  testWidgets('mode picker offers Sprint and Rounds, and Rounds opens Speed Round', (
    tester,
  ) async {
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
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => words,
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(SpeedChallengeGame.sprintModeKey), findsOneWidget);
    expect(find.byKey(SpeedChallengeGame.roundsModeKey), findsOneWidget);
    expect(find.byType(SpeedRoundGame), findsNothing);

    await tester.tap(find.byKey(SpeedChallengeGame.roundsModeKey));
    await tester.pump();
    expect(find.byKey(SpeedChallengeGame.calmModeKey), findsNothing);

    await tester.tap(find.byKey(SpeedChallengeGame.startKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SpeedRoundGame), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('legacy Speed Round entry opens Speed Challenge in Rounds mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        SpeedChallengeGame(
          languageName: 'Hausa',
          initialMode: SpeedChallengeMode.rounds,
          dueWordsResolver: (_) => [
            _word(id: '1', word: 'Ruwa', translation: 'Water'),
            _word(id: '2', word: 'Abinci', translation: 'Food'),
          ],
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final picker = tester.widget<SegmentedButton<SpeedChallengeMode>>(
      find.byType(SegmentedButton<SpeedChallengeMode>),
    );
    expect(picker.selected, {SpeedChallengeMode.rounds});
  });
  test('adaptive pacing lengthens below 80% and returns to normal from 85%', () {
    int extra(int answered, int correct, {bool lengthened = false, bool adaptive = true, bool calm = false}) =>
        speedChallengeAdaptiveExtraSeconds(
          adaptive: adaptive,
          calm: calm,
          answered: answered,
          correct: correct,
          currentlyLengthened: lengthened,
        );
    expect(extra(2, 1), kSpeedChallengeAdaptiveExtraSeconds);
    expect(extra(5, 4, lengthened: true), kSpeedChallengeAdaptiveExtraSeconds);
    expect(extra(5, 4), 0);
    expect(extra(7, 6, lengthened: true), 0);
    expect(extra(1, 1, lengthened: true), 0);
    expect(extra(2, 0, adaptive: false), 0);
    expect(extra(2, 0, calm: true), 0);
    expect(extra(0, 0), 0);
  });

  testWidgets('adaptive mode adds time after a wrong answer while accuracy is low',
      (tester) async {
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
        SpeedChallengeGame(
          language: _hausa(),
          dueWordsResolver: (_) => words,
          reviewedWordsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Adaptive pace'), findsOneWidget);
    await tester.tap(find.byKey(SpeedChallengeGame.adaptiveModeKey));
    await tester.pump();
    await tester.tap(find.byKey(SpeedChallengeGame.startKey));
    await tester.pump();

    String countdown() => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(SpeedChallengeGame.countdownKey),
            matching: find.byType(Text),
          ),
        )
        .data!;

    final before = int.parse(countdown());
    final wrong = find.text('What is "Water"?').evaluate().isNotEmpty
        ? 'Abinci'
        : 'Ruwa';
    await tester.tap(find.text(wrong).first);
    await tester.pump();
    final after = int.parse(countdown());
    expect(after, before + kSpeedChallengeAdaptiveExtraSeconds);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
