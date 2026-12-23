import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/screens/vocabulary/vocabulary_screen.dart';
import 'package:lingafriq/services/vocabulary/vocabulary_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _SeededVocabularyService extends VocabularyService {
  _SeededVocabularyService(super.ref, this.words);

  final List<VocabWord> words;

  @override
  List<VocabWord> get allWords => List<VocabWord>.from(words);

  @override
  List<VocabWord> getWordsByLanguage(String language) {
    return words
        .where(
          (VocabWord word) =>
              word.language.toLowerCase() == language.toLowerCase(),
        )
        .toList();
  }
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

VocabWord _word({
  required String language,
  String word = 'ọjà',
  String translation = 'market',
}) {
  return VocabWord(
    id: 'word-1',
    word: word,
    language: language,
    translation: translation,
    audioUrl: '',
  );
}

Widget _host({
  required Widget child,
  required _RecordingTtsProvider tts,
  required List<VocabWord> words,
}) {
  return ProviderScope(
    overrides: [
      ttsProvider.overrideWith(() => tts),
      vocabularyServiceProvider.overrideWith(
        (Ref ref) => _SeededVocabularyService(ref, words),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(800, 1400),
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

void _drainLayoutExceptions(WidgetTester tester) {
  Object? exception = tester.takeException();
  while (exception != null) {
    final String message = exception.toString();
    final bool isKnownLayoutIssue =
        message.contains('ListTile background color or ink splashes') ||
        message.contains('A RenderFlex overflowed') ||
        message.contains('Multiple exceptions');
    if (!isKnownLayoutIssue) {
      fail('Unexpected exception: $exception');
    }
    exception = tester.takeException();
  }
}

Future<void> _pumpVocabulary(
  WidgetTester tester, {
  required _RecordingTtsProvider tts,
  required List<VocabWord> words,
  String? screenLanguage,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    _host(
      child: VocabularyScreen(language: screenLanguage),
      tts: tts,
      words: words,
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  _drainLayoutExceptions(tester);
}

Future<void> _tapPlay(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.volume_up));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  _drainLayoutExceptions(tester);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  _drainLayoutExceptions(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('vocabulary source does not default a missing language to english', () {
    final String source = File(
      'lib/screens/vocabulary/vocabulary_screen.dart',
    ).readAsStringSync();

    expect(source, isNot(contains("?? 'english'")));
    expect(source, isNot(contains('?? "english"')));
    expect(source, isNot(contains("?? 'English'")));
    expect(source, contains('storedVocabularySpeakLanguage'));
  });

  test('missing, null, or blank vocabulary language stays unlabeled', () {
    _expectUnlabeled(storedVocabularySpeakLanguage(null));
    _expectUnlabeled(storedVocabularySpeakLanguage(''));
    _expectUnlabeled(storedVocabularySpeakLanguage('   '));
    _expectUnlabeled(storedVocabularySpeakLanguage(0));
  });

  test('stored yoruba, yo, hausa, or english vocabulary language is kept', () {
    expect(storedVocabularySpeakLanguage('yoruba'), 'yoruba');
    expect(storedVocabularySpeakLanguage('yo'), 'yo');
    expect(storedVocabularySpeakLanguage('hausa'), 'hausa');
    expect(storedVocabularySpeakLanguage('english'), 'english');
  });

  testWidgets('missing vocabulary language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: '')],
    );
    expect(find.text('ọjà'), findsOneWidget);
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

  testWidgets('blank vocabulary language is not spoken as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: '   ')],
    );
    expect(find.text('ọjà'), findsOneWidget);
    await _tapPlay(tester);

    expect(tts.spokenLanguages, isEmpty);
    expect(tts.spokenTexts, isEmpty);
    await _unmount(tester);
  });

  testWidgets('stored yoruba vocabulary language still speaks as yoruba', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: 'yoruba')],
    );
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['yoruba']);
    expect(tts.spokenTexts, <String>['ọjà']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored yo vocabulary language still speaks as yo', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: 'yo')],
    );
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['yo']);
    expect(tts.spokenLanguages, isNot(contains('yoruba')));
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored hausa vocabulary language still speaks as hausa', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: 'hausa', word: 'kasuwa')],
    );
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['hausa']);
    expect(tts.spokenTexts, <String>['kasuwa']);
    expect(tts.spokenLanguages, isNot(contains('english')));
    await _unmount(tester);
  });

  testWidgets('stored english vocabulary language still speaks as english', (
    WidgetTester tester,
  ) async {
    final _RecordingTtsProvider tts = _RecordingTtsProvider();
    await _pumpVocabulary(
      tester,
      tts: tts,
      words: <VocabWord>[_word(language: 'english', word: 'market')],
    );
    await _tapPlay(tester);

    expect(tts.spokenLanguages, <String>['english']);
    expect(tts.spokenTexts, <String>['market']);
    await _unmount(tester);
  });
}
