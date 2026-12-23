import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/ai/conversation_persistence_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ConversationAdapter implements HttpClientAdapter {
  _ConversationAdapter(this.body);

  Map<String, dynamic> body;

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
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _storedDoc({Object? language, bool includeLanguage = true}) {
  return <String, dynamic>{
    'conversationId': 'conv-1',
    'title': 'Market greetings',
    'persona': 'encouraging_mentor',
    'turns': const <Map<String, dynamic>>[],
    'lastUpdated': '2026-12-01T10:00:00.000Z',
    'createdAt': '2026-12-01T09:00:00.000Z',
    if (includeLanguage) 'language': language,
  };
}

void _expectUnlabeledLanguage(String language) {
  expect(language, isEmpty);
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _ConversationAdapter adapter;
  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('polie_conversations_');
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return hiveDir.path;
      }
      return null;
    });
  });

  tearDownAll(() async {
    if (hiveDir.existsSync()) {
      await hiveDir.delete(recursive: true);
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _ConversationAdapter(<String, dynamic>{});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('missing stored language does not become Yoruba', () {
    final doc = ConversationDoc.fromJson(_storedDoc(includeLanguage: false));

    _expectUnlabeledLanguage(doc.language);
  });

  test('blank stored language does not become Yoruba', () {
    final empty = ConversationDoc.fromJson(_storedDoc(language: ''));
    final whitespace = ConversationDoc.fromJson(_storedDoc(language: '   '));
    final missingValue = ConversationDoc.fromJson(_storedDoc(language: null));

    _expectUnlabeledLanguage(empty.language);
    _expectUnlabeledLanguage(whitespace.language);
    _expectUnlabeledLanguage(missingValue.language);
  });

  test('stored Yoruba still loads Yoruba', () {
    final named = ConversationDoc.fromJson(_storedDoc(language: 'Yoruba'));
    final slug = ConversationDoc.fromJson(_storedDoc(language: 'yo'));

    expect(named.language, 'Yoruba');
    expect(slug.language, 'yo');
  });

  test('stored Hausa still loads Hausa', () {
    final doc = ConversationDoc.fromJson(_storedDoc(language: 'Hausa'));

    expect(doc.language, 'Hausa');
  });

  test('server payload with missing language does not become Yoruba', () async {
    adapter.body = <String, dynamic>{
      'conversationId': 'conv-server-missing',
      'title': 'Market greetings',
      'persona': 'encouraging_mentor',
      'messages': const <Map<String, dynamic>>[],
    };

    final doc = await ConversationPersistenceService().fetchFromServer(
      'conv-server-missing',
    );

    expect(doc, isNotNull);
    _expectUnlabeledLanguage(doc!.language);
  });

  test('server payload with blank language does not become Yoruba', () async {
    adapter.body = <String, dynamic>{
      'conversationId': 'conv-server-blank',
      'title': 'Market greetings',
      'language': '   ',
      'persona': 'encouraging_mentor',
      'messages': const <Map<String, dynamic>>[],
    };

    final doc = await ConversationPersistenceService().fetchFromServer(
      'conv-server-blank',
    );

    expect(doc, isNotNull);
    _expectUnlabeledLanguage(doc!.language);
  });

  test('server payload with stored Yoruba still loads Yoruba', () async {
    adapter.body = <String, dynamic>{
      'conversationId': 'conv-server-yoruba',
      'title': 'Market greetings',
      'language': 'Yoruba',
      'persona': 'encouraging_mentor',
      'messages': const <Map<String, dynamic>>[],
    };

    final named = await ConversationPersistenceService().fetchFromServer(
      'conv-server-yoruba',
    );
    expect(named, isNotNull);
    expect(named!.language, 'Yoruba');

    adapter.body = <String, dynamic>{
      'conversationId': 'conv-server-yo',
      'title': 'Market greetings',
      'language': 'yo',
      'persona': 'encouraging_mentor',
      'messages': const <Map<String, dynamic>>[],
    };
    final slug = await ConversationPersistenceService().fetchFromServer(
      'conv-server-yo',
    );
    expect(slug, isNotNull);
    expect(slug!.language, 'yo');
  });

  test('server payload with stored Hausa still loads Hausa', () async {
    adapter.body = <String, dynamic>{
      'conversationId': 'conv-server-hausa',
      'title': 'Market greetings',
      'language': 'Hausa',
      'persona': 'encouraging_mentor',
      'messages': const <Map<String, dynamic>>[],
    };

    final doc = await ConversationPersistenceService().fetchFromServer(
      'conv-server-hausa',
    );

    expect(doc, isNotNull);
    expect(doc!.language, 'Hausa');
  });
}
