import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/advanced/smart_recommendations.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecommendationsAdapter implements HttpClientAdapter {
  _RecommendationsAdapter(this.payloads);

  final Map<String, List<Map<String, dynamic>>> payloads;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }

    final String path = '${options.path} ${options.uri.path}';
    final List<Map<String, dynamic>> data;
    if (path.contains('/lessons') || path.contains('lessons')) {
      data = payloads['lessons'] ?? const <Map<String, dynamic>>[];
    } else if (path.contains('games')) {
      data = payloads['games'] ?? const <Map<String, dynamic>>[];
    } else if (path.contains('culture-magazine/articles')) {
      data = payloads['articles'] ?? const <Map<String, dynamic>>[];
    } else if (path.contains('/stories') || path.contains('stories')) {
      data = payloads['stories'] ?? const <Map<String, dynamic>>[];
    } else if (path.contains('/quizzes') || path.contains('quizzes')) {
      data = payloads['quizzes'] ?? const <Map<String, dynamic>>[];
    } else {
      data = const <Map<String, dynamic>>[];
    }

    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{'data': data}),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void _expectUnlabeledLanguage(Object? language) {
  expect(language, anyOf(isNull, isEmpty));
  expect(language, isNot('yoruba'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('English'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
  expect(language, isNot('nigeria'));
  expect(language, isNot('Nigeria'));
}

Map<String, dynamic> _item({
  required String id,
  required String title,
  Object? language,
  bool includeLanguage = true,
  Object? country,
}) {
  return <String, dynamic>{
    '_id': id,
    'title': title,
    'description': 'Stored description',
    if (includeLanguage) 'language': language,
    if (country != null) 'country': country,
  };
}

Recommendation _byId(List<Recommendation> recommendations, String id) {
  return recommendations.firstWhere((recommendation) => recommendation.id == id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SmartRecommendationsService service;

  Future<void> bindPayloads(
    Map<String, List<Map<String, dynamic>>> payloads,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _RecommendationsAdapter(payloads);
    ApiService.bindSharedDio(dio);
    service = SmartRecommendationsService();
    await service.initialize();
    await service.clearHistory();
  }

  test('missing stored recommendation language stays unlabeled', () {
    expect(storedRecommendationLanguage(null), isNull);
    expect(storedRecommendationLanguage(''), isNull);
    expect(storedRecommendationLanguage('   '), isNull);
    expect(storedRecommendationLanguage('hausa'), 'hausa');
    expect(storedRecommendationLanguage('yoruba'), 'yoruba');
    expect(storedRecommendationLanguage('yo'), 'yo');
  });

  test(
    'missing or blank item language and missing request language stay unlabeled',
    () async {
      await bindPayloads(<String, List<Map<String, dynamic>>>{
        'lessons': <Map<String, dynamic>>[
          _item(id: 'lesson-missing', title: 'Stored lesson', includeLanguage: false),
          _item(id: 'lesson-blank', title: 'Blank lesson', language: '   '),
        ],
        'games': <Map<String, dynamic>>[
          _item(id: 'game-missing', title: 'Stored game', includeLanguage: false),
          _item(id: 'game-blank', title: 'Blank game', language: ''),
        ],
        'stories': <Map<String, dynamic>>[
          _item(id: 'story-missing', title: 'Stored story', includeLanguage: false),
          _item(id: 'story-blank', title: 'Blank story', language: ' '),
        ],
        'quizzes': <Map<String, dynamic>>[
          _item(id: 'quiz-missing', title: 'Stored quiz', includeLanguage: false),
          _item(id: 'quiz-blank', title: 'Blank quiz', language: null),
        ],
      });

      final List<Recommendation> recommendations =
          await service.generateRecommendations(limit: 20);

      expect(recommendations, isNotEmpty);
      for (final Recommendation recommendation in recommendations) {
        _expectUnlabeledLanguage(recommendation.metadata['language']);
      }
    },
  );

  test('stored hausa, yoruba, or yo still load', () async {
    await bindPayloads(<String, List<Map<String, dynamic>>>{
      'lessons': <Map<String, dynamic>>[
        _item(id: 'lesson-hausa', title: 'Hausa lesson', language: 'hausa'),
      ],
      'games': <Map<String, dynamic>>[
        _item(id: 'game-yoruba', title: 'Yoruba game', language: 'yoruba'),
      ],
      'stories': <Map<String, dynamic>>[
        _item(id: 'story-yo', title: 'Yo story', language: 'yo'),
      ],
      'quizzes': <Map<String, dynamic>>[
        _item(id: 'quiz-hausa', title: 'Hausa quiz', language: 'hausa'),
      ],
      'articles': <Map<String, dynamic>>[
        _item(
          id: 'article-yoruba',
          title: 'Yoruba article',
          language: 'yoruba',
          country: 'nigeria',
        ),
      ],
    });

    final List<Recommendation> recommendations =
        await service.generateRecommendations(limit: 20);

    expect(_byId(recommendations, 'lesson-hausa').metadata['language'], 'hausa');
    expect(_byId(recommendations, 'game-yoruba').metadata['language'], 'yoruba');
    expect(_byId(recommendations, 'story-yo').metadata['language'], 'yo');
    expect(_byId(recommendations, 'quiz-hausa').metadata['language'], 'hausa');
    expect(
      _byId(recommendations, 'article-yoruba').metadata['language'],
      'yoruba',
    );
  });

  test(
    'missing article language does not become yoruba from country or the fallback',
    () async {
      await bindPayloads(<String, List<Map<String, dynamic>>>{
        'articles': <Map<String, dynamic>>[
          _item(
            id: 'article-country-only',
            title: 'Country article',
            includeLanguage: false,
            country: 'nigeria',
          ),
          _item(
            id: 'article-blank-language',
            title: 'Blank article',
            language: '  ',
            country: 'nigeria',
          ),
        ],
      });

      final List<Recommendation> withoutRequestLanguage =
          await service.generateRecommendations(limit: 20);
      _expectUnlabeledLanguage(
        _byId(withoutRequestLanguage, 'article-country-only').metadata['language'],
      );
      _expectUnlabeledLanguage(
        _byId(withoutRequestLanguage, 'article-blank-language')
            .metadata['language'],
      );

      final List<Recommendation> withYorubaRequest =
          await service.generateRecommendations(limit: 20, language: 'yoruba');
      _expectUnlabeledLanguage(
        _byId(withYorubaRequest, 'article-country-only').metadata['language'],
      );
      expect(
        _byId(withYorubaRequest, 'article-country-only').metadata['language'],
        isNot('nigeria'),
      );
    },
  );
}
