import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/echo_karaoke/echo_karaoke_screen.dart';
import 'package:lingafriq/games/echo_karaoke/song_catalog.dart';
import 'package:lingafriq/games/proverb_unlocker/proverb_unlocker_catalog.dart';
import 'package:lingafriq/games/proverb_unlocker/proverb_unlocker_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/screens/games/conversation_relay_screen.dart';
import 'package:lingafriq/screens/games/pronunciation_duel_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _card = PhraseCard(
  cardId: 'yo_verified',
  language: 'Yoruba',
  text: 'E ku aaro',
  ascii: 'E ku aaro',
  gloss: 'Good morning',
  level: 'A1',
  tags: ['greeting'],
);

class _RecordingGameProvider extends GameProvider {
  GameSession? active;
  int starts = 0;
  final List<GameSession> ended = [];

  @override
  GameSession? get currentSession => active;

  @override
  List<PhraseCard> get availableCards => [_card];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    starts++;
    active = GameSession(
      sessionId: 'progress_${gameType.name}_$starts',
      userId: 'learner',
      gameType: gameType.name,
      language: language,
      level: level,
      startTime: DateTime.now(),
    );
    return active!;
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
    final current = active;
    if (current == null) return;
    active = current.copyWith(
      turns: [
        ...current.turns,
        GameTurn(
          cardId: cardId,
          result: result,
          durationMs: durationMs,
          confidence: confidence,
          feedback: feedback,
          userAction: userAction,
        ),
      ],
    );
  }

  @override
  Future<GameSession> endGame() async {
    final current = active;
    if (current == null) throw StateError('No active session');
    final done = current.copyWith(endTime: DateTime.now());
    ended.add(done);
    active = null;
    return done;
  }
}

