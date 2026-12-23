import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/screens/tutor/listening_quiz_screen.dart';

class _RecordingTtsProvider extends TTSProvider {
  final List<String> spokenLanguages = <String>[];
  final List<String> spokenTexts = <String>[];

  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Future<bool> speak(
    String text, {
    String? languageName,
    String? voice,
    double speed = 1.0,
  }) async {
    spokenTexts.add(text);
    if (languageName != null) {
      spokenLanguages.add(languageName);
    }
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

Map<String, dynamic> _passage({Object? language, bool includeLanguage = true}) {
  return <String, dynamic>{
    'passage': 'A stored listening passage.',
    if (includeLanguage) 'language': language,
    'questions': <Map<String, dynamic>>[
      <String, dynamic>{
        'type': 'mcq',
        'question': 'What was stored?',
        'options': <String>['A passage'],
        'answer': 'A passage',
      },
    ],
  };
}

Widget _host(Widget child, _RecordingTtsProvider tts) {
  return ProviderScope(
    overrides: [ttsProvider.overrideWith(() => tts)],
    child: ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Future<void> _pumpQuiz(
  WidgetTester tester,
  _RecordingTtsProvider tts,
  Map<String, dynamic> passageData,
) async {
  tester.view.physicalSize = const Size(428, 926);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(428, 926));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    _host(ListeningQuizScreen(passageData: passageData), tts),
  );
  await tester.pump();
}

Future<void> _tapPlay(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.play_arrow_rounded));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'listening quiz source does not default a missing language to english',
    () {
      final String source = File(
        'lib/screens/tutor/listening_quiz_screen.dart',
      ).readAsStringSync();

      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains('?? "english"')));
      expect(source, isNot(contains("?? 'English'")));
      expect(source, contains('storedListeningQuizPassageLanguage'));
    },
  );

  test('missing, null, or blank passage language stays unlabeled', () {
    _expectUnlabeled(storedListeningQuizPassageLanguage(null));
    _expectUnlabeled(storedListeningQuizPassageLanguage(''));
    _expectUnlabeled(storedListeningQuizPassageLanguage('   '));
    _expectUnlabeled(storedListeningQuizPassageLanguage(0));
  });

  test('stored yoruba, yo, hausa, or english passage language is kept', () {
    expect(storedListeningQuizPassageLanguage('yoruba'), 'yoruba');
    expect(storedListeningQuizPassageLanguage('yo'), 'yo');
    expect(storedListeningQuizPassageLanguage('hausa'), 'hausa');
    expect(storedListeningQuizPassageLanguage('english'), 'english');
  });

  testWidgets('missing passage language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(includeLanguage: false));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    expect(find.text('english'), findsNothing);
    expect(find.text('English'), findsNothing);
    expect(find.text('yoruba'), findsNothing);
    expect(find.text('yo'), findsNothing);
    expect(find.text('swahili'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('null passage language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: null));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    await _unmount(tester);
  });

  testWidgets('blank passage language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: '   '));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    await _unmount(tester);
  });

  testWidgets('stored yoruba passage language still speaks as yoruba', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: 'yoruba'));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['yoruba']);
    expect(tts.spokenTexts, <String>['A stored listening passage.']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored yo passage language still speaks as yo', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: 'yo'));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['yo']);
    expect(tts.spokenLanguages, isNot(contains('yoruba')));
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored hausa passage language still speaks as hausa', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: 'hausa'));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['hausa']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored english passage language still speaks as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpQuiz(tester, tts, _passage(language: 'english'));
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['english']);
    await _unmount(tester);
  });
}
