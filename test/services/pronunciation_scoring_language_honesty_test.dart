import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/error/typed_errors.dart';
import 'package:lingafriq/services/pronunciation_scoring_service.dart';

const String _mfaUrl = 'https://mfa.test';
const String _audioUrl = 'https://example.invalid/audio.wav';
const String _referenceText = 'Bawo ni';

const List<String> _mappedLanguages = <String>[
  'yoruba',
  'hausa',
  'english',
  'swahili',
  'igbo',
  'zulu',
  'xhosa',
  'amharic',
  'french',
  'arabic',
  'portuguese',
];

class _CapturedRequest {
  _CapturedRequest({required this.url, required this.language});

  final String url;
  final Object? language;
}

class _RecordingDio {
  _RecordingDio({
    this.backendSucceeds = true,
  });

  final bool backendSucceeds;
  final List<_CapturedRequest> requests = <_CapturedRequest>[];

  Dio get dio {
    final Dio client = Dio();
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final Object? data = options.data;
          Object? language;
          if (data is Map) {
            language = data['language'];
          }
          requests.add(
            _CapturedRequest(url: options.uri.toString(), language: language),
          );

          final bool isMfa = options.uri.toString().startsWith(_mfaUrl);
          final bool succeeds = isMfa || backendSucceeds;
          if (!succeeds) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                message: 'scorer down',
              ),
            );
            return;
          }

          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: <String, dynamic>{
                'score': 0.91,
                'model': isMfa ? 'MFA' : 'backend',
                'feedback': 'stored-score',
              },
            ),
          );
        },
      ),
    );
    return client;
  }

  List<Object?> get languages =>
      requests.map((_CapturedRequest request) => request.language).toList();

  List<_CapturedRequest> get mfaRequests => requests
      .where((_CapturedRequest request) => request.url.startsWith(_mfaUrl))
      .toList();

  List<_CapturedRequest> get backendRequests => requests
      .where(
        (_CapturedRequest request) =>
            request.url.contains('/hybrid-polie/pronounce'),
      )
      .toList();
}

void _expectUnlabeled(String? language) {
  expect(language, isNull);
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('Unknown'));
  expect(language, isNot('unknown'));
}

void _expectNoInventedEnglish(Object? language) {
  expect(language, isNot('english'));
  expect(language, isNot('English'));
}

Matcher get _pronunciationUnavailable => throwsA(
      isA<LingAfriqFailure>().having(
        (error) => error.code,
        'code',
        'pronunciation_unavailable',
      ),
    );

