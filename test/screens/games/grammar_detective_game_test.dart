import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_lesson.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/grammar_detective_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

LocalLesson _unreviewedLesson() {
  return LocalLesson(
    id: 'lesson_grammar_1',
    title: 'Market grammar',
    content: 'Mo wa ni oja',
    language: 'Yoruba',
    level: 'A1',
    downloadedAt: DateTime.utc(2026, 1, 1),
    metadata: const {
      'type': 'grammar_case',
      'sentence': 'Mo wa ni oja',
      'correctSentence': 'Mo wà ní ọjà',
    },
  );
}

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'yoruba_card_0',
    language: 'Yoruba',
    text: 'Ẹ kú àárọ̀',
    ascii: 'E ku aaro',
    gloss: 'Good morning',
    level: 'A0',
    tags: const ['universal-fallback'],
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
      sessionId: 'sess_grammar_detective_test',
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

  test('missing reviewed grammar cases stay empty and ignore unreviewed lessons',
      () {
    final result = selectGrammarDetectiveCases(reviewed: const []);
    expect(result.kind, GrammarDetectiveLoadKind.empty);
    expect(result.items, isEmpty);

    final fromLessons = grammarDetectiveCasesFromLessons(
      lessons: [_unreviewedLesson()],
      language: 'Yoruba',
    );
    expect(fromLessons, isEmpty);
    expect(grammarDetectiveHasRealAudio(null), isFalse);
    expect(grammarDetectiveHasRealAudio(''), isFalse);
  });

  testWidgets('empty reviewed grammar cases show retry and no sample pool', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        GrammarDetectiveGame(
          language: 'Yoruba',
          reviewedCasesResolver: (_) => const [],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(GrammarDetectiveGame.emptyKey));

    expect(find.byKey(GrammarDetectiveGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Ẹ kú àárọ̀'), findsNothing);
    expect(find.text('Practice makes perfect in Yoruba.'), findsNothing);
    expect(find.textContaining('Accuracy'), findsNothing);
    expect(find.text('Score'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('store failure shows unavailable with retry', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        GrammarDetectiveGame(
          language: 'Yoruba',
          reviewedCasesResolver: (_) => throw StateError('store closed'),
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(GrammarDetectiveGame.unavailableKey));

    expect(find.byKey(GrammarDetectiveGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Ẹ kú àárọ̀'), findsNothing);
    expect(find.textContaining('Accuracy'), findsNothing);
    expect(find.text('Score'), findsNothing);
    await _unmount(tester);
  });
}
