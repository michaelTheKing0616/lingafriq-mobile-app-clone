import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/games/gamekit/game_animation_bridge.dart';
import 'package:lingafriq/games/gamekit/game_difficulty.dart';
import 'package:lingafriq/games/gamekit/game_engine.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_feedback.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_game.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_models.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_scoring.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_screen.dart';
import 'package:lingafriq/learning/pronunciation/tone_models.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/polie_game_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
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

ToneGamePoolBuildResult _yorubaPool(ToneModelsCatalog catalog) {
  final inventory = resolveToneModel(catalog, 'yo');
  return ToneGamePoolBuildResult(
    lexemes: const [
      ToneGameLexeme(
        lexemeId: 'yo.lex.kaaro',
        language: 'yo',
        toneMarkedForm: 'káàrọ̀',
        tonePattern: ['H', 'L'],
        syllables: ['kaa', 'ro'],
        englishGloss: 'good morning',
      ),
    ],
    inventory: inventory,
    diagnostics: const ToneGamePoolDiagnostics(
      included: 1,
      excludedUnverified: 0,
      excludedMissingTone: 0,
      excludedNonTonalLanguage: 0,
    ),
    options: toneInventoryOptions(inventory),
  );
}

ToneForgeGame _game({
  Future<ToneModelsCatalog> Function()? catalogLoader,
  ToneForgePoolLoader? poolLoader,
}) {
  return ToneForgeGame(
    engine: GameEngine(
      scoring: ToneForgeScoringEngine(),
      difficulty: DefaultGameDifficultyEngine(),
      feedback: const ToneForgeFeedbackEngine(),
      animation: GameAnimationBridge(),
    ),
    polieClient: PolieGameClient(),
    catalogLoader: catalogLoader,
    poolLoader: poolLoader,
  );
}

GameSession _session({String language = 'yoruba'}) {
  return GameSession(
    sessionId: 'tone_forge_honesty',
    userId: 'tester',
    gameId: 'tone_forge',
    language: language,
    startTime: DateTime.utc(2026, 1, 1),
  );
}

