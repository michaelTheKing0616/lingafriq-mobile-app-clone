import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/learning/adaptive_learning_service.dart';

class _DifficultyAdapter implements HttpClientAdapter {
  _DifficultyAdapter({
    required this.statusCode,
    required this.body,
    this.throwError = false,
  });

  final int statusCode;
  final Object body;
  final bool throwError;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    if (throwError) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'difficulty load failed',
      );
    }
    return ResponseBody.fromString(
      body is String ? body as String : jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _recommendationJson({
  Object? recommendedDifficulty,
  bool includeDifficulty = true,
}) {
  return <String, dynamic>{
    'type': 'exercise',
    'id': 'rec-1',
    'title': 'Stored recommendation',
    'confidence': 0.8,
    'reasoning': 'Stored reasoning',
    'focus_areas': <String>['vocabulary'],
    if (includeDifficulty) 'recommended_difficulty': recommendedDifficulty,
  };
}

void _expectUnlabeled(DifficultyLevel? difficulty) {
  expect(difficulty, isNull);
  expect(difficulty, isNot(DifficultyLevel.beginner));
}

AdaptiveLearningService _serviceFor(_DifficultyAdapter adapter) {
  final Dio dio = Dio(
    BaseOptions(
      validateStatus: (int? status) => true,
    ),
  );
  dio.httpClientAdapter = adapter;
  final ProviderContainer container = ProviderContainer(
    overrides: [
      client.overrideWithValue(dio),
    ],
  );
  addTearDown(container.dispose);
  return container.read(adaptiveLearningServiceProvider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank recommended difficulty stays unlabeled', () {
    expect(recommendedDifficultyFromStored(null), isNull);
    expect(recommendedDifficultyFromStored(''), isNull);
    expect(recommendedDifficultyFromStored('   '), isNull);
    _expectUnlabeled(recommendedDifficultyFromStored(null));
    _expectUnlabeled(recommendedDifficultyFromStored(''));
    _expectUnlabeled(recommendedDifficultyFromStored('   '));

    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(includeDifficulty: false),
      ).recommendedDifficulty,
      isNull,
    );
    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: null),
      ).recommendedDifficulty,
      isNull,
    );
    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: '   '),
      ).recommendedDifficulty,
      isNull,
    );
    _expectUnlabeled(
      LearningRecommendation.fromJson(
        _recommendationJson(includeDifficulty: false),
      ).recommendedDifficulty,
    );
  });

  test('unknown recommended difficulty stays unlabeled', () {
    expect(recommendedDifficultyFromStored('expert'), isNull);
    expect(recommendedDifficultyFromStored('A1'), isNull);
    expect(recommendedDifficultyFromStored('BEGINNER'), isNull);
    _expectUnlabeled(recommendedDifficultyFromStored('expert'));

    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: 'expert'),
      ).recommendedDifficulty,
      isNull,
    );
    _expectUnlabeled(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: 'unknown-level'),
      ).recommendedDifficulty,
    );
  });

  test('stored beginner still loads as beginner', () {
    expect(
      recommendedDifficultyFromStored('beginner'),
      DifficultyLevel.beginner,
    );
    expect(
      recommendedDifficultyFromStored('  beginner  '),
      DifficultyLevel.beginner,
    );
    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: 'beginner'),
      ).recommendedDifficulty,
      DifficultyLevel.beginner,
    );
  });

  test('stored intermediate and advanced still load', () {
    expect(
      recommendedDifficultyFromStored('intermediate'),
      DifficultyLevel.intermediate,
    );
    expect(
      recommendedDifficultyFromStored('advanced'),
      DifficultyLevel.advanced,
    );
    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: 'intermediate'),
      ).recommendedDifficulty,
      DifficultyLevel.intermediate,
    );
    expect(
      LearningRecommendation.fromJson(
        _recommendationJson(recommendedDifficulty: 'advanced'),
      ).recommendedDifficulty,
      DifficultyLevel.advanced,
    );
  });

  test('missing or unknown loaded difficulty does not become beginner', () async {
    final AdaptiveLearningService missingService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{},
        },
      ),
    );
    final DifficultyLevel? missing = await missingService.getRecommendedDifficulty(
      userId: 'learner-1',
      language: 'hausa',
    );
    _expectUnlabeled(missing);

    final AdaptiveLearningService blankService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': '   '},
        },
      ),
    );
    final DifficultyLevel? blank = await blankService.getRecommendedDifficulty(
      userId: 'learner-1',
      language: 'hausa',
    );
    _expectUnlabeled(blank);

    final AdaptiveLearningService unknownService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': 'expert'},
        },
      ),
    );
    final DifficultyLevel? unknown = await unknownService.getRecommendedDifficulty(
      userId: 'learner-1',
      language: 'hausa',
    );
    _expectUnlabeled(unknown);
  });

  test('stored beginner, intermediate, and advanced loads still succeed', () async {
    final AdaptiveLearningService beginnerService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': 'beginner'},
        },
      ),
    );
    expect(
      await beginnerService.getRecommendedDifficulty(
        userId: 'learner-1',
        language: 'hausa',
      ),
      DifficultyLevel.beginner,
    );

    final AdaptiveLearningService intermediateService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': 'intermediate'},
        },
      ),
    );
    expect(
      await intermediateService.getRecommendedDifficulty(
        userId: 'learner-1',
        language: 'hausa',
      ),
      DifficultyLevel.intermediate,
    );

    final AdaptiveLearningService advancedService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': 'advanced'},
        },
      ),
    );
    expect(
      await advancedService.getRecommendedDifficulty(
        userId: 'learner-1',
        language: 'hausa',
      ),
      DifficultyLevel.advanced,
    );
  });

  test('failed or non-200 difficulty load does not become beginner', () async {
    final AdaptiveLearningService nonOkService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 500,
        body: <String, dynamic>{
          'data': <String, dynamic>{'recommended_difficulty': 'beginner'},
        },
      ),
    );
    final DifficultyLevel? nonOk = await nonOkService.getRecommendedDifficulty(
      userId: 'learner-1',
      language: 'hausa',
    );
    _expectUnlabeled(nonOk);

    final AdaptiveLearningService failedService = _serviceFor(
      _DifficultyAdapter(
        statusCode: 200,
        body: const <String, dynamic>{},
        throwError: true,
      ),
    );
    final DifficultyLevel? failed = await failedService.getRecommendedDifficulty(
      userId: 'learner-1',
      language: 'hausa',
    );
    _expectUnlabeled(failed);
  });
}
