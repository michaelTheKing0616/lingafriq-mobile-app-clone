import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/cultural_etiquette_game.dart';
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
      sessionId: 'sess_cultural_etiquette_test',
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

void _expectNoFallbackScenarios() {
  expect(
    find.text('You meet an elder in the village. How do you greet them?'),
    findsNothing,
  );
}

void _expectNoFallbackOptions() {
  expect(find.text('Greet with respect using formal language'), findsNothing);
  expect(find.text('Say hello casually'), findsNothing);
  expect(find.text('Wave from a distance'), findsNothing);
  expect(find.text('Ignore them'), findsNothing);
}

void _expectNoUnreviewedBundledPrompts() {
  expect(find.text('Offering seat'), findsNothing);
  expect(find.text('Ẹ jọ̀wọ́, jókòó.'), findsNothing);
  expect(find.text('Receiving with two hands'), findsNothing);
  expect(find.text('Ẹ ṣé pupọ̀.'), findsNothing);
  expect(find.text('Please sit'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Etiquette Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('You handled'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackScenarios();
  _expectNoFallbackOptions();
  _expectNoUnreviewedBundledPrompts();
  _expectNoAccuracyPercents();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_culturalEtiquetteScenarios': true,
    });
  });

  test(
    'parser skips unreviewed CulturalEtiquette rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "scenarios": [
    {
      "id": "bundled.unreviewed",
      "kind": "cultural_etiquette",
      "label": "draft",
      "scenario": "Offering seat",
      "prompt": "Ẹ jọ̀wọ́, jókòó.",
      "response_options": ["Please sit", "Ignore them"],
      "correct_response": "Please sit",
      "kind_consequence": "The elder is seated with respect.",
      "audio_path": "assets/audio/unreviewed.mp3"
    },
    {
      "id": "yo.etiquette.reviewed",
      "kind": "cultural_etiquette",
      "label": "expert_reviewed",
      "scenario": "Stored scenario",
      "response_options": ["Stored response A", "Stored response B"],
      "correct_response": "Stored response A",
      "kind_consequence": "Stored kind consequence",
      "audio_path": "assets/audio/reviewed-etiquette.mp3"
    }
  ]
}
''';
      final scenarios = parseCulturalEtiquetteReviewedScenariosFromJson(
        raw,
        language: 'yoruba',
      );
      expect(scenarios, hasLength(1));
      expect(scenarios.single.scenario, 'Stored scenario');
      expect(scenarios.single.responseOptions, [
        'Stored response A',
        'Stored response B',
      ]);
      expect(scenarios.single.correctResponse, 'Stored response A');
      expect(scenarios.single.kindConsequence, 'Stored kind consequence');
      expect(
        scenarios.single.audioPath,
        'assets/audio/reviewed-etiquette.mp3',
      );
    },
  );

  testWidgets(
    'fallback scenarios, fallback options, unreviewed bundled CulturalEtiquette prompts, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const CulturalEtiquetteGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(CulturalEtiquetteGame.emptyKey));

      expect(find.byKey(CulturalEtiquetteGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const CulturalEtiquetteGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(CulturalEtiquetteGame.emptyKey));
      expect(find.byKey(CulturalEtiquetteGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed content shows empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          CulturalEtiquetteGame(
            language: 'yoruba',
            reviewedScenariosResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(CulturalEtiquetteGame.emptyKey));

      expect(find.byKey(CulturalEtiquetteGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byKey(CulturalEtiquetteGame.audioMissingKey), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(CulturalEtiquetteGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(CulturalEtiquetteGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(CulturalEtiquetteGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );
}