void _expectNoPolieFallbackContent() {
  expect(find.text('Loading...'), findsNothing);
  expect(find.text('0.3, 0.5, 0.7, 0.5, 0.3'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You scored'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.byKey(ToneForgeScreen.scoreKey), findsNothing);
}

void _expectNoHighMidLowUi() {
  expect(find.text('High'), findsNothing);
  expect(find.text('Mid'), findsNothing);
  expect(find.text('Low'), findsNothing);
  expect(find.byKey(ToneForgeScreen.lexicalToneUiKey), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('Play slugs map to tone-model codes in models.json', () {
    expect(toneForgeModelCodeForPlayLanguage('yoruba'), 'yo');
    expect(toneForgeModelCodeForPlayLanguage('swahili'), 'sw');
    expect(toneForgeModelCodeForPlayLanguage('yo'), 'yo');
    expect(toneForgeModelCodeForPlayLanguage(''), isEmpty);
    expect(toneForgeModelCodeForPlayLanguage(''), isNot('yo'));
    expect(toneForgeHasRealRecording('tts://generated'), isFalse);
    expect(toneForgeHasRealRecording('synthetic_voice.mp3'), isFalse);
    expect(toneForgeHasRealRecording(''), isFalse);
    expect(toneForgeHasRealRecording(null), isFalse);
  });

  test('stored learner language is read and missing language stays null', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    expect(await resolveToneForgeStoredLanguage(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'swahili',
    });
    expect(await resolveToneForgeStoredLanguage(), 'swahili');
  });

  test('loadContent uses verified lexemes and never Polie fallback', () async {
    final catalog = _catalog();
    final game = _game(
      catalogLoader: () async => catalog,
      poolLoader: ({
        required catalog,
        required languageCode,
        required fetchLimit,
      }) async {
        expect(languageCode, 'yo');
        return _yorubaPool(catalog);
      },
    );

    final content = await game.loadContent(_session());
    expect(content.text, 'káàrọ̀');
    expect(content.text, isNot('Loading...'));
    expect(content.targetPitchContour, isEmpty);
    expect(content.contentId, 'yo.lex.kaaro');
    expect(content.tonePattern, ['H', 'L']);
  });

  test('loadContent throws when verified items are missing', () async {
    final catalog = _catalog();
    final game = _game(
      catalogLoader: () async => catalog,
      poolLoader: ({
        required catalog,
        required languageCode,
        required fetchLimit,
      }) async =>
          _emptyPool(),
    );

    expect(
      () => game.loadContent(_session()),
      throwsA(isA<StateError>()),
    );
  });

  test('Swahili loadContent does not invent a High-Mid-Low inventory', () async {
    final catalog = _catalog();
    var poolRequested = false;
    final game = _game(
      catalogLoader: () async => catalog,
      poolLoader: ({
        required catalog,
        required languageCode,
        required fetchLimit,
      }) async {
        poolRequested = true;
        return _emptyPool();
      },
    );

    expect(
      () => game.loadContent(_session(language: 'swahili')),
      throwsA(isA<StateError>()),
    );
    expect(poolRequested, isFalse);
  });

  testWidgets(
    'Polie fallback content is not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneForgeScreen(
            language: 'yoruba',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async =>
                _emptyPool(),
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.emptyKey));

      expect(find.byKey(ToneForgeScreen.emptyKey), findsOneWidget);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing verified content shows under review and Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ToneForgeScreen(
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
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.emptyKey));

      expect(find.byKey(ToneForgeScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();

      tester
          .widget<LingEmptyState>(find.byKey(ToneForgeScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(ToneForgeScreen.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'fallback Loading... contour is not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneForgeScreen(
            language: 'yoruba',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async =>
                _yorubaPool(catalog),
          ),
        ),
      );
      await _pumpUntil(tester, find.text('káàrọ̀'));

      expect(find.text('káàrọ̀'), findsOneWidget);
      expect(find.text('Loading...'), findsNothing);
      expect(find.textContaining('0.3'), findsNothing);
      _expectNoPolieFallbackContent();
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
          ToneForgeScreen(
            language: 'yoruba',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async =>
                _yorubaPool(catalog),
          ),
        ),
      );
      await _pumpUntil(tester, find.text('káàrọ̀'));

      expect(find.text('káàrọ̀'), findsOneWidget);
      expect(find.byKey(ToneForgeScreen.audioMissingKey), findsOneWidget);
      _expectNoAccuracyPercents();

      await tester.tap(find.textContaining('High').first);
      await tester.pump();
      await tester.tap(find.text('Check tone'));
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.finishKey));
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(find.byKey(ToneForgeScreen.finishKey))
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
    'Swahili does not show High-Mid-Low tone choices',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneForgeScreen(
            language: 'swahili',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              fail('Swahili must not load a lexical tone pool');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.errorKey));

      expect(find.byKey(ToneForgeScreen.errorKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHighMidLowUi();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows an error state with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneForgeScreen(
            language: 'yoruba',
            catalogLoader: () async {
              throw StateError('catalog closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.errorKey));

      expect(find.byKey(ToneForgeScreen.errorKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'Play route loads verified items instead of an empty no-loader page',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });

      String? requestedLanguage;
      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              requestedLanguage = languageCode;
              return _yorubaPool(catalog);
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.text('káàrọ̀'));

      expect(find.text('káàrọ̀'), findsOneWidget);
      expect(find.byKey(ToneForgeScreen.emptyKey), findsNothing);
      expect(find.text('No word is ready.'), findsNothing);
      expect(find.text('Back to Play'), findsOneWidget);
      expect(requestedLanguage, 'yo');
      expect(find.byKey(ToneForgeScreen.audioMissingKey), findsOneWidget);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'Play missing verified items show content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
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
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.emptyKey));

      expect(find.byKey(ToneForgeScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      _expectNoPolieFallbackContent();
      _expectNoAccuracyPercents();

      tester
          .widget<LingEmptyState>(find.byKey(ToneForgeScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Play does not default a missing language to yo',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var poolRequested = false;
      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              poolRequested = true;
              fail('Play must not load a tone pool without a stored language');
            },
          ),
        ),
      );
      await _pumpUntil(
        tester,
        find.byKey(ToneForgeScreen.languageMissingKey),
      );

      final ToneForgeScreen screen = tester.widget<ToneForgeScreen>(
        find.byType(ToneForgeScreen),
      );
      expect(screen.language, isEmpty);
      expect(screen.language, isNot('yo'));
      expect(find.byKey(ToneForgeScreen.languageMissingKey), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('káàrọ̀'), findsNothing);
      expect(poolRequested, isFalse);
      _expectNoHighMidLowUi();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'Play uses stored Swahili and does not show High-Mid-Low tone choices',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'swahili',
      });

      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              fail('Swahili must not load a lexical tone pool');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.errorKey));

      expect(find.byKey(ToneForgeScreen.errorKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      _expectNoHighMidLowUi();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'Play failed load clears the previous word',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });

      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async =>
                _yorubaPool(catalog),
          ),
        ),
      );
      await _pumpUntil(tester, find.text('káàrọ̀'));
      expect(find.text('káàrọ̀'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          ToneForgeScreen.play(
            catalogLoader: () async {
              throw StateError('catalog closed');
            },
          ),
        ),
      );
      await tester.pump();
      expect(find.text('káàrọ̀'), findsNothing);
      await _pumpUntil(tester, find.byKey(ToneForgeScreen.errorKey));
      expect(find.byKey(ToneForgeScreen.errorKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('káàrọ̀'), findsNothing);
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );
}
