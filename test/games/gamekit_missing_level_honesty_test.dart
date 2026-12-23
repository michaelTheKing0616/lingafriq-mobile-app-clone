import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/batch_game_factory.dart';
import 'package:lingafriq/games/gamekit/game_animation_bridge.dart';
import 'package:lingafriq/games/gamekit/game_engine.dart';
import 'package:lingafriq/games/gamekit/game_engine_service.dart';
import 'package:lingafriq/games/gamekit/game_migration_helper.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/games/gamekit/game_turn_context.dart';
import 'package:lingafriq/games/gamekit/generic_game_template.dart';
import 'package:lingafriq/services/polie_game_client.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final String path = options.path;
    if (path.contains('evaluate-game-turn')) {
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{
          'correct': true,
          'accuracy': 1.0,
          'feedback': 'stored',
          'animation_event': 'encouraging',
          'difficulty_adjustment': 'maintain',
          'learning_signal': <String, dynamic>{},
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{
        'content_id': 'c1',
        'game_id': 'market_haggle',
        'language': 'yo',
        'text': 'stored content',
        'difficulty_score': 0.4,
        'scoring_rules': <String, dynamic>{},
        'animation_cues': <String, dynamic>{},
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A2'));
  expect(level, isNot('A1'));
  expect(level, isNot('A0'));
  expect(level, isNot('beginner'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('English'));
  expect(level, isNot('Unknown'));
}

Map<String, dynamic> _requestBody(RequestOptions options) {
  final Object? data = options.data;
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is String) {
    return Map<String, dynamic>.from(jsonDecode(data) as Map);
  }
  fail('expected a JSON request body, got ${data.runtimeType}');
}

void _expectRequestOmitsDifficulty(Map<String, dynamic> body) {
  expect(body.containsKey('difficulty'), isFalse);
}

GameSession _session({String? level}) {
  return GameSession(
    sessionId: 's1',
    userId: 'u1',
    gameId: 'market_haggle',
    language: 'yo',
    level: level,
    startTime: DateTime(2026, 1, 1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;
  late PolieGameClient polieClient;
  late GameEngine engine;

  setUp(() {
    adapter = _RecordingAdapter();
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.test/',
        validateStatus: (int? status) => true,
      ),
    );
    dio.httpClientAdapter = adapter;
    polieClient = PolieGameClient(dio: dio, baseUrl: 'https://example.test');
    engine = GameEngine.defaultEngine(GameAnimationBridge());
  });

  test('missing, null, or blank stored GameKit level stays unlabeled', () {
    _expectUnlabeled(storedGameKitLevel(null));
    _expectUnlabeled(storedGameKitLevel(''));
    _expectUnlabeled(storedGameKitLevel('   '));
    expect(storedGameKitLevel('A2'), 'A2');
    expect(storedGameKitLevel('B1'), 'B1');
  });

  test('polieRequestDifficulty omits missing, null, or blank difficulty', () {
    expect(polieRequestDifficulty(null), isNull);
    expect(polieRequestDifficulty(''), isNull);
    expect(polieRequestDifficulty('   '), isNull);
    expect(polieRequestDifficulty('A2'), 'A2');
    expect(polieRequestDifficulty(' B1 '), 'B1');
  });

  test('missing, null, or blank level does not become A2 on a GameKit session', () {
    for (final String? missing in <String?>[null, '', '   ']) {
      final GameSession migrated = GameMigrationHelper.createGameSession(
        sessionId: 's1',
        userId: 'u1',
        gameId: 'market_haggle',
        language: 'yo',
        level: missing,
        startTime: DateTime(2026, 1, 1),
      );
      _expectUnlabeled(migrated.level);

      final GameEngineService service = GameEngineService(
        polieClient: polieClient,
        animationBridge: GameAnimationBridge(),
      );
      final GameSession created = service.createGameKitSession(
        sessionId: 's1',
        userId: 'u1',
        gameId: 'market_haggle',
        language: 'yo',
        level: missing,
        startTime: DateTime(2026, 1, 1),
      );
      _expectUnlabeled(created.level);
    }
  });

  test('stored A2 or B1 still loads on a GameKit session', () {
    for (final String stored in <String>['A2', 'B1']) {
      final GameSession migrated = GameMigrationHelper.createGameSession(
        sessionId: 's1',
        userId: 'u1',
        gameId: 'market_haggle',
        language: 'yo',
        level: stored,
        startTime: DateTime(2026, 1, 1),
      );
      expect(migrated.level, stored);

      final GameEngineService service = GameEngineService(
        polieClient: polieClient,
        animationBridge: GameAnimationBridge(),
      );
      final GameSession created = service.createGameKitSession(
        sessionId: 's1',
        userId: 'u1',
        gameId: 'market_haggle',
        language: 'yo',
        level: stored,
        startTime: DateTime(2026, 1, 1),
      );
      expect(created.level, stored);
    }
  });

  test('content request with no stored level does not send difficulty A2', () async {
    final GenericGame game = GenericGame(
      engine: engine,
      polieClient: polieClient,
      gameId: 'market_haggle',
      displayName: 'Market Haggle',
    );

    for (final String? missing in <String?>[null, '', '   ']) {
      adapter.requests.clear();
      await game.loadContent(_session(level: missing));
      expect(adapter.requests, isNotEmpty);
      _expectRequestOmitsDifficulty(_requestBody(adapter.requests.single));
    }
  });

  test('stored A2 or B1 still reaches the content request', () async {
    final GenericGame game = GenericGame(
      engine: engine,
      polieClient: polieClient,
      gameId: 'market_haggle',
      displayName: 'Market Haggle',
    );

    for (final String stored in <String>['A2', 'B1']) {
      adapter.requests.clear();
      await game.loadContent(_session(level: stored));
      expect(adapter.requests, isNotEmpty);
      expect(_requestBody(adapter.requests.single)['difficulty'], stored);
    }
  });

  test('evaluation with no stored level does not send difficulty A2', () async {
    final GenericGameScoringEngine genericScoring = GenericGameScoringEngine(
      polieClient: polieClient,
      gameId: 'market_haggle',
    );
    final scoring = BatchGameFactory.createPolieScoringEngine(
      polieClient: polieClient,
      gameId: 'market_haggle',
    );

    for (final String? missing in <String?>[null, '', '   ']) {
      adapter.requests.clear();
      await genericScoring.score(
        GameTurnContext(
          content: GenericGameContent(contentId: 'c1', text: 'prompt'),
          input: GenericGameInput(selectedAnswer: 'answer'),
          session: _session(level: missing),
        ),
      );
      expect(adapter.requests, isNotEmpty);
      _expectRequestOmitsDifficulty(_requestBody(adapter.requests.last));

      adapter.requests.clear();
      await scoring.score(
        GameTurnContext(
          content: <String, dynamic>{'contentId': 'c1'},
          input: <String, dynamic>{'selected_answer': 'answer'},
          session: _session(level: missing),
        ),
      );
      expect(adapter.requests, isNotEmpty);
      _expectRequestOmitsDifficulty(_requestBody(adapter.requests.last));
    }
  });

  test('stored A2 or B1 still reaches the evaluation request', () async {
    final GenericGameScoringEngine genericScoring = GenericGameScoringEngine(
      polieClient: polieClient,
      gameId: 'market_haggle',
    );
    final scoring = BatchGameFactory.createPolieScoringEngine(
      polieClient: polieClient,
      gameId: 'market_haggle',
    );

    for (final String stored in <String>['A2', 'B1']) {
      adapter.requests.clear();
      await genericScoring.score(
        GameTurnContext(
          content: GenericGameContent(contentId: 'c1', text: 'prompt'),
          input: GenericGameInput(selectedAnswer: 'answer'),
          session: _session(level: stored),
        ),
      );
      expect(_requestBody(adapter.requests.single)['difficulty'], stored);

      adapter.requests.clear();
      await scoring.score(
        GameTurnContext(
          content: <String, dynamic>{'contentId': 'c1'},
          input: <String, dynamic>{'selected_answer': 'answer'},
          session: _session(level: stored),
        ),
      );
      expect(_requestBody(adapter.requests.single)['difficulty'], stored);
    }
  });
}
