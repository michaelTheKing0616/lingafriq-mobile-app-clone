import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/lens/lens_scoring_client.dart';
import 'package:lingafriq/services/lens/point_say_fallback.dart';
import 'package:lingafriq/services/realtime_voice_client.dart';
import 'package:lingafriq/services/tutorials/speaking_try_client.dart';

void main() {
  group('failed-request copy uses Retry, not try again', () {
    final scoringUnsure =
        'We could not score this clearly. No score is shown — please Retry.';

    test('lens and tutorial unsure scoring messages', () {
      expect(lensSayUnsureCopy, scoringUnsure);
      expect(kTutorialTryUnsureCopy, scoringUnsure);
      expect(lensSayUnsureCopy.toLowerCase(), isNot(contains('try again')));
    });

    test('point-and-say missing frame message', () {
      expect(
        lensPointSayNoFrame,
        'We could not capture a photo from the camera. Point at the object and Retry.',
      );
      expect(lensPointSayNoFrame.toLowerCase(), isNot(contains('try again')));
    });

    test('realtime voice generic failure message', () {
      final msg = RealtimeVoiceClient.userMessageFor(
        DioException(requestOptions: RequestOptions(path: '/test')),
      );
      expect(msg, 'Voice conversation is unavailable. Please Retry.');
      expect(msg.toLowerCase(), isNot(contains('try again')));
    });

    test('tutor story mode failure strings in source', () {
      final source =
          File('lib/screens/tutor/tutor_story_mode_screen.dart').readAsStringSync();
      expect(source, contains('AI request failed. Please Retry.'));
      expect(source, contains('AI returned an empty response. Please Retry.'));
      expect(source, contains('The story was not saved. Retry.'));
      expect(source, isNot(contains('AI request failed. Please try again.')));
      expect(source, isNot(contains('The story was not saved. Try again.')));
    });

    test('pronunciation analysis fallback feedback in source', () {
      final advanced = File('lib/services/voice/advanced_pronunciation_service.dart')
          .readAsStringSync();
      expect(
        advanced,
        contains(
          'Unable to analyze pronunciation. Please check your connection and Retry.',
        ),
      );
      expect(advanced.toLowerCase(), isNot(contains('connection and try again')));

      final analysis =
          File('lib/services/voice/pronunciation_analysis_service.dart')
              .readAsStringSync();
      expect(analysis, contains('Analysis unavailable. Please Retry.'));
      expect(analysis, isNot(contains('Analysis unavailable. Please try again.')));
    });

    test('offline coaching copy is unchanged', () {
      expect(
        kTutorialTryErrorCopy,
        contains('Try again when you are back online'),
      );
    });
  });
}