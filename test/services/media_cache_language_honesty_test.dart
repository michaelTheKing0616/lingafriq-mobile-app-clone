import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/offline/local_media_cache.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/media_cache_manager.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LessonAdapter implements HttpClientAdapter {
  _LessonAdapter(this.lessonData);

  Map<String, dynamic> lessonData;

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
      jsonEncode(lessonData),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void _expectUnlabeled(String? language) {
  expect(language, isNull);
  expect(language, isNot('unknown'));
  expect(language, isNot('Unknown'));
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('sw'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('hausa'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
  expect(language, isNot('Classroom'));
  expect(language, isNot('Community classroom'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('Participant'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory storeDir;
  late MediaCacheManager cacheManager;
  late _LessonAdapter lessonAdapter;
  const String audioUrl = 'https://example.test/lesson-audio.mp3';
  const String imageUrl = 'https://example.test/lesson-image.png';
  const String lessonId = 'lesson-honesty-1';

  Future<void> seedCachedMediaFiles() async {
    await cacheManager.init();
    final Directory cacheDir = Directory('${storeDir.path}/media_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    await File('${cacheDir.path}/lesson-audio.mp3').writeAsBytes(<int>[1, 2, 3]);
    await File('${cacheDir.path}/lesson-image.png').writeAsBytes(<int>[4, 5, 6]);
  }

  Future<void> bindLesson(Map<String, dynamic> lessonData) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    lessonAdapter.lessonData = lessonData;
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = lessonAdapter;
    ApiService.bindSharedDio(dio);
  }

  Map<String, dynamic> lessonPayload({
    Object? language,
    bool includeLanguage = true,
  }) {
    return <String, dynamic>{
      'audio_urls': <String>[audioUrl],
      'image_urls': <String>[imageUrl],
      if (includeLanguage) 'language': language,
    };
  }

  Future<List<LocalMediaCache>> prefetchAndReadCache(
    Map<String, dynamic> lessonData,
  ) async {
    await LocalDatabaseService().clearAll();
    await seedCachedMediaFiles();
    await bindLesson(lessonData);
    await cacheManager.prefetchForLesson(lessonId);
    return LocalDatabaseService().getMediaCacheByLesson(lessonId);
  }

  setUpAll(() async {
    storeDir = Directory.systemTemp.createTempSync('media-cache-honesty-');
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory' ||
          methodCall.method == 'getTemporaryDirectory' ||
          methodCall.method == 'getApplicationSupportDirectory') {
        return storeDir.path;
      }
      return null;
    });
    await LocalDatabaseService().init();
    cacheManager = MediaCacheManager();
    lessonAdapter = _LessonAdapter(<String, dynamic>{});
  });

  tearDownAll(() async {
    await LocalDatabaseService().close();
    if (await storeDir.exists()) {
      await storeDir.delete(recursive: true);
    }
  });

  test('missing, null, blank, or non-string lesson language stays unlabeled', () {
    _expectUnlabeled(storedMediaCacheLanguage(null));
    _expectUnlabeled(storedMediaCacheLanguage(''));
    _expectUnlabeled(storedMediaCacheLanguage('   '));
    _expectUnlabeled(storedMediaCacheLanguage('\t'));
    _expectUnlabeled(storedMediaCacheLanguage(0));
    _expectUnlabeled(storedMediaCacheLanguage(false));
    _expectUnlabeled(storedMediaCacheLanguage(<String>['yoruba']));
    _expectUnlabeled(storedMediaCacheLanguage(<String, String>{'code': 'yo'}));
  });

  test(
    'stored yoruba, yo, hausa, english, sw, or swahili keeps that stored language',
    () {
      expect(storedMediaCacheLanguage('yoruba'), 'yoruba');
      expect(storedMediaCacheLanguage('yo'), 'yo');
      expect(storedMediaCacheLanguage('hausa'), 'hausa');
      expect(storedMediaCacheLanguage('english'), 'english');
      expect(storedMediaCacheLanguage('sw'), 'sw');
      expect(storedMediaCacheLanguage('swahili'), 'swahili');
      expect(storedMediaCacheLanguage('  yoruba  '), 'yoruba');
      expect(storedMediaCacheLanguage('  yo  '), 'yo');
      expect(storedMediaCacheLanguage('  hausa  '), 'hausa');
      expect(storedMediaCacheLanguage('  english  '), 'english');
      expect(storedMediaCacheLanguage('  sw  '), 'sw');
      expect(storedMediaCacheLanguage('  swahili  '), 'swahili');
    },
  );

  test(
    'media cache source does not invent unknown for a missing lesson language',
    () {
      final String source = File(
        'lib/services/offline/media_cache_manager.dart',
      ).readAsStringSync();
      expect(source, isNot(contains("?? 'unknown'")));
      expect(source, isNot(contains('?? "unknown"')));
      expect(source, isNot(contains("?? 'Unknown'")));
      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains("?? 'sw'")));
      expect(source, contains('storedMediaCacheLanguage'));
    },
  );

  test(
    'prefetch caches media with unlabeled language when lesson language is missing',
    () async {
      for (final Map<String, dynamic> payload in <Map<String, dynamic>>[
        lessonPayload(includeLanguage: false),
        lessonPayload(language: null),
        lessonPayload(language: ''),
        lessonPayload(language: '   '),
        lessonPayload(language: 12),
      ]) {
        final List<LocalMediaCache> cached = await prefetchAndReadCache(payload);
        expect(cached, hasLength(2));
        for (final LocalMediaCache entry in cached) {
          _expectUnlabeled(entry.language);
          expect(entry.lessonId, lessonId);
        }
      }
    },
  );

  test(
    'prefetch still caches stored yoruba, yo, hausa, english, sw, or swahili',
    () async {
      for (final String stored in <String>[
        'yoruba',
        'yo',
        'hausa',
        'english',
        'sw',
        'swahili',
      ]) {
        final List<LocalMediaCache> cached = await prefetchAndReadCache(
          lessonPayload(language: stored),
        );
        expect(cached, hasLength(2));
        for (final LocalMediaCache entry in cached) {
          expect(entry.language, stored);
          expect(entry.lessonId, lessonId);
        }
        expect(
          cacheManager.getCacheByLanguage(stored).map((entry) => entry.url),
          containsAll(<String>[audioUrl, imageUrl]),
        );
      }
    },
  );
}
