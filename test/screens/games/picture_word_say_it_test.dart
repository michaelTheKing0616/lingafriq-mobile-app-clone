import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/gamekit/game_scoring.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/picture_word_association_screen.dart';
import 'package:lingafriq/services/feature_flag_service.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _reply(
  List<bool?> verdicts, {
  double? confidence = 0.9,
  Map<String, dynamic> extra = const {},
}) => {
  'scorer_version': 'p6-038',
  if (confidence != null) 'confidence': confidence,
  'syllables': [
    for (final verdict in verdicts)
      {'label': 'o', 'expected_tone_label': 'M', 'correct': verdict},
  ],
  ...extra,
};

int? _points(Object? body, {int status = 200}) =>
    pictureWordSayItOutcomeFromResponse(status, body).bonusPoints;

const String _practiceCopy =
    'Practice mode. Pronunciation scoring is unavailable, so no score is shown.';

FeatureFlagService _flags({required bool isOn}) =>
    FeatureFlagService(ttl: const Duration(hours: 1))
      ..apply({gameKitRealSpeakingScorerFlagKey: isOn}, DateTime.now());

/// Uses an adapter on the pass list, so only the flag decides.
PictureWordScorerGate _gate({required bool isOn}) =>
    PictureWordScorerGate.forTesting(
      flags: _flags(isOn: isOn),
      adapterGameId: 'tone_trainer',
    );

final List<PhraseCard> _cards = [
  for (final word in ['omi', 'ile', 'igi', 'ounje'])
    PhraseCard(
      cardId: 'card_$word',
      language: 'yoruba',
      text: word,
      ascii: word,
      gloss: word,
      level: 'A1',
      tags: const [],
      imageUrl: 'assets/alphabets/a.png',
    ),
];

class _FakeGameProvider extends GameProvider {
  int turns = 0;
  int uploads = 0;

  @override
  List<PhraseCard> get availableCards => _cards;

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async => GameSession(
    sessionId: 'sess_picture_word',
    userId: userId,
    gameType: gameType.name,
    language: language,
    level: level,
    startTime: DateTime.utc(2026, 1, 1),
  );

