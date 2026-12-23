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

class _SilentTtsProvider extends TTSProvider {
  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Future<bool> speak(
    String text, {
    String? languageName,
    String? voice,
    double speed = 1.0,
  }) async {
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

void _expectUnlabeled(String? partOfSpeech) {
  expect(partOfSpeech, anyOf(isNull, isEmpty));
  expect(partOfSpeech, isNot('unknown'));
  expect(partOfSpeech, isNot('Unknown'));
  expect(partOfSpeech, isNot('UNKNOWN'));
  expect(partOfSpeech, isNot('pending'));
  expect(partOfSpeech, isNot('0'));
  expect(partOfSpeech, isNot('Classroom'));
  expect(partOfSpeech, isNot('Community classroom'));
  expect(partOfSpeech, isNot('General'));
  expect(partOfSpeech, isNot('Learner'));
  expect(partOfSpeech, isNot('User'));
  expect(partOfSpeech, isNot('Yoruba'));
  expect(partOfSpeech, isNot('yo'));
  expect(partOfSpeech, isNot('English'));
  expect(partOfSpeech, isNot('swahili'));
  expect(partOfSpeech, isNot('Participant'));
}

Map<String, dynamic> _storedWordJson({Object? partOfSpeech = _omit}) {
  final Map<String, dynamic> json = <String, dynamic>{
    'id': 'word-1',
    'word': 'ọjà',
    'language': 'yoruba',
    'translation': 'market',
    'exampleSentences': <String>[],
    'collocations': <String>[],
    'frequencyRank': 1000,
    'tags': <String>[],
    'addedAt': DateTime.utc(2026, 1, 1).toIso8601String(),
    'ease': 2.5,
    'repetitions': 0,
    'intervalDays': 1,
    'nextReview': DateTime.utc(2026, 1, 2).toIso8601String(),
    'masteryLevel': 0,
  };
  if (!identical(partOfSpeech, _omit)) {
    json['partOfSpeech'] = partOfSpeech;
  }
  return json;
}

const Object _omit = Object();

VocabWord _word({String? partOfSpeech}) {
  return VocabWord(
    id: 'word-1',
    word: 'ọjà',
    language: 'yoruba',
    translation: 'market',
    audioUrl: '',
    partOfSpeech: partOfSpeech,
  );
}

Widget _host({
  required Widget child,
  required List<VocabWord> words,
}) {
  return ProviderScope(
    overrides: [
      ttsProvider.overrideWith(() => _SilentTtsProvider()),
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
  required List<VocabWord> words,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    _host(
      child: const VocabularyScreen(),
      words: words,
    ),
  );
  await tester.pump();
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

  test('vocabulary service source does not invent unknown for part of speech', () {
    final String source = File(
      'lib/services/vocabulary/vocabulary_service.dart',
    ).readAsStringSync();

    expect(source, isNot(contains("?? 'unknown'")));
    expect(source, isNot(contains('?? "unknown"')));
    expect(source, isNot(contains("this.partOfSpeech = 'unknown'")));
    expect(source, isNot(contains('this.partOfSpeech = "unknown"')));
    expect(source, isNot(contains("partOfSpeech ?? 'unknown'")));
    expect(source, isNot(contains("?? 'Unknown'")));
    expect(source, contains('storedVocabularyPartOfSpeech'));
  });

  test('missing, null, or blank part of speech stays unlabeled', () {
    _expectUnlabeled(storedVocabularyPartOfSpeech(null));
    _expectUnlabeled(storedVocabularyPartOfSpeech(''));
    _expectUnlabeled(storedVocabularyPartOfSpeech('   '));
    _expectUnlabeled(storedVocabularyPartOfSpeech(0));
    _expectUnlabeled(storedVocabularyPartOfSpeech('unknown'));
    _expectUnlabeled(storedVocabularyPartOfSpeech('Unknown'));
  });

  test('stored noun, verb, or adjective part of speech is kept', () {
    expect(storedVocabularyPartOfSpeech('noun'), 'noun');
    expect(storedVocabularyPartOfSpeech('verb'), 'verb');
    expect(storedVocabularyPartOfSpeech('adjective'), 'adjective');
    expect(storedVocabularyPartOfSpeech('  noun  '), 'noun');
  });

  test('VocabWord constructor leaves a missing part of speech unlabeled', () {
    _expectUnlabeled(_word().partOfSpeech);
    _expectUnlabeled(_word(partOfSpeech: '').partOfSpeech);
    _expectUnlabeled(_word(partOfSpeech: '   ').partOfSpeech);
    _expectUnlabeled(_word(partOfSpeech: 'unknown').partOfSpeech);
    expect(_word(partOfSpeech: 'noun').partOfSpeech, 'noun');
  });

  test('fromJson leaves missing, null, or blank part of speech unlabeled', () {
    _expectUnlabeled(VocabWord.fromJson(_storedWordJson()).partOfSpeech);
    _expectUnlabeled(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: null)).partOfSpeech,
    );
    _expectUnlabeled(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: '')).partOfSpeech,
    );
    _expectUnlabeled(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: '   ')).partOfSpeech,
    );
    _expectUnlabeled(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: 'unknown')).partOfSpeech,
    );
  });

  test('fromJson keeps a stored noun, verb, or adjective', () {
    expect(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: 'noun')).partOfSpeech,
      'noun',
    );
    expect(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: 'verb')).partOfSpeech,
      'verb',
    );
    expect(
      VocabWord.fromJson(_storedWordJson(partOfSpeech: 'adjective')).partOfSpeech,
      'adjective',
    );
  });

  test('toJson does not store unknown for a missing part of speech', () {
    final Map<String, dynamic> json = _word().toJson();
    expect(json['partOfSpeech'], isNot('unknown'));
    expect(json['partOfSpeech'], isNot('Unknown'));
    _expectUnlabeled(json['partOfSpeech'] as String?);
    expect(_word(partOfSpeech: 'verb').toJson()['partOfSpeech'], 'verb');
  });

  testWidgets('missing part of speech is not shown as unknown', (
    WidgetTester tester,
  ) async {
    await _pumpVocabulary(
      tester,
      words: <VocabWord>[_word()],
    );
    expect(find.text('ọjà'), findsOneWidget);
    expect(find.text('unknown'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('UNKNOWN'), findsNothing);
    await tester.tap(find.text('ọjà'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    _drainLayoutExceptions(tester);
    expect(find.text('unknown'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('noun'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored noun part of speech still displays as noun', (
    WidgetTester tester,
  ) async {
    await _pumpVocabulary(
      tester,
      words: <VocabWord>[_word(partOfSpeech: 'noun')],
    );
    expect(find.text('ọjà'), findsOneWidget);
    expect(find.text('noun'), findsOneWidget);
    expect(find.text('unknown'), findsNothing);
    await tester.tap(find.text('ọjà'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    _drainLayoutExceptions(tester);
    expect(find.text('noun'), findsWidgets);
    expect(find.text('unknown'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored verb part of speech still displays as verb', (
    WidgetTester tester,
  ) async {
    await _pumpVocabulary(
      tester,
      words: <VocabWord>[_word(partOfSpeech: 'verb')],
    );
    expect(find.text('verb'), findsOneWidget);
    expect(find.text('unknown'), findsNothing);
    await _unmount(tester);
  });
}
