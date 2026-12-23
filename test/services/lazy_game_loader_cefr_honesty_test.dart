import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CardsAdapter implements HttpClientAdapter {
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
    return ResponseBody.fromString(
      '[]',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void _expectUnlabeledDifficulty(Map<String, dynamic> query) {
  expect(query.containsKey('difficulty'), isFalse);
  expect(query.values, isNot(contains('A1')));
  expect(query.values, isNot(contains('beginner')));
  expect(query.values, isNot(contains('Beginner')));
  expect(query.values, isNot(contains('Yoruba')));
  expect(query.values, isNot(contains('English')));
  expect(query.values, isNot(contains('Unknown')));
}

final _refProvider = Provider<Ref>((ref) => ref);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _CardsAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _CardsAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('missing, null, or blank prefetch level omits difficulty A1', () {
    for (final String? missing in <String?>[null, '', '   ']) {
      final query = LazyGameLoader.buildCardsPrefetchQuery(
        language: 'hausa',
        gameId: 'wordMatchAudio',
        level: missing,
      );
      _expectUnlabeledDifficulty(query);
      expect(query['language'], 'hausa');
      expect(query['game_id'], 'wordMatchAudio');
    }
  });

  test('stored A1 or B1 is still sent as prefetch difficulty', () {
    expect(
      LazyGameLoader.buildCardsPrefetchQuery(
        language: 'hausa',
        gameId: 'wordMatchAudio',
        level: 'A1',
      )['difficulty'],
      'A1',
    );
    expect(
      LazyGameLoader.buildCardsPrefetchQuery(
        language: 'hausa',
        gameId: 'wordMatchAudio',
        level: 'B1',
      )['difficulty'],
      'B1',
    );
  });

  test('GET /api/games/cards omits difficulty when no level is stored', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final loader = LazyGameLoader(container.read(_refProvider));

    final result = await loader.loadGameOnDemand(
      GameType.wordMatchAudio,
      language: 'hausa',
    );
    expect(result.success, isTrue);
    expect(adapter.requests, isNotEmpty);

    final cardsRequests = adapter.requests
        .where((request) => request.uri.path.contains('/api/games/cards'))
        .toList();
    expect(cardsRequests, isNotEmpty);
    for (final request in cardsRequests) {
      expect(request.uri.queryParameters.containsKey('difficulty'), isFalse);
      expect(request.uri.queryParameters.values, isNot(contains('A1')));
      expect(request.uri.queryParameters['language'], 'hausa');
    }
  });

  test('GET /api/games/cards sends a stored A1 or B1 difficulty', () async {
    Future<void> expectStored(String stored) async {
      adapter.requests.clear();
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final loader = LazyGameLoader(container.read(_refProvider));

      final result = await loader.loadGameOnDemand(
        GameType.wordMatchAudio,
        language: 'hausa',
        level: stored,
      );
      expect(result.success, isTrue);

      final cardsRequests = adapter.requests
          .where((request) => request.uri.path.contains('/api/games/cards'))
          .toList();
      expect(cardsRequests, isNotEmpty);
      expect(
        cardsRequests.every(
          (request) => request.uri.queryParameters['difficulty'] == stored,
        ),
        isTrue,
      );
    }

    await expectStored('A1');
    await expectStored('B1');
  });

  test('lazy game loader source no longer invents A1 difficulty', () {
    final source = File('lib/services/lazy_game_loader.dart').readAsStringSync();
    expect(source.contains("'difficulty': 'A1'"), isFalse);
    expect(source.contains('buildCardsPrefetchQuery'), isTrue);
  });
}
