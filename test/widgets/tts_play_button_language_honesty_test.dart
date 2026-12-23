import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/tts_play_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingTtsProvider extends TTSProvider {
  final List<String?> spokenLanguages = <String?>[];
  final List<String> spokenTexts = <String>[];

  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Stream<PlayerState> get playerStateStream => const Stream<PlayerState>.empty();

  @override
  Future<bool> speak(
    String text, {
    String? languageName,
    String? voice,
    double speed = 1.0,
  }) async {
    spokenTexts.add(text);
    spokenLanguages.add(languageName);
    return true;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cleanup() async {}
}

void _expectUnlabeled(String? language) {
  expect(language, anyOf(isNull, isEmpty));
  expect(language, isNot('English'));
  expect(language, isNot('english'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

void _expectNoInventedLanguageLabels() {
  expect(find.text('english'), findsNothing);
  expect(find.text('English'), findsNothing);
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
  expect(find.text('swahili'), findsNothing);
}

Widget _host(Widget child, _RecordingTtsProvider tts) {
  return ProviderScope(
    overrides: [ttsProvider.overrideWith(() => tts)],
    child: MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

Future<void> _pumpButton(
  WidgetTester tester,
  _RecordingTtsProvider tts, {
  String? languageName,
  bool omitLanguage = false,
}) async {
  await tester.pumpWidget(
    _host(
      omitLanguage
          ? const TtsPlayButton(text: 'honesty play-button clip')
          : TtsPlayButton(
              text: 'honesty play-button clip',
              languageName: languageName,
            ),
      tts,
    ),
  );
  await tester.pump();
}

Future<void> _tapPlay(
  WidgetTester tester,
  _RecordingTtsProvider tts, {
  required bool expectSpeak,
}) async {
  await tester.tap(find.byIcon(Icons.volume_up_rounded));
  await tester.pump();
  // Voice-style resolve waits for ApiService.initialize, then may fail closed.
  for (int i = 0; i < 40; i++) {
    if (expectSpeak && tts.spokenLanguages.isNotEmpty) {
      break;
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (expectSpeak) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final Dio dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          );
        },
      ),
    );
    ApiService.bindSharedDio(dio);
  });

  test(
    'tts play button source does not default a missing language to english',
    () {
      final String source = File(
        'lib/widgets/tts_play_button.dart',
      ).readAsStringSync();

      expect(source, isNot(contains("languageName = 'english'")));
      expect(source, isNot(contains('languageName = "english"')));
      expect(source, isNot(contains("= 'english'")));
      expect(source, contains('storedTtsPlayButtonLanguage'));
    },
  );

  test('missing, omitted, null, or blank play-button language stays unlabeled', () {
    _expectUnlabeled(storedTtsPlayButtonLanguage(null));
    _expectUnlabeled(storedTtsPlayButtonLanguage(''));
    _expectUnlabeled(storedTtsPlayButtonLanguage('   '));
    _expectUnlabeled(const TtsPlayButton(text: 'clip').languageName);
    _expectUnlabeled(
      const TtsPlayButton(text: 'clip', languageName: null).languageName,
    );
    _expectUnlabeled(
      storedTtsPlayButtonLanguage(
        const TtsPlayButton(text: 'clip', languageName: '   ').languageName,
      ),
    );
  });

  test('stored yoruba, yo, hausa, or english play-button language is kept', () {
    expect(storedTtsPlayButtonLanguage('yoruba'), 'yoruba');
    expect(storedTtsPlayButtonLanguage('yo'), 'yo');
    expect(storedTtsPlayButtonLanguage('hausa'), 'hausa');
    expect(storedTtsPlayButtonLanguage('english'), 'english');
    expect(
      const TtsPlayButton(text: 'clip', languageName: 'yoruba').languageName,
      'yoruba',
    );
    expect(
      const TtsPlayButton(text: 'clip', languageName: 'yo').languageName,
      'yo',
    );
    expect(
      const TtsPlayButton(text: 'clip', languageName: 'hausa').languageName,
      'hausa',
    );
    expect(
      const TtsPlayButton(text: 'clip', languageName: 'english').languageName,
      'english',
    );
  });

  testWidgets('omitted play-button language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, omitLanguage: true);
    await _tapPlay(tester, tts, expectSpeak: false);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    _expectNoInventedLanguageLabels();
    await _unmount(tester);
  });

  testWidgets('null play-button language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: null);
    await _tapPlay(tester, tts, expectSpeak: false);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    _expectNoInventedLanguageLabels();
    await _unmount(tester);
  });

  testWidgets('blank play-button language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: '   ');
    await _tapPlay(tester, tts, expectSpeak: false);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    _expectNoInventedLanguageLabels();
    await _unmount(tester);
  });

  testWidgets('stored yoruba play-button language still speaks as yoruba', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: 'yoruba');
    await _tapPlay(tester, tts, expectSpeak: true);

    expect(tts.spokenLanguages, <String>['yoruba']);
    expect(tts.spokenTexts, <String>['honesty play-button clip']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    expect(tts.spokenLanguages, isNot(contains('yo')));
    await _unmount(tester);
  });

  testWidgets('stored yo play-button language still speaks as yo', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: 'yo');
    await _tapPlay(tester, tts, expectSpeak: true);

    expect(tts.spokenLanguages, <String>['yo']);
    expect(tts.spokenLanguages, isNot(contains('yoruba')));
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored hausa play-button language still speaks as hausa', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: 'hausa');
    await _tapPlay(tester, tts, expectSpeak: true);

    expect(tts.spokenLanguages, <String>['hausa']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored english play-button language still speaks as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpButton(tester, tts, languageName: 'english');
    await _tapPlay(tester, tts, expectSpeak: true);

    expect(tts.spokenLanguages, <String>['english']);
    await _unmount(tester);
  });
}
