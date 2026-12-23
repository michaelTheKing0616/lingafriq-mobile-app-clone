import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_screen_widget.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _VocabWordPosAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  Object? word = 'ọjà';
  Object? partOfSpeech = 'noun';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final Map<String, dynamic> card = <String, dynamic>{
      'pronunciation': '/ɔ.dʒa/',
      'english': 'market',
      'example': <String, String>{
        'target': 'Mo lọ sí ọjà.',
        'english': 'I went to the market.',
      },
      'memory_peg': 'A market stall at dawn.',
      'cultural_note': null,
      'related_words': <Map<String, String>>[
        <String, String>{'word': 'ọjà tuntun', 'relationship': 'related'},
      ],
    };
    if (!identical(word, _omit)) {
      card['word'] = word;
    }
    if (!identical(partOfSpeech, _omit)) {
      card['part_of_speech'] = partOfSpeech;
    }
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{'content': jsonEncode(card)}),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const Object _omit = Object();

late _VocabWordPosAdapter _adapter;

Map<String, dynamic> _cardJson({
  Object? word = 'ọjà',
  Object? partOfSpeech = 'noun',
}) {
  final Map<String, dynamic> json = <String, dynamic>{
    'pronunciation': '/ɔ.dʒa/',
    'english': 'market',
    'example': <String, String>{
      'target': 'Mo lọ sí ọjà.',
      'english': 'I went to the market.',
    },
    'memory_peg': 'A market stall at dawn.',
    'cultural_note': null,
    'related_words': <dynamic>[],
  };
  if (!identical(word, _omit)) {
    json['word'] = word;
  }
  if (!identical(partOfSpeech, _omit)) {
    json['part_of_speech'] = partOfSpeech;
  }
  return json;
}

void _expectUnlabeledWord(String word) {
  expect(word, isEmpty);
  expect(word, isNot('New word'));
  expect(word, isNot('new word'));
  expect(word, isNot('Unknown'));
  expect(word, isNot('word'));
  expect(word, isNot('ẹ̀kọ́'));
}

void _expectUnlabeledPartOfSpeech(String partOfSpeech) {
  expect(partOfSpeech, isEmpty);
  expect(partOfSpeech, isNot('word'));
  expect(partOfSpeech, isNot('Word'));
  expect(partOfSpeech, isNot('WORD'));
  expect(partOfSpeech, isNot('Unknown'));
  expect(partOfSpeech, isNot('noun'));
}

Widget _host() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test/',
      validateStatus: (int? status) => true,
    ),
  );
  dio.httpClientAdapter = _adapter;
  return ProviderScope(
    overrides: [
      client.overrideWithValue(dio),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PolieWorkspaceScreen(
            sourceLanguage: 'Hausa',
            targetLanguage: 'Hausa',
            initialMode: PolieMode.vocab,
          ),
        );
      },
    ),
  );
}

Future<void> _pumpVocab(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  tester.takeException();
}

