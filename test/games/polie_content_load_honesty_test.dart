import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_animation_bridge.dart';
import 'package:lingafriq/games/gamekit/game_engine.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/games/gamekit/generic_game_template.dart';
import 'package:lingafriq/services/polie_game_client.dart';

class _FailingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    return ResponseBody.fromString('{"error":"unavailable"}', 503);
  }

  @override
  void close({bool force = false}) {}
}

class _StoredContentAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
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

PolieGameClient _client(HttpClientAdapter adapter) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test/',
      validateStatus: (int? status) => true,
    ),
  );
  dio.httpClientAdapter = adapter;
  return PolieGameClient(dio: dio, baseUrl: 'https://example.test');
}

GameSession _session() {
  return GameSession(
    sessionId: 's1',
    userId: 'u1',
    gameId: 'market_haggle',
    language: 'yo',
    startTime: DateTime(2026, 1, 1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PolieGameContent.fromJson keeps missing difficulty_score unlabeled', () {
    final PolieGameContent content = PolieGameContent.fromJson(<String, dynamic>{
      'content_id': 'c1',
      'game_id': 'g1',
      'language': 'yo',
      'text': 'stored',
    });
    expect(content.difficultyScore, isNull);
    expect(content.text, 'stored');
  });

  test('PolieGameContent.fromJson keeps stored difficulty_score', () {
    final PolieGameContent content = PolieGameContent.fromJson(<String, dynamic>{
      'content_id': 'c1',
      'text': 'stored',
      'difficulty_score': 0.4,
    });
    expect(content.difficultyScore, 0.4);
  });

  test('generateContent throws on failed load instead of inventing content', () {
    final PolieGameClient client = _client(_FailingAdapter());
    expect(
      () => client.generateContent(
        gameId: 'market_haggle',
        language: 'yo',
        userId: 'u1',
        sessionId: 's1',
      ),
      throwsA(isA<GameEvaluationException>()),
    );
  });

  test('generateContent returns stored text on success', () async {
    final PolieGameClient client = _client(_StoredContentAdapter());
    final PolieGameContent content = await client.generateContent(
      gameId: 'market_haggle',
      language: 'yo',
      userId: 'u1',
      sessionId: 's1',
    );
    expect(content.text, 'stored content');
    expect(content.text, isNot('Loading content...'));
    expect(content.difficultyScore, 0.4);
  });

  test('GenericGame.loadContent does not invent Loading content on failure', () {
    final GenericGame game = GenericGame(
      engine: GameEngine.defaultEngine(GameAnimationBridge()),
      polieClient: _client(_FailingAdapter()),
      gameId: 'market_haggle',
      displayName: 'Market Haggle',
    );

    expect(
      () => game.loadContent(_session()),
      throwsA(isA<GameEvaluationException>()),
    );
  });

  test('GenericGame.loadContent returns stored content on success', () async {
    final GenericGame game = GenericGame(
      engine: GameEngine.defaultEngine(GameAnimationBridge()),
      polieClient: _client(_StoredContentAdapter()),
      gameId: 'market_haggle',
      displayName: 'Market Haggle',
    );

    final GenericGameContent content = await game.loadContent(_session());
    expect(content.text, 'stored content');
    expect(content.text, isNot('Loading content...'));
    expect(content.contentId, 'c1');
  });
}