import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/games/talking_drum/talking_drum_game.dart';
import 'package:lingafriq/games/talking_drum/talking_drum_screen.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_models.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/learning/pronunciation/tone_models.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/drum_word_game.dart';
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
      sessionId: 'sess_drum_word_test',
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

Future<void> _pumpUntilAny(
  WidgetTester tester,
  List<Finder> finders, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finders.any((finder) => finder.evaluate().isNotEmpty)) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

ToneModelsCatalog _catalog() {
  return loadToneModelsCatalogFromJson(
    File('assets/data/tone/models.json').readAsStringSync(),
  );
}

ToneGamePoolBuildResult _emptyPool() {
  return const ToneGamePoolBuildResult(
    lexemes: [],
    inventory: null,
    diagnostics: ToneGamePoolDiagnostics(
      included: 0,
      excludedUnverified: 0,
      excludedMissingTone: 0,
      excludedNonTonalLanguage: 0,
    ),
    options: [],
  );
}

void _expectNoInventedDrumWordPlay() {
  expect(find.text('Bàtà'), findsNothing);
  expect(find.text('Ọmọ'), findsNothing);
  expect(find.text('Ìyá'), findsNothing);
  expect(find.text('Bàbá'), findsNothing);
  expect(find.text('DUM · da-da · DUM'), findsNothing);
  expect(find.text('DUM da-da DUM'), findsNothing);
  expect(find.textContaining('DUM'), findsNothing);
  expect(find.text('Drum Rhythm Pattern:'), findsNothing);
  expect(find.text('Which word matches this rhythm?'), findsNothing);
  expect(find.text('Select the matching word:'), findsNothing);
  expect(find.text('Matching Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_drumToWordMatching': true,
    });
  });

  test('Play slug yoruba maps to yo', () {
    expect(talkingDrumModelCodeForPlayLanguage('yoruba'), 'yo');
    expect(talkingDrumModelCodeForPlayLanguage('Yoruba'), 'yo');
    expect(talkingDrumModelCodeForPlayLanguage('yo'), 'yo');
    expect(talkingDrumModelCodeForPlayLanguage('twi'), 'twi');
    expect(talkingDrumModelCodeForPlayLanguage('twi'), isNot('yo'));
  });

  testWidgets('Drum Word opens Talking Drum', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        DrumWordGame(
          language: 'yoruba',
          catalogLoader: () async => _catalog(),
          poolLoader: ({
            required catalog,
            required languageCode,
            required fetchLimit,
          }) async {
            return _emptyPool();
          },
        ),
      ),
    );
    await _pumpUntilAny(tester, [
      find.byType(TalkingDrumScreen),
      find.byKey(TalkingDrumScreen.emptyKey),
    ]);

    expect(find.byType(TalkingDrumScreen), findsOneWidget);
    _expectNoInventedDrumWordPlay();
    await _unmount(tester);
  });

  testWidgets(
    'fallback words Bàtà/Ọmọ/Ìyá/Bàbá, invented DUM rhythm, WordMatch prompts, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          DrumWordGame(
            language: 'yoruba',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              return _emptyPool();
            },
          ),
        ),
      );
      await _pumpUntilAny(tester, [
        find.byKey(TalkingDrumScreen.emptyKey),
        find.byKey(TalkingDrumScreen.unavailableKey),
      ]);

      _expectNoInventedDrumWordPlay();
      await _unmount(tester);
    },
  );

  testWidgets('Play slug yoruba maps to yo', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? requestedCode;
    await tester.pumpWidget(
      _host(
        DrumWordGame(
          language: 'yoruba',
          catalogLoader: () async => _catalog(),
          poolLoader: ({
            required catalog,
            required languageCode,
            required fetchLimit,
          }) async {
            requestedCode = languageCode;
            return _emptyPool();
          },
        ),
      ),
    );
    await _pumpUntilAny(tester, [
      find.byKey(TalkingDrumScreen.emptyKey),
      find.byKey(TalkingDrumScreen.unavailableKey),
    ]);

    expect(requestedCode, 'yo');
    expect(find.byType(TalkingDrumScreen), findsOneWidget);
    _expectNoInventedDrumWordPlay();
    await _unmount(tester);
  });

  testWidgets(
    'missing verified tone content shows empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          DrumWordGame(
            language: 'yoruba',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              loads += 1;
              return _emptyPool();
            },
          ),
        ),
      );
      await _pumpUntilAny(tester, [
        find.byKey(TalkingDrumScreen.emptyKey),
        find.byKey(TalkingDrumScreen.unavailableKey),
      ]);

      expect(
        find.byKey(TalkingDrumScreen.emptyKey).evaluate().isNotEmpty ||
            find.byKey(TalkingDrumScreen.unavailableKey).evaluate().isNotEmpty,
        isTrue,
      );
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedDrumWordPlay();

      tester
          .widget<LingEmptyState>(find.byKey(TalkingDrumScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntilAny(tester, [
        find.byKey(TalkingDrumScreen.emptyKey),
        find.byKey(TalkingDrumScreen.unavailableKey),
      ]);
      expect(loads, greaterThan(1));
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedDrumWordPlay();
      await _unmount(tester);
    },
  );
}
