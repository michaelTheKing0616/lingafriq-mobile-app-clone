import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/services/error/typed_errors.dart';
import 'package:lingafriq/services/hybrid_polie/hybrid_polie_orchestrator.dart';
import 'package:lingafriq/services/hybrid_polie/translation_service.dart';

class _RecordingTranslationService extends TranslationService {
  final List<String> sourceLangs = <String>[];

  @override
  Future<TranslationResult> translate({
    required String text,
    required String sourceLang,
    required String targetLang,
    bool useCache = true,
    bool includePhraseBreakdown = true,
    bool allowOffline = true,
    String? llmModel,
  }) async {
    sourceLangs.add(sourceLang);
    return TranslationResult(
      translation: 'stored-translation',
      sourceText: text,
      sourceLang: sourceLang,
      targetLang: targetLang,
      model: 'test-nllb',
      confidence: 1.0,
    );
  }
}

class _RecordingGeminiAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> payloads = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object? data = options.data;
    if (data is Map) {
      payloads.add(Map<String, dynamic>.from(data));
    } else if (data is String) {
      payloads.add(jsonDecode(data) as Map<String, dynamic>);
    }
    return ResponseBody.fromString(
      '{"content":"stored-gemini-reply","model":"gemini-via-backend"}',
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
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
}

void _expectNoInventedSource(Object? language) {
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final GroqChatProvider groq = GroqChatProvider();

  test(
    'missing, null, or blank hybrid Polie source language stays unlabeled',
    () {
      _expectUnlabeled(storedHybridPolieSourceLanguage(null));
      _expectUnlabeled(storedHybridPolieSourceLanguage(''));
      _expectUnlabeled(storedHybridPolieSourceLanguage('   '));
    },
  );

  test('stored yoruba, yo, hausa, or english keeps that stored language', () {
    expect(storedHybridPolieSourceLanguage('yoruba'), 'yoruba');
    expect(storedHybridPolieSourceLanguage('yo'), 'yo');
    expect(storedHybridPolieSourceLanguage('hausa'), 'hausa');
    expect(storedHybridPolieSourceLanguage('english'), 'english');
    expect(storedHybridPolieSourceLanguage('  yoruba  '), 'yoruba');
  });

  test(
    'orchestrator source does not invent english for a missing source language',
    () {
      final String source = File(
        'lib/services/hybrid_polie/hybrid_polie_orchestrator.dart',
      ).readAsStringSync();
      expect(source, isNot(contains("sourceLanguage ?? 'english'")));
      expect(source, isNot(contains('sourceLanguage ?? "english"')));
      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains('?? "english"')));
      expect(source, contains('storedHybridPolieSourceLanguage'));
    },
  );

  test('missing or blank source language fails translation and is not sent as english', () async {
    final _RecordingTranslationService translator =
        _RecordingTranslationService();
    final HybridPolieOrchestrator orchestrator = HybridPolieOrchestrator(
      translationService: translator,
    );

    Future<void> expectMissing(String? sourceLanguage) async {
      await expectLater(
        orchestrator.orchestrate(
          userMessage: 'Hello',
          mode: PolieMode.translation,
          targetLanguage: 'yoruba',
          sourceLanguage: sourceLanguage,
          groqProvider: groq,
        ),
        throwsA(
          predicate(
            (Object error) =>
                error is LingAfriqFailure &&
                error.message.contains('Source language is missing') &&
                !error.toString().toLowerCase().contains('english') &&
                !error.toString().toLowerCase().contains('yoruba') &&
                !error.toString().toLowerCase().contains('swahili'),
          ),
        ),
      );
    }

    await expectMissing(null);
    await expectMissing('');
    await expectMissing('   ');
    expect(translator.sourceLangs, isEmpty);
  });

  test('stored yoruba, yo, hausa, or english is sent to translation', () async {
    for (final String stored in <String>['yoruba', 'yo', 'hausa', 'english']) {
      final _RecordingTranslationService translator =
          _RecordingTranslationService();
      final HybridPolieOrchestrator orchestrator = HybridPolieOrchestrator(
        translationService: translator,
      );

      final HybridPolieResponse response = await orchestrator.orchestrate(
        userMessage: 'Hello',
        mode: PolieMode.translation,
        targetLanguage: 'igbo',
        sourceLanguage: stored,
        groqProvider: groq,
      );

      expect(translator.sourceLangs, <String>[stored]);
      expect(response.output, 'stored-translation');
    }
  });

  test(
    'missing or blank source language is omitted from the Gemini call',
    () async {
      for (final String? missing in <String?>[null, '', '   ']) {
        final _RecordingGeminiAdapter adapter = _RecordingGeminiAdapter();
        final Dio dio = Dio()..httpClientAdapter = adapter;
        final HybridPolieOrchestrator orchestrator = HybridPolieOrchestrator(
          dio: dio,
        );

        final HybridPolieResponse response = await orchestrator.orchestrate(
          userMessage: 'Hello',
          mode: PolieMode.conversation,
          targetLanguage: 'yoruba',
          sourceLanguage: missing,
          groqProvider: groq,
        );

        expect(adapter.payloads, isNotEmpty);
        expect(adapter.payloads.first.containsKey('sourceLanguage'), isFalse);
        _expectNoInventedSource(adapter.payloads.first['sourceLanguage']);
        expect(response.output, 'stored-gemini-reply');
      }
    },
  );

  test('stored yoruba, yo, hausa, or english is sent to Gemini', () async {
    for (final String stored in <String>['yoruba', 'yo', 'hausa', 'english']) {
      final _RecordingGeminiAdapter adapter = _RecordingGeminiAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      final HybridPolieOrchestrator orchestrator = HybridPolieOrchestrator(
        dio: dio,
      );

      await orchestrator.orchestrate(
        userMessage: 'Hello',
        mode: PolieMode.conversation,
        targetLanguage: 'igbo',
        sourceLanguage: stored,
        groqProvider: groq,
      );

      expect(adapter.payloads, isNotEmpty);
      expect(adapter.payloads.first['sourceLanguage'], stored);
    }
  });
}
