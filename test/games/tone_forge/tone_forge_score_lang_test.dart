import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_scoring.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/games/gamekit/game_turn_context.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_models.dart';
import 'package:lingafriq/games/tone_forge/tone_forge_scoring.dart';

String? _postedLanguage(FormData data) {
  for (final MapEntry<String, String> field in data.fields) {
    if (field.key == 'language') return field.value;
  }
  return null;
}

Response<dynamic> _scoredResponse(String path) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: <String, dynamic>{
      'scorer_version': 'p6-038',
      'confidence': 0.9,
      'syllables': <Map<String, dynamic>>[
        <String, dynamic>{
          'label': 'ka',
          'expected_tone_label': 'H',
          'correct': true,
          'native_contour': <int>[0, 1],
          'learner_contour': <int>[0, 1],
        },
      ],
    },
  );
}

GameSession _session({required String language}) {
  return GameSession(
    sessionId: 'tone_forge_speaking_lang',
    userId: 'tester',
    gameId: 'tone_forge',
    language: language,
    startTime: DateTime.utc(2026, 1, 1),
  );
}

ToneForgeContent _content({String? languageCode}) {
  return ToneForgeContent(
    text: 'káàrọ̀',
    targetPitchContour: const <double>[],
    pitchTolerance: 0.15,
    timingTolerance: 0.2,
    contentId: 'yo.lex.kaaro',
    languageCode: languageCode,
  );
}

void main() {
  late File audioFile;

  setUp(() async {
    audioFile = File(
      '${Directory.systemTemp.path}/tone_forge_score_lang_${DateTime.now().microsecondsSinceEpoch}.wav',
    );
    await audioFile.writeAsBytes(const <int>[0, 1, 2]);
  });

  tearDown(() async {
    if (await audioFile.exists()) {
      await audioFile.delete();
    }
  });

  test('empty play language stays empty and is not mapped to yo', () {
    expect(toneForgeModelCodeForPlayLanguage(''), isEmpty);
    expect(toneForgeModelCodeForPlayLanguage('   '), isEmpty);
    expect(toneForgeModelCodeForPlayLanguage(''), isNot('yo'));
  });

  test('empty or blank language does not score as yo', () async {
    for (final String language in <String>['', '   ', '\t']) {
      var posted = false;
      String? postedLanguage;
      final GameScore score = await scoreToneForgeAttempt(
        word: 'káàrọ̀',
        audioPath: audioFile.path,
        language: language,
        post: (String path, FormData data) async {
          posted = true;
          postedLanguage = _postedLanguage(data);
          fail('missing language must not be sent to the scorer');
        },
      );

      expect(posted, isFalse, reason: 'language="$language"');
      expect(postedLanguage, isNull, reason: 'language="$language"');
      expect(postedLanguage, isNot('yo'), reason: 'language="$language"');
      expect(score.source, GameScoreSource.scorerUnavailable);
      expect(score.isUnsure || score.honestPracticeMode, isTrue);
      expect(toneForgeShownPercent(score), isNull);
      expect(toneForgeScoreView(score), ToneForgeScoreView.unsure);
    }
  });

  test('stored yo still scores as yo', () async {
    String? postedLanguage;
    final GameScore score = await scoreToneForgeAttempt(
      word: 'káàrọ̀',
      audioPath: audioFile.path,
      language: 'yo',
      post: (String path, FormData data) async {
        postedLanguage = _postedLanguage(data);
        return _scoredResponse(path);
      },
    );

    expect(postedLanguage, 'yo');
    expect(score.source, GameScoreSource.realScorer);
    expect(toneForgeShownPercent(score), 100);
  });

  test(
    'missing content language does not score with the session language',
    () async {
      for (final String? languageCode in <String?>[null, '', '   ']) {
        var posted = false;
        String? postedLanguage;
        final ToneForgeScoringEngine engine = ToneForgeScoringEngine(
          post: (String path, FormData data) async {
            posted = true;
            postedLanguage = _postedLanguage(data);
            fail('missing content language must not be sent to the scorer');
          },
        );

        final GameScore score = await engine.score(
          GameTurnContext(
            content: _content(languageCode: languageCode),
            input: ToneForgeInput(
              userPitchContour: const <double>[],
              durationMs: 1,
            ),
            session: _session(language: 'yo'),
            metadata: <String, dynamic>{
              'audioPath': audioFile.path,
              'requiresServerScoring': true,
            },
          ),
        );

        expect(posted, isFalse, reason: 'languageCode=$languageCode');
        expect(postedLanguage, isNull, reason: 'languageCode=$languageCode');
        expect(
          postedLanguage,
          isNot('yo'),
          reason: 'languageCode=$languageCode',
        );
        expect(score.source, GameScoreSource.scorerUnavailable);
        expect(score.isUnsure || score.honestPracticeMode, isTrue);
        expect(toneForgeShownPercent(score), isNull);
        expect(toneForgeScoreView(score), ToneForgeScoreView.unsure);
      }
    },
  );

  test(
    'missing speaking map language does not score with the session language',
    () async {
      var posted = false;
      String? postedLanguage;
      final ToneForgeScoringEngine engine = ToneForgeScoringEngine(
        post: (String path, FormData data) async {
          posted = true;
          postedLanguage = _postedLanguage(data);
          fail('missing speaking language must not be sent to the scorer');
        },
      );

      final GameScore score = await engine.score(
        GameTurnContext(
          content: _content(languageCode: null),
          input: <String, String>{
            'audioPath': audioFile.path,
            'expectedText': 'káàrọ̀',
          },
          session: _session(language: 'yo'),
          metadata: const <String, dynamic>{
            'requiresServerScoring': true,
            'coreVerb': 'speak',
          },
        ),
      );

      expect(posted, isFalse);
      expect(postedLanguage, isNull);
      expect(postedLanguage, isNot('yo'));
      expect(score.source, GameScoreSource.scorerUnavailable);
      expect(toneForgeShownPercent(score), isNull);
    },
  );

  test('stored content yo still scores as yo', () async {
    String? postedLanguage;
    final ToneForgeScoringEngine engine = ToneForgeScoringEngine(
      post: (String path, FormData data) async {
        postedLanguage = _postedLanguage(data);
        return _scoredResponse(path);
      },
    );

    final GameScore score = await engine.score(
      GameTurnContext(
        content: _content(languageCode: 'yo'),
        input: ToneForgeInput(
          userPitchContour: const <double>[],
          durationMs: 1,
        ),
        session: _session(language: 'sw'),
        metadata: <String, dynamic>{
          'audioPath': audioFile.path,
          'requiresServerScoring': true,
        },
      ),
    );

    expect(postedLanguage, 'yo');
    expect(score.source, GameScoreSource.realScorer);
    expect(toneForgeShownPercent(score), 100);
  });

  test('stored yoruba, sw, and ig score with that stored language', () async {
    for (final String language in <String>['yoruba', 'sw', 'ig']) {
      String? postedLanguage;
      final GameScore score = await scoreToneForgeAttempt(
        word: 'káàrọ̀',
        audioPath: audioFile.path,
        language: language,
        post: (String path, FormData data) async {
          postedLanguage = _postedLanguage(data);
          return _scoredResponse(path);
        },
      );

      expect(postedLanguage, language, reason: 'stored $language');
      expect(postedLanguage, isNot(language == 'yo' ? '' : 'yo'));
      expect(score.source, GameScoreSource.realScorer);
      expect(toneForgeShownPercent(score), 100);
    }
  });
}
