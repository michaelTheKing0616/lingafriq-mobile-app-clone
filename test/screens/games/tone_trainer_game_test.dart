import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_models.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/learning/pronunciation/tone_models.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/tone_trainer_game.dart';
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
      sessionId: 'sess_tone_trainer_test',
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
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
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

ToneGamePoolBuildResult _igboPool(ToneModelsCatalog catalog) {
  final inventory = resolveToneModel(catalog, 'ig');
  return ToneGamePoolBuildResult(
    lexemes: const [
      ToneGameLexeme(
        lexemeId: 'ig.lex.aku',
        language: 'ig',
        toneMarkedForm: 'ákụ́',
        tonePattern: ['H'],
        syllables: ['a'],
        englishGloss: 'wealth',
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

void _expectNoYorubaMinimalPairs() {
  expect(find.text('ọkọ́'), findsNothing);
  expect(find.text('ọkọ'), findsNothing);
  expect(find.text('ọ̀kọ̀'), findsNothing);
  expect(find.text('husband'), findsNothing);
  expect(find.text('vehicle'), findsNothing);
  expect(find.text('hoe'), findsNothing);
  expect(find.text('Minimal Pairs'), findsNothing);
}

void _expectNoHighMidLowUi() {
  expect(find.text('High'), findsNothing);
  expect(find.text('Mid'), findsNothing);
  expect(find.text('Low'), findsNothing);
  expect(find.textContaining('(High)'), findsNothing);
  expect(find.textContaining('(Mid)'), findsNothing);
  expect(find.textContaining('(Low)'), findsNothing);
  expect(find.byKey(ToneTrainerGame.lexicalToneUiKey), findsNothing);
}

void _expectNoFabricatedScore() {
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining(' pts'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_toneTrainer': true,
    });
  });

  test('default asset load reads bundled models.json', () async {
    final catalog = await loadToneModelsCatalogFromAsset();
    expect(catalog.entries.containsKey('yo'), isTrue);
    expect(catalog.entries.containsKey('ig'), isTrue);
    expect(catalog.entries.containsKey('ha'), isTrue);
    expect(catalog.entries.containsKey('sw'), isTrue);
    expect(isToneTrainerAvailable(catalog, 'yo'), isTrue);
    expect(isToneTrainerAvailable(catalog, 'sw'), isFalse);
  });

  test('Play slugs map to tone-model codes in models.json', () {
    expect(toneTrainerModelCodeForPlayLanguage('yoruba'), 'yo');
    expect(toneTrainerModelCodeForPlayLanguage('Yoruba'), 'yo');
    expect(toneTrainerModelCodeForPlayLanguage('igbo'), 'ig');
    expect(toneTrainerModelCodeForPlayLanguage('hausa'), 'ha');
    expect(toneTrainerModelCodeForPlayLanguage('swahili'), 'sw');
    expect(toneTrainerModelCodeForPlayLanguage('yo'), 'yo');
    expect(toneTrainerModelCodeForPlayLanguage('sw'), 'sw');
    expect(toneTrainerModelCodeForPlayLanguage('twi'), 'twi');
    expect(toneTrainerModelCodeForPlayLanguage('twi'), isNot('yo'));
  });

  testWidgets(
    'Play slug yoruba loads the yo tone-model pool',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? requestedCode;
      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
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
      await _pumpUntil(tester, find.byKey(ToneTrainerGame.emptyKey));

      expect(requestedCode, 'yo');
      expect(find.byKey(ToneTrainerGame.emptyKey), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Swahili Play slug does not show High-Mid-Low lexical tone UI',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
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
      await _pumpUntil(tester, find.byKey(ToneTrainerGame.unavailableKey));

      expect(find.byKey(ToneTrainerGame.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHighMidLowUi();
      _expectNoYorubaMinimalPairs();
      _expectNoFabricatedScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'opening Tone Trainer without an injected catalog loads bundled models.json',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? requestedCode;
      var sawYoInventory = false;
      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
            language: 'yoruba',
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              requestedCode = languageCode;
              sawYoInventory = isToneTrainerAvailable(catalog, 'yo');
              return _emptyPool();
            },
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await _pumpUntilAny(tester, [
        find.byKey(ToneTrainerGame.emptyKey),
        find.byKey(ToneTrainerGame.unavailableKey),
      ]);

      expect(
        find.byKey(ToneTrainerGame.unavailableKey),
        findsNothing,
        reason: 'Live Tone Trainer must load bundled models.json',
      );
      expect(requestedCode, 'yo');
      expect(sawYoInventory, isTrue);
      expect(find.byKey(ToneTrainerGame.emptyKey), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Swahili without an injected catalog still shows no High-Mid-Low UI',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
            language: 'swahili',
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
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await _pumpUntilAny(tester, [
        find.byKey(ToneTrainerGame.unavailableKey),
        find.byKey(ToneTrainerGame.emptyKey),
        find.byKey(ToneTrainerGame.lexicalToneUiKey),
      ]);

      expect(find.byKey(ToneTrainerGame.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHighMidLowUi();
      _expectNoYorubaMinimalPairs();
      _expectNoFabricatedScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'Igbo does not show Yoruba minimal pairs',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
            language: 'igbo',
            catalogLoader: () async => _catalog(),
            poolLoader: ({
              required catalog,
              required languageCode,
              required fetchLimit,
            }) async {
              expect(languageCode, 'ig');
              return _igboPool(catalog);
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.text('ákụ́'));

      expect(find.text('ákụ́'), findsOneWidget);
      expect(find.text('High'), findsWidgets);
      expect(find.text('Low'), findsWidgets);
      expect(find.text('Mid'), findsNothing);
      _expectNoYorubaMinimalPairs();
      _expectNoFabricatedScore();
      expect(find.byKey(ToneTrainerGame.audioMissingKey), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing verified words show empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ToneTrainerGame(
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
      await _pumpUntil(tester, find.byKey(ToneTrainerGame.emptyKey));

      expect(find.byKey(ToneTrainerGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoYorubaMinimalPairs();
      _expectNoHighMidLowUi();
      _expectNoFabricatedScore();

      final retryButton = tester.widget<LingButton>(
        find.ancestor(
          of: find.text('Retry'),
          matching: find.byType(LingButton),
        ),
      );
      expect(retryButton.onPressed, isNotNull);
      retryButton.onPressed!();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ToneTrainerGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(ToneTrainerGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await _unmount(tester);
    },
  );
}