class _ScorerAdapter implements HttpClientAdapter {
  bool unsure = false;
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path != '/api/ai/score/utterance') {
      return ResponseBody.fromString(
        '{}',
        404,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    requests++;
    return ResponseBody.fromString(
      jsonEncode({
        'status': unsure ? 'unsure' : 'scored',
        'syllables': [
          {
            'label': 'E',
            'expected_tone_label': 'L',
            'correct': true,
            'native_contour': [0.5, 0.5],
            'learner_contour': [0.5, 0.5],
          },
        ],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late File audio;
  late _RecordingGameProvider games;
  late _ScorerAdapter scorer;

  setUpAll(() {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.allMessagesHandler = (channel, handler, message) async {
      if (channel.startsWith('xyz.luan/audioplayers') ||
          channel.startsWith('com.llfbandit.record')) {
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      }
      return handler?.call(message);
    };
  });
  tearDownAll(() {
    TestDefaultBinaryMessengerBinding
            .instance
            .defaultBinaryMessenger
            .allMessagesHandler =
        null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_conversationRelay': true,
      'game_tutorial_v1_pronunciationDuel': true,
      'game_tutorial_v1_pronunciationKaraoke': true,
      'game_tutorial_v1_proverbUnlocker': true,
    });
    dir = Directory.systemTemp.createTempSync('four_games_progress');
    audio = File('${dir.path}/take.wav')..writeAsBytesSync([0, 1, 2, 3]);
    games = _RecordingGameProvider();
    scorer = _ScorerAdapter();
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> open(WidgetTester tester, Widget game) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio()..httpClientAdapter = scorer;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameProvider.overrideWith(() => games),
          client.overrideWith((ref) => dio),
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
            home: game,
          ),
        ),
      ),
    );
    await settle(tester);
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await settle(tester, 3);
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(ConversationRelayGame.inputKey), text);
    await tester.pump();
    final button = tester.widget<IconButton>(
      find.byKey(ConversationRelayGame.sendKey),
    );
    button.onPressed!();
    // Simulate a second callback before the UI disables the button.
    button.onPressed!();
    await settle(tester);
  }

  testWidgets('Conversation Relay records verified turns once and finishes', (
    tester,
  ) async {
    var fail = true;
    await open(
      tester,
      ConversationRelayGame(
        language: 'yoruba',
        reviewedItemsResolver: (_) async => const [
          ConversationRelayReviewedItem(id: 'relay1', prompt: 'First prompt'),
          ConversationRelayReviewedItem(id: 'relay2', prompt: 'Second prompt'),
        ],
        turnChecker:
            ({
              required String language,
              required ConversationRelayReviewedItem item,
              required String userTurn,
            }) async {
              if (fail) return const ConversationRelayCheckResult.unavailable();
              return const ConversationRelayCheckResult.verified(
                'Partner reply',
              );
            },
      ),
    );

    await send(tester, 'Try again');
    expect(games.active!.turns, isEmpty);
    expect(games.ended, isEmpty);
    expect(
      tester
          .widget<TextField>(find.byKey(ConversationRelayGame.inputKey))
          .controller!
          .text,
      'Try again',
    );

    fail = false;
    await send(tester, 'First answer');
    expect(games.active!.turns, hasLength(1));
    expect(games.ended, isEmpty);

    final state = tester.state<BaseGameScreenState<ConversationRelayGame>>(
      find.byType(ConversationRelayGame),
    );
    await send(tester, 'Second answer');

    expect(games.ended, hasLength(1));
    final done = games.ended.single;
    expect(done.gameType, GameType.conversationRelay.name);
    expect(done.turns.map((t) => t.cardId), ['relay1', 'relay2']);
    expect(done.turns.every((t) => t.result == GameResult.correct), isTrue);
    expect(done.turns.map((t) => t.userAction), [
      'First answer',
      'Second answer',
    ]);
    if (state.mounted) await state.finishGame();
    expect(games.ended, hasLength(1));
    await close(tester);
  });

  testWidgets(
    'Proverb Unlocker records answers and ends after its last proverb',
    (tester) async {
      await open(
        tester,
        ProverbUnlockerScreen(
          language: 'Yoruba',
          reviewedItemsResolver: (_) async => const [
            ProverbUnlockerReviewedItem(
              id: 'p1',
              proverb: 'First proverb',
              translation: 'First translation',
              meaning: 'Unity',
              choices: ['Unity', 'Travel'],
              correctAnswer: 'Unity',
            ),
            ProverbUnlockerReviewedItem(
              id: 'p2',
              proverb: 'Second proverb',
              translation: 'Second translation',
              meaning: 'Patience',
              choices: ['Patience', 'Food'],
              correctAnswer: 'Patience',
            ),
          ],
        ),
      );

      await tester.tap(find.text('Unity'));
      await settle(tester, 3);
      expect(games.ended, isEmpty);
      await tester.tap(find.byKey(ProverbUnlockerScreen.nextKey));
      await settle(tester, 3);

      expect(find.text('Second proverb'), findsOneWidget);
      await tester.tap(find.text('Food'));
      await settle(tester, 3);
      final next = tester.widget<FilledButton>(
        find.byKey(ProverbUnlockerScreen.nextKey),
      );
      next.onPressed!();
      next.onPressed!();
      await settle(tester);

      expect(games.ended, hasLength(1));
      final done = games.ended.single;
      expect(done.gameType, GameType.proverbUnlocker.name);
      expect(done.turns.map((t) => t.cardId), ['p1', 'p2']);
      expect(done.turns.map((t) => t.result), [
        GameResult.correct,
        GameResult.incorrect,
      ]);
      await close(tester);
    },
  );

  Future<void> recordDuel(WidgetTester tester) async {
    final mic = find.byWidgetPredicate(
      (w) =>
          w is Icon && w.icon == Icons.mic_rounded && w.color == Colors.white,
    );
    await tester.ensureVisible(mic);
    await tester.tap(mic);
    await settle(tester, 3);
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settle(tester);
  }

  FilledButton buttonWithText(WidgetTester tester, String text) {
    return tester.widget<FilledButton>(
      find
          .ancestor(
            of: find.text(text),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          )
          .first,
    );
  }

  testWidgets('Pronunciation Duel records one verified result per word', (
    tester,
  ) async {
    await open(
      tester,
      PronunciationDuelGame(
        language: 'Yoruba',
        loadedCardsResolver: () => [
          _card,
          PhraseCard(
            cardId: 'yo_second',
            language: 'Yoruba',
            text: 'O se',
            ascii: 'O se',
            gloss: 'Thank you',
            level: 'A1',
            tags: ['greeting'],
          ),
        ],
        recordingForTesting: () async => audio.path,
      ),
    );

    await recordDuel(tester);
    await recordDuel(tester);
    expect(games.active!.turns, isEmpty);

    final next = buttonWithText(tester, 'Next Word');
    next.onPressed!();
    next.onPressed!();
    await settle(tester, 3);
    expect(find.text('O se'), findsWidgets);

    scorer.unsure = true;
    await recordDuel(tester);

    final state = tester.state<BaseGameScreenState<PronunciationDuelGame>>(
      find.byType(PronunciationDuelGame),
    );
    state.finishGame();
    final second = state.finishGame();
    await settle(tester);
    // finishGame waits for the results route; the session ends before that.
    await second;

    expect(games.ended, hasLength(1));
    final done = games.ended.single;
    expect(done.gameType, GameType.pronunciationDuel.name);
    expect(done.turns, hasLength(1));
    expect(done.turns.single.cardId, 'yo_verified');
    expect(done.turns.single.result, GameResult.correct);
    await close(tester);
  });

  final piece = const EchoKaraokePiece(
    id: 'yo.echo.test',
    languageCode: 'yo',
    lyrics: 'E ku',
    translationEn: 'Greeting',
    tonePattern: ['L', 'M'],
    licence: EchoSongLicence(
      kind: EchoSongLicenceKind.publicDomain,
      licenceId: 'test',
      citation: 'test',
    ),
  );

  Future<void> sing(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Hold to sing')),
    );
    await tester.pump();
    await gesture.up();
    await settle(tester, 20);
  }

  testWidgets('Karaoke records a completed phrase once per round', (
    tester,
  ) async {
    scorer.unsure = true;
    await open(
      tester,
      EchoKaraokeScreen(
        language: 'Yoruba',
        initialPhase: EchoKaraokePhase.playing,
        previewPiece: piece,
        recordingForTesting: () async => audio.path,
      ),
    );

    await sing(tester);
    expect(games.ended, isEmpty);

    scorer.unsure = false;
    await sing(tester);
    expect(games.ended, hasLength(1));
    final done = games.ended.single;
    expect(done.gameType, GameType.pronunciationKaraoke.name);
    expect(done.turns, hasLength(1));
    expect(done.turns.single.cardId, 'yo.echo.test');
    expect(done.turns.single.result, GameResult.correct);
    expect(find.text('Phrase complete'), findsOneWidget);

    await settle(tester, 3);
    expect(games.ended, hasLength(1));

    await tester.tap(find.byKey(const ValueKey<String>('echo-karaoke-next')));
    await settle(tester, 3);
    await sing(tester);
    expect(games.ended, hasLength(2));
    expect(games.starts, 2);
    await close(tester);
  });
}
