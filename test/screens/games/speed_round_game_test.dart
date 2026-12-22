import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/screens/games/speed_round_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

LocalVocabulary _word({
  required String id,
  required String word,
  required String translation,
  String? audioPath,
}) {
  return LocalVocabulary(
    id: id,
    word: word,
    translation: translation,
    language: 'Hausa',
    audioPath: audioPath,
    lastReviewedAt: DateTime.utc(2026, 1, 1),
    totalReviews: 1,
  );
}

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'hausa_card_0',
    language: 'Hausa',
    text: 'Sannu',
    ascii: 'Sannu',
    gloss: 'Hello',
    level: 'A0',
    tags: const ['universal-fallback'],
    audioNativeUrl: 'https://cdn.example/sannu.mp3',
  );
}

PhraseCard _sampleCard() {
  return PhraseCard(
    cardId: 'sample_hausa_1',
    language: 'Hausa',
    text: 'Ruwa',
    ascii: 'Ruwa',
    gloss: 'Water',
    level: 'A0',
    tags: const ['sample'],
    audioNativeUrl: 'https://cdn.example/ruwa.mp3',
  );
}

PhraseCard _languageWordsCard() {
  return PhraseCard(
    cardId: 'language_words_hausa_1',
    language: 'Hausa',
    text: 'Gida',
    ascii: 'Gida',
    gloss: 'House',
    level: 'A0',
    tags: const ['language-words'],
  );
}

class _FakeGameProvider extends GameProvider {
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => const [];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_speed_round_test',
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('missing reviewed words stay empty and ignore fallback and sample cards', () {
    final result = selectSpeedRoundItems(
      reviewed: const [],
      loadedCards: [_fallbackCard(), _sampleCard(), _languageWordsCard()],
    );

    expect(result.kind, SpeedRoundLoadKind.empty);
    expect(result.items, isEmpty);
    expect(speedRoundIsFallbackCard(_fallbackCard()), isTrue);
    expect(speedRoundIsFallbackCard(_sampleCard()), isTrue);
    expect(speedRoundIsFallbackCard(_languageWordsCard()), isTrue);
  });

  test('missing audio is reported and invents no playback path', () {
    expect(speedRoundHasRealAudio(null), isFalse);
    expect(speedRoundHasRealAudio(''), isFalse);
    expect(speedRoundHasRealAudio('   '), isFalse);

    final result = selectSpeedRoundItems(
      reviewed: [
        _word(id: '1', word: 'Ruwa', translation: 'Water'),
      ],
      loadedCards: const [],
    );

    expect(result.kind, SpeedRoundLoadKind.ready);
    expect(result.items, hasLength(1));
    expect(
      result.items.every((item) => !speedRoundHasRealAudio(item.audioPath)),
      isTrue,
    );
  });

  testWidgets('empty reviewed words show retry and no sample pool', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        SpeedRoundGame(
          language: 'Hausa',
          reviewedWordsResolver: (_) => const [],
          loadedCardsResolver: () => [
            _fallbackCard(),
            _sampleCard(),
            _languageWordsCard(),
          ],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(SpeedRoundGame.emptyKey));

    expect(find.byKey(SpeedRoundGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('+10'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('store failure shows unavailable with retry', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        SpeedRoundGame(
          language: 'Hausa',
          reviewedWordsResolver: (_) => throw StateError('store closed'),
          loadedCardsResolver: () => const [],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(SpeedRoundGame.unavailableKey));

    expect(find.byKey(SpeedRoundGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Score'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('ending a real round opens shared mastery results without a score',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final words = [
      _word(id: '1', word: 'Ruwa', translation: 'Water'),
      _word(id: '2', word: 'Abinci', translation: 'Food'),
    ];
    await tester.pumpWidget(
      _host(
        SpeedRoundGame(
          language: 'Hausa',
          reviewedWordsResolver: (_) => words,
          loadedCardsResolver: () => const [],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(SpeedRoundGame.correctKey));

    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('+10'), findsNothing);
    expect(find.byKey(SpeedRoundGame.audioMissingKey), findsOneWidget);
    expect(find.text('Ruwa'), findsOneWidget);

    tester.widget<InkWell>(
      find.descendant(
        of: find.byKey(SpeedRoundGame.correctKey),
        matching: find.byType(InkWell),
      ),
    ).onTap!();
    await tester.pump();
    tester.takeException();
    await _pumpUntil(tester, find.text('Abinci'));

    expect(find.text('Abinci'), findsOneWidget);
    expect(find.text('Score'), findsNothing);

    tester.widget<InkWell>(
      find.descendant(
        of: find.byKey(SpeedRoundGame.correctKey),
        matching: find.byType(InkWell),
      ),
    ).onTap!();
    await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.textContaining('Final Score'), findsNothing);
    expect(find.textContaining('Points Earned'), findsNothing);
    expect(find.text("Time's Up!"), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
    await _unmount(tester);
  });
}