  @override
  Future<void> completeTurn({
    required String cardId,
    required GameResult result,
    required int durationMs,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
  }) async {
    turns++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late File audio;

  setUpAll(() {
    // Sound effects use audioplayers; answer its channels as silent no-ops.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.allMessagesHandler = (channel, handler, message) async {
      if (channel.startsWith('xyz.luan/audioplayers') ||
          channel.startsWith('com.llfbandit.record')) {
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      }
      return handler?.call(message);
    };
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_pictureWordAssociation': true,
    });
    audio = File(
      '${Directory.systemTemp.path}/say_it_${DateTime.now().microsecondsSinceEpoch}.wav',
    )..writeAsBytesSync(const [0, 1, 2]);
  });

  tearDown(() => audio.deleteSync());

  test('bonus points equal the syllables the server marked correct', () {
    expect(_points(_reply([true, true])), 2);
    expect(_points(_reply([true, true, false])), 2);
    expect(_points(_reply([false, false])), 0);
    expect(_points(_reply([true, null])), 1);
    expect(_points(_reply([true], extra: {'score': 99})), 1);
  });

  test('unavailable, failed and fallback replies give no points', () {
    expect(_points(_reply([true]), status: 503), isNull);
    expect(_points(_reply([true], extra: {'retryable': true})), isNull);
    expect(_points(_reply([true], extra: {'model': 'fallback'})), isNull);
    expect(
      _points(_reply([true], extra: {'code': 'pronunciation_unavailable'})),
      isNull,
    );
    expect(_points('oops'), isNull);
  });

  test('undocumented score fields and local scores give no points', () {
    expect(_points({'score': 0.82}), isNull);
    expect(_points({'overall_score': 74}), isNull);
    expect(
      pictureWordSayItOutcomeFromScore(GameScore.correct()).bonusPoints,
      isNull,
    );
  });

  test('unsure and low-confidence replies give no points', () {
    for (final body in [
      _reply([true], confidence: gameKitSpeakingLowConfidence - 0.1),
      _reply([true], extra: {'status': 'unsure'}),
      _reply([true], extra: {'retry_requested': true}),
      _reply([null]),
    ]) {
      final outcome = pictureWordSayItOutcomeFromResponse(200, body);
      expect(outcome.bonusPoints, isNull);
      expect(outcome.isUnsure, isTrue);
    }
  });

  test('the attempt is posted to the scorer endpoint', () async {
    late String postedPath;
    late Map<String, String> fields;
    Future<PictureWordSayItOutcome> score(
      Map<String, dynamic> body, {
      String language = 'Yoruba',
    }) => scorePictureWordSayIt(
      gate: _gate(isOn: true),
      post: (path, data) async {
        postedPath = path;
        fields = Map.fromEntries(data.fields);
        return Response<dynamic>(
          requestOptions: RequestOptions(path: path),
          statusCode: 200,
          data: body,
        );
      },
      audioPath: audio.path,
      expectedText: ' omi ',
      language: language,
    );

    expect((await score(_reply([true, true]))).bonusPoints, 2);
    expect(postedPath, '/api/ai/score/utterance');
    expect(fields, {'expected_text': 'omi', 'language': 'yoruba'});
    expect(
      (await score(_reply([true], extra: {'model': 'fallback'}))).bonusPoints,
      isNull,
    );
    expect((await score(_reply([true]), language: ' ')).bonusPoints, isNull);
  });

  test('the scorer gate is closed by default and with the flag off', () {
    expect(PictureWordScorerGate().isLive, isFalse);
    expect(_gate(isOn: false).isLive, isFalse);
    expect(_gate(isOn: true).isLive, isTrue);
    expect(
      PictureWordScorerGate(flags: _flags(isOn: true)).isLive,
      gameKitRealScorerLiveForGame(
        featureFlagOn: true,
        gameId: kPictureWordGameId,
        isSpeakingGame: true,
      ),
    );
  });

  test('a closed gate uploads nothing and gives no points', () async {
    var uploads = 0;
    for (final gate in [null, PictureWordScorerGate(), _gate(isOn: false)]) {
      final outcome = await scorePictureWordSayIt(
        gate: gate,
        post: (path, data) async {
          uploads++;
          return Response<dynamic>(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: _reply([true, true]),
          );
        },
        audioPath: audio.path,
        expectedText: 'omi',
        language: 'Yoruba',
      );
      expect(outcome.bonusPoints, isNull);
    }
    expect(uploads, 0);
  });

  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(finder, findsOneWidget);
  }

  Future<_FakeGameProvider> playToSayIt(
    WidgetTester tester, {
    required int status,
    required Map<String, dynamic> body,
    PictureWordScorerGate? gate,
    bool useDefaultGate = false,
    PictureWordSayItScorer? scorer,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final games = _FakeGameProvider();
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/api/ai/score/utterance') games.uploads++;
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: status,
                data: body,
              ),
            );
          },
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          client.overrideWithValue(dio),
          gameProvider.overrideWith(() => games),
          lazyGameLoaderProvider.overrideWith(
            (ref) => LazyGameLoader(
              ref,
              prefetchCards: (GameType _, {required String language}) async {},
            ),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PictureWordGame(
              language: 'yoruba',
              sayItScorerGate: useDefaultGate
                  ? null
                  : gate ?? _gate(isOn: true),
              sayItScorer: scorer,
              sayItRecordStart: () async => audio.path,
              sayItRecordStop: () async => audio.path,
            ),
          ),
        ),
      ),
    );
    await pumpUntil(tester, find.byKey(PictureWordGame.checkKey));
    await tester.pump(const Duration(milliseconds: 400));
    final dialog = find.byType(AlertDialog);
    if (dialog.evaluate().isNotEmpty) {
      Navigator.of(tester.element(dialog)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.tap(find.byKey(const ValueKey<String>('card_omi-0')));
    await tester.pump();
    await tester.tap(find.byKey(PictureWordGame.checkKey));
    await pumpUntil(tester, find.byKey(PictureWordGame.sayItRecordKey));
    await tester.tap(find.byKey(PictureWordGame.sayItRecordKey));
    await tester.pump();
    await tester.tap(find.byKey(PictureWordGame.sayItRecordKey));
    await tester.pump();
    return games;
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('verified speech shows bonus points once per word', (
    tester,
  ) async {
    final games = await playToSayIt(
      tester,
      status: 200,
      body: _reply([true, true]),
    );
    await pumpUntil(tester, find.byKey(PictureWordGame.sayItBonusKey));
    expect(find.text('Bonus points earned: 2'), findsOneWidget);
    expect(find.text('Bonus points so far: 2'), findsOneWidget);
    expect(find.byKey(PictureWordGame.sayItRecordKey), findsNothing);
    expect(games.turns, 1);
    expect(games.uploads, 1);

    await tester.tap(find.byKey(PictureWordGame.sayItNextKey));
    await tester.pump();
    expect(find.byKey(PictureWordGame.sayItBonusKey), findsNothing);
    expect(find.text('Bonus points so far: 2'), findsOneWidget);
    await unmount(tester);
  });

  void expectPracticeOnly(WidgetTester tester) {
    expect(
      tester.widget<Text>(find.byKey(PictureWordGame.practiceModeKey)).data,
      _practiceCopy,
    );
    expect(
      tester.widget<Text>(find.byKey(PictureWordGame.sayItPracticeKey)).data,
      _practiceCopy,
    );
    expect(find.byKey(PictureWordGame.sayItBannerKey), findsNothing);
    expect(find.byKey(PictureWordGame.sayItBonusKey), findsNothing);
    expect(find.textContaining('onus points'), findsNothing);
  }

  testWidgets('with the scorer flag off a valid reply shows no points', (
    tester,
  ) async {
    final games = await playToSayIt(
      tester,
      status: 200,
      body: _reply([true, true]),
      gate: _gate(isOn: false),
    );
    await pumpUntil(tester, find.byKey(PictureWordGame.sayItPracticeKey));
    expectPracticeOnly(tester);
    expect(games.uploads, 0);
    await unmount(tester);
  });

  testWidgets('the default gate keeps the game in practice mode', (
    tester,
  ) async {
    var scored = 0;
    await playToSayIt(
      tester,
      status: 200,
      body: _reply([true, true]),
      useDefaultGate: true,
      scorer: (_, _, _) async {
        scored++;
        return const PictureWordSayItOutcome.verified(2);
      },
    );
    await pumpUntil(tester, find.byKey(PictureWordGame.sayItPracticeKey));
    expectPracticeOnly(tester);
    expect(scored, 0);
    await unmount(tester);
  });

  testWidgets('an unavailable scorer shows practice mode with no number', (
    tester,
  ) async {
    final games = await playToSayIt(tester, status: 503, body: {});
    final practice = find.byKey(PictureWordGame.sayItPracticeKey);
    await pumpUntil(tester, practice);
    expect(tester.widget<Text>(practice).data, isNot(matches(RegExp(r'\d'))));
    expect(find.byKey(PictureWordGame.sayItBonusKey), findsNothing);
    expect(find.byKey(PictureWordGame.sayItRecordKey), findsOneWidget);
    expect(games.turns, 1);
    await unmount(tester);
  });
}