Future<void> _revealVocabCard(WidgetTester tester) async {
  await _pumpUntil(tester, find.text('Tap to reveal'));
  expect(find.text('Tap to reveal'), findsWidgets);
  await tester.ensureVisible(find.text('Tap to reveal'));
  await tester.pump();
  await tester.tap(find.text('Tap to reveal'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _VocabWordPosAdapter();
  });

  test('missing, null, or blank vocab word stays unlabeled', () {
    _expectUnlabeledWord(
      VocabPayload.fromJson(_cardJson(word: _omit), 'New word').word,
    );
    _expectUnlabeledWord(
      VocabPayload.fromJson(_cardJson(word: null), 'New word').word,
    );
    _expectUnlabeledWord(
      VocabPayload.fromJson(_cardJson(word: ''), 'New word').word,
    );
    _expectUnlabeledWord(
      VocabPayload.fromJson(_cardJson(word: '   '), 'New word').word,
    );
    _expectUnlabeledWord(storedPolieVocabText(null));
    _expectUnlabeledWord(storedPolieVocabText(''));
    _expectUnlabeledWord(storedPolieVocabText('   '));
  });

  test('stored vocab word still loads', () {
    expect(
      VocabPayload.fromJson(_cardJson(word: 'ọjà'), 'New word').word,
      'ọjà',
    );
    expect(
      VocabPayload.fromJson(_cardJson(word: 'New word'), 'fallback').word,
      'New word',
    );
  });

  test('missing, null, or blank vocab part of speech stays unlabeled', () {
    _expectUnlabeledPartOfSpeech(
      VocabPayload.fromJson(_cardJson(partOfSpeech: _omit), 'fallback')
          .partOfSpeech,
    );
    _expectUnlabeledPartOfSpeech(
      VocabPayload.fromJson(_cardJson(partOfSpeech: null), 'fallback')
          .partOfSpeech,
    );
    _expectUnlabeledPartOfSpeech(
      VocabPayload.fromJson(_cardJson(partOfSpeech: ''), 'fallback')
          .partOfSpeech,
    );
    _expectUnlabeledPartOfSpeech(
      VocabPayload.fromJson(_cardJson(partOfSpeech: '   '), 'fallback')
          .partOfSpeech,
    );
  });

  test('stored vocab part of speech still loads', () {
    expect(
      VocabPayload.fromJson(_cardJson(partOfSpeech: 'noun'), 'fallback')
          .partOfSpeech,
      'noun',
    );
    expect(
      VocabPayload.fromJson(_cardJson(partOfSpeech: 'verb'), 'fallback')
          .partOfSpeech,
      'verb',
    );
    expect(
      VocabPayload.fromJson(_cardJson(partOfSpeech: 'word'), 'fallback')
          .partOfSpeech,
      'word',
    );
  });

  test('vocab card line omits missing part of speech', () {
    expect(
      polieVocabCardMetaLine(partOfSpeech: '', difficulty: ''),
      isEmpty,
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: '', difficulty: 'beginner'),
      'BEGINNER',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: ''),
      'NOUN',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: '', difficulty: ''),
      isNot(contains('WORD')),
    );
  });

  test('unused fallback vocab payload is not wired into vocab loading', () {
    final String handlers = File(
      'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_3.dart',
    ).readAsStringSync();
    expect(handlers, isNot(contains('fallbackVocabPayload')));
  });

  test('vocab parse source does not invent word or part of speech', () {
    final String models = File(
      'lib/features/polie_workspace/polie_workspace_models_tail.dart',
    ).readAsStringSync();
    expect(models, isNot(contains("fallback: 'New word'")));
    expect(models, isNot(contains("polieJsonField(json, 'word', fallback)")));
    expect(models, isNot(contains("polieJsonField(json, 'part_of_speech', 'word')")));
    expect(models, isNot(contains("fallback: 'word'")));
  });

  testWidgets(
    'missing vocab part of speech stays unlabeled on the revealed card',
    (WidgetTester tester) async {
      _adapter.partOfSpeech = _omit;

      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));

      expect(find.text('ọjà'), findsWidgets);
      await _revealVocabCard(tester);

      expect(find.text('WORD'), findsNothing);
      expect(find.text('NOUN'), findsNothing);
      expect(find.text('NOUN · BEGINNER'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored noun still shows on the revealed vocab card',
    (WidgetTester tester) async {
      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));

      expect(find.text('ọjà'), findsWidgets);
      await _revealVocabCard(tester);

      expect(find.text('NOUN'), findsWidgets);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing vocab word is not shown as New word',
    (WidgetTester tester) async {
      _adapter.word = _omit;

      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('Next Word'));

      expect(find.text('New word'), findsNothing);
      expect(find.text('ẹ̀kọ́'), findsNothing);
      await _unmount(tester);
    },
  );
}
