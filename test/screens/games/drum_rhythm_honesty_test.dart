import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/games/drum_rhythm/drum_rhythm_models.dart';
import 'package:lingafriq/games/drum_rhythm/drum_rhythm_screen.dart';
import 'package:lingafriq/games/widgets/game_answer_tile.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'yoruba_card_0',
    language: 'Yoruba',
    text: 'Ẹ kú àárọ̀',
    ascii: 'E ku aaro',
    gloss: 'Good morning',
    level: 'A0',
    tags: const ['universal-fallback', 'language-words'],
  );
}

class _FakeGameProvider extends GameProvider {
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => [_fallbackCard()];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_drum_rhythm_test',
      userId: userId,
      gameType: gameType.name,
      language: language,
      level: level,
      startTime: DateTime.utc(2026, 1, 1),
    );
    return _session!;
  }

  @override
  Future<void> completeTurn({
    required String cardId,
    required GameResult result,
    required int durationMs,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
  }) async {
    final current = _session;
    if (current == null) return;
    _session = current.copyWith(
      turns: [
        ...current.turns,
        GameTurn(
          cardId: cardId,
          userAction: userAction,
          result: result,
          durationMs: durationMs,
          confidence: confidence,
          feedback: feedback,
        ),
      ],
    );
  }

  @override
  Future<GameSession> endGame() async {
    final current = _session;
    if (current == null) {
      throw StateError('No active session');
    }
    final ended = current.copyWith(endTime: DateTime.utc(2026, 1, 1, 0, 1));
    _session = null;
    return ended;
  }
}

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      gameProvider.overrideWith(_FakeGameProvider.new),
      lazyGameLoaderProvider.overrideWith(
        (ref) => LazyGameLoader(
          ref,
          prefetchCards: (GameType _, {required String language}) async {},
        ),
      ),
    ],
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

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoPolieFallbackContent() {
  expect(find.text('DUM da-da DUM'), findsNothing);
  expect(find.text('Traditional rhythm pattern'), findsNothing);
  expect(find.text('dance'), findsNothing);
  expect(find.text('DANCE'), findsNothing);
  expect(find.text('greeting'), findsNothing);
  expect(find.text('GREETING'), findsNothing);
  expect(find.text('farewell'), findsNothing);
  expect(find.text('FAREWELL'), findsNothing);
  expect(find.text('celebration'), findsNothing);
  expect(find.text('CELEBRATION'), findsNothing);
  expect(find.text('work'), findsNothing);
  expect(find.text('WORK'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You scored'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoPolieFallbackContent();
  _expectNoAccuracyPercents();
}

DrumRhythmContent _reviewedFixtureWithStoredOptions() {
  return const DrumRhythmContent(
    pattern: 'Stored beat pattern',
    context: 'Stored rhythm context',
    correctWord: 'Stored correct',
    options: ['Stored correct', 'Stored other'],
    contentId: 'yo.drum.reviewed',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_drumRhythmShadowing': true,
    });
  });

  test(
    'parser skips unreviewed Drum Rhythm rows and keeps expert_reviewed stored fields',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "drum_rhythm",
      "label": "draft",
      "pattern": "DUM da-da DUM",
      "correct_word": "dance",
      "options": ["dance", "greeting", "farewell", "celebration", "work"]
    },
    {
      "id": "yo.drum.reviewed",
      "kind": "drum_rhythm",
      "label": "expert_reviewed",
      "pattern": "Stored beat pattern",
      "correct_word": "Stored correct",
      "options": ["Stored correct", "Stored other"]
    }
  ]
}
''';
      final items = parseDrumRhythmReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.pattern, 'Stored beat pattern');
      expect(items.single.correctWord, 'Stored correct');
      expect(items.single.options, ['Stored correct', 'Stored other']);
    },
  );

  test(
    'parser skips reviewed rows that omit stored pattern, correct word, or options',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.pattern",
      "kind": "drum_rhythm",
      "label": "expert_reviewed",
      "correct_word": "Stored correct",
      "options": ["Stored correct", "Stored other"]
    },
    {
      "id": "missing.word",
      "kind": "drum_rhythm",
      "label": "expert_reviewed",
      "pattern": "Stored beat pattern",
      "options": ["Stored correct", "Stored other"]
    },
    {
      "id": "missing.options",
      "kind": "drum_rhythm",
      "label": "expert_reviewed",
      "pattern": "Stored beat pattern",
      "correct_word": "Stored correct"
    }
  ]
}
''';
      final items = parseDrumRhythmReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  test('TTS paths are not treated as recordings', () {
    expect(drumRhythmHasRealAudio('tts://generated'), isFalse);
    expect(drumRhythmHasRealAudio('synthetic_voice.mp3'), isFalse);
    expect(drumRhythmHasRealAudio(''), isFalse);
    expect(drumRhythmHasRealAudio(null), isFalse);
  });

  testWidgets(
    'Polie fallback content is not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const DrumRhythmScreen(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.emptyKey));

      expect(find.byKey(DrumRhythmScreen.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const DrumRhythmScreen(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.emptyKey));
      expect(find.byKey(DrumRhythmScreen.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed content shows under review and Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          DrumRhythmScreen(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.emptyKey));

      expect(find.byKey(DrumRhythmScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(DrumRhythmScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(DrumRhythmScreen.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'no accuracy percent or local score dialog',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          DrumRhythmScreen(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [
              _reviewedFixtureWithStoredOptions(),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored beat pattern'));

      expect(find.text('Stored beat pattern'), findsOneWidget);
      _expectNoAccuracyPercents();

      tester
          .widget<GameAnswerTile>(
            find.byKey(DrumRhythmScreen.optionKey('Stored correct')),
          )
          .onTap!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.finishKey));
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(find.byKey(DrumRhythmScreen.finishKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.text('Game Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You scored'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'reviewed stored options are not padded with invented distractors',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          DrumRhythmScreen(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [
              _reviewedFixtureWithStoredOptions(),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored beat pattern'));

      expect(find.text('Stored beat pattern'), findsOneWidget);
      expect(find.text('Stored correct'), findsOneWidget);
      expect(find.text('Stored other'), findsOneWidget);
      expect(find.byKey(DrumRhythmScreen.optionKey('Stored correct')), findsOneWidget);
      expect(find.byKey(DrumRhythmScreen.optionKey('Stored other')), findsOneWidget);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();
      expect(find.byKey(DrumRhythmScreen.audioMissingKey), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows an unavailable state with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          DrumRhythmScreen(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(DrumRhythmScreen.unavailableKey));

      expect(find.byKey(DrumRhythmScreen.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );
}