Future<void> _score({
  required PronunciationScoringService scoring,
  required String? language,
}) {
  return scoring.scorePronunciation(
    audioUrl: _audioUrl,
    referenceText: _referenceText,
    language: language,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank pronunciation language stays unlabeled', () {
    _expectUnlabeled(storedPronunciationScoringLanguage(null));
    _expectUnlabeled(storedPronunciationScoringLanguage(''));
    _expectUnlabeled(storedPronunciationScoringLanguage('   '));
    _expectUnlabeled(storedPronunciationScoringLanguage('\t'));
  });

  test(
    'stored yoruba, yo, hausa, english, and other mapped names keep that stored language',
    () {
      expect(storedPronunciationScoringLanguage('yoruba'), 'yoruba');
      expect(storedPronunciationScoringLanguage('yo'), 'yo');
      expect(storedPronunciationScoringLanguage('hausa'), 'hausa');
      expect(storedPronunciationScoringLanguage('english'), 'english');
      expect(storedPronunciationScoringLanguage('swahili'), 'swahili');
      expect(storedPronunciationScoringLanguage('  yoruba  '), 'yoruba');
      expect(storedPronunciationScoringLanguage('  yo  '), 'yo');
      expect(storedPronunciationScoringLanguage('  english  '), 'english');
      for (final String stored in _mappedLanguages) {
        expect(storedPronunciationScoringLanguage(stored), stored);
      }
    },
  );

  test(
    'pronunciation scoring source does not invent english for a missing or unmapped language',
    () {
      final String source = File(
        'lib/services/pronunciation_scoring_service.dart',
      ).readAsStringSync();
      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains('?? "english"')));
      expect(source, isNot(contains("return 'english'")));
      expect(source, contains('storedPronunciationScoringLanguage'));
      expect(source, isNot(contains("'yo': 'yoruba'")));
      expect(source, isNot(contains("'yo': 'english'")));
    },
  );

  test(
    'missing, null, or blank language fails MFA scoring and is not sent as english',
    () async {
      for (final String? missing in <String?>[null, '', '   ']) {
        final _RecordingDio recorder = _RecordingDio();
        final PronunciationScoringService scoring =
            PronunciationScoringService.testing(
          recorder.dio,
          mfaServiceUrl: _mfaUrl,
        );

        await expectLater(
          _score(scoring: scoring, language: missing),
          _pronunciationUnavailable,
        );
        expect(recorder.requests, isEmpty);
        for (final Object? language in recorder.languages) {
          _expectNoInventedEnglish(language);
        }
      }
    },
  );

  test(
    'unmapped language fails MFA scoring and is not sent as english',
    () async {
      final _RecordingDio recorder = _RecordingDio(backendSucceeds: false);
      final PronunciationScoringService scoring =
          PronunciationScoringService.testing(
        recorder.dio,
        mfaServiceUrl: _mfaUrl,
      );

      await expectLater(
        _score(scoring: scoring, language: 'klingon'),
        _pronunciationUnavailable,
      );
      expect(recorder.mfaRequests, isEmpty);
      for (final Object? language in recorder.languages) {
        _expectNoInventedEnglish(language);
      }
      expect(recorder.backendRequests, hasLength(1));
      expect(recorder.backendRequests.single.language, 'klingon');
    },
  );

  test(
    'stored yo is not remapped to english or yoruba for MFA scoring',
    () async {
      final _RecordingDio recorder = _RecordingDio(backendSucceeds: false);
      final PronunciationScoringService scoring =
          PronunciationScoringService.testing(
        recorder.dio,
        mfaServiceUrl: _mfaUrl,
      );

      await expectLater(
        _score(scoring: scoring, language: 'yo'),
        _pronunciationUnavailable,
      );
      expect(recorder.mfaRequests, isEmpty);
      expect(recorder.backendRequests, hasLength(1));
      expect(recorder.backendRequests.single.language, 'yo');
      for (final Object? language in recorder.languages) {
        _expectNoInventedEnglish(language);
        expect(language, isNot('yoruba'));
      }
    },
  );

  test('stored mapped languages still score through MFA', () async {
    for (final String stored in _mappedLanguages) {
      final _RecordingDio recorder = _RecordingDio();
      final PronunciationScoringService scoring =
          PronunciationScoringService.testing(
        recorder.dio,
        mfaServiceUrl: _mfaUrl,
      );

      final PronunciationResult result = await scoring.scorePronunciation(
        audioUrl: _audioUrl,
        referenceText: _referenceText,
        language: stored,
      );

      expect(result.overallScore, 0.91);
      expect(result.model, 'MFA');
      expect(recorder.mfaRequests, hasLength(1));
      expect(recorder.mfaRequests.single.language, stored);
      expect(recorder.backendRequests, isEmpty);
    }
  });

  test(
    'backend scoring uses the stored language when one is present',
    () async {
      final _RecordingDio recorder = _RecordingDio();
      final PronunciationScoringService scoring =
          PronunciationScoringService.testing(recorder.dio);

      final PronunciationResult result = await scoring.scorePronunciation(
        audioUrl: _audioUrl,
        referenceText: _referenceText,
        language: 'hausa',
      );

      expect(result.overallScore, 0.91);
      expect(recorder.backendRequests, hasLength(1));
      expect(recorder.backendRequests.single.language, 'hausa');
      expect(recorder.mfaRequests, isEmpty);
    },
  );

  test(
    'backend scoring keeps stored yo and does not invent english',
    () async {
      final _RecordingDio recorder = _RecordingDio();
      final PronunciationScoringService scoring =
          PronunciationScoringService.testing(recorder.dio);

      final PronunciationResult result = await scoring.scorePronunciation(
        audioUrl: _audioUrl,
        referenceText: _referenceText,
        language: 'yo',
      );

      expect(result.overallScore, 0.91);
      expect(recorder.backendRequests, hasLength(1));
      expect(recorder.backendRequests.single.language, 'yo');
    },
  );
}
