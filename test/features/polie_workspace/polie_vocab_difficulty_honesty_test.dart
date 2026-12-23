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
import 'package:lingafriq/models/vocabulary_progress_model.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _VocabHonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  Object? difficulty = _omit;
  String word = 'ọjà';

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
    if (statusCode != 200) {
      return ResponseBody.fromString(
        '{"error":"vocab load failed"}',
        statusCode,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    final Map<String, dynamic> card = <String, dynamic>{
      'word': word,
      'pronunciation': '/ɔ.dʒa/',
      'part_of_speech': 'noun',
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
    if (!identical(difficulty, _omit)) {
      card['difficulty'] = difficulty;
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

late _VocabHonestyAdapter _adapter;

Map<String, dynamic> _cardJson({Object? difficulty = _omit}) {
  final Map<String, dynamic> json = <String, dynamic>{
    'word': 'ọjà',
    'pronunciation': '/ɔ.dʒa/',
    'part_of_speech': 'noun',
    'english': 'market',
    'example': <String, String>{
      'target': 'Mo lọ sí ọjà.',
      'english': 'I went to the market.',
    },
    'memory_peg': 'A market stall at dawn.',
    'cultural_note': null,
    'related_words': <dynamic>[],
  };
  if (!identical(difficulty, _omit)) {
    json['difficulty'] = difficulty;
  }
  return json;
}

void _expectUnlabeled(String difficulty) {
  expect(difficulty, isEmpty);
  expect(difficulty, isNot('beginner'));
  expect(difficulty, isNot('Beginner'));
  expect(difficulty, isNot('BEGINNER'));
  expect(difficulty, isNot('A1'));
  expect(difficulty, isNot('pending'));
  expect(difficulty, isNot('Unknown'));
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
    _adapter = _VocabHonestyAdapter();
  });

  test('missing, null, or blank vocab difficulty stays unlabeled', () {
    _expectUnlabeled(
      VocabPayload.fromJson(_cardJson(), 'fallback').difficulty,
    );
    _expectUnlabeled(
      VocabPayload.fromJson(_cardJson(difficulty: null), 'fallback').difficulty,
    );
    _expectUnlabeled(
      VocabPayload.fromJson(_cardJson(difficulty: ''), 'fallback').difficulty,
    );
    _expectUnlabeled(
      VocabPayload.fromJson(_cardJson(difficulty: '   '), 'fallback').difficulty,
    );
    _expectUnlabeled(storedPolieVocabDifficulty(null));
    _expectUnlabeled(storedPolieVocabDifficulty(''));
    _expectUnlabeled(storedPolieVocabDifficulty('   '));
  });

  test('stored beginner, intermediate, or advanced still loads', () {
    expect(
      VocabPayload.fromJson(_cardJson(difficulty: 'beginner'), 'fallback')
          .difficulty,
      'beginner',
    );
    expect(
      VocabPayload.fromJson(_cardJson(difficulty: 'intermediate'), 'fallback')
          .difficulty,
      'intermediate',
    );
    expect(
      VocabPayload.fromJson(_cardJson(difficulty: 'advanced'), 'fallback')
          .difficulty,
      'advanced',
    );
  });

  test('saving a vocab card does not write beginner when difficulty was missing',
      () {
    final VocabPayload missing = VocabPayload.fromJson(_cardJson(), 'fallback');
    final VocabularyWord savedMissing =
        buildVocabularyWord(missing, 'Hausa') as VocabularyWord;
    expect(savedMissing.metadata?['difficulty'], isNot('beginner'));
    expect(
      savedMissing.metadata == null ||
          !savedMissing.metadata!.containsKey('difficulty') ||
          (savedMissing.metadata!['difficulty'] as String).trim().isEmpty,
      isTrue,
    );

    final VocabPayload storedBeginner = VocabPayload.fromJson(
      _cardJson(difficulty: 'beginner'),
      'fallback',
    );
    final VocabularyWord savedBeginner =
        buildVocabularyWord(storedBeginner, 'Hausa') as VocabularyWord;
    expect(savedBeginner.metadata?['difficulty'], 'beginner');
  });

  test('vocab card line omits difficulty when it is missing', () {
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: ''),
      'NOUN',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: '   '),
      'NOUN',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: ''),
      isNot(contains('·')),
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: ''),
      isNot(contains('BEGINNER')),
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: 'beginner'),
      'NOUN · BEGINNER',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: 'intermediate'),
      'NOUN · INTERMEDIATE',
    );
    expect(
      polieVocabCardMetaLine(partOfSpeech: 'noun', difficulty: 'advanced'),
      'NOUN · ADVANCED',
    );
  });

  test('unused fallback vocab payload keeps missing difficulty unlabeled', () {
    _expectUnlabeled(fallbackVocabPayload('Yoruba').difficulty);
    _expectUnlabeled(fallbackVocabPayload('Igbo').difficulty);
    _expectUnlabeled(fallbackVocabPayload('Swahili').difficulty);
    _expectUnlabeled(fallbackVocabPayload('Hausa').difficulty);
  });

  test('vocab difficulty source does not invent beginner', () {
    final String models = File(
      'lib/features/polie_workspace/polie_workspace_models_tail.dart',
    ).readAsStringSync();
    final String vocab = File(
      'lib/features/polie_workspace/mode_surface/polie_workspace_mode_vocab.dart',
    ).readAsStringSync();
    final String handlers = File(
      'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_3.dart',
    ).readAsStringSync();

    expect(models, isNot(contains("polieJsonField(json, 'difficulty', 'beginner')")));
    expect(models, isNot(contains("fallback: 'beginner'")));
    expect(models, isNot(contains("difficulty: 'beginner'")));
    expect(vocab, contains('polieVocabCardMetaLine'));
    expect(
      vocab,
      isNot(
        contains(
          "'\${a.vocabCard!.partOfSpeech.toUpperCase()} · \${a.vocabCard!.difficulty.toUpperCase()}'",
        ),
      ),
    );
    expect(handlers, isNot(contains('fallbackVocabPayload')));
  });

  testWidgets(
    'missing vocab difficulty stays unlabeled on the revealed card',
    (WidgetTester tester) async {
      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));

      expect(find.text('ọjà'), findsWidgets);
      await _revealVocabCard(tester);

      expect(find.text('NOUN'), findsWidgets);
      expect(find.text('NOUN · BEGINNER'), findsNothing);
      expect(find.text('BEGINNER'), findsNothing);
      expect(find.textContaining('· BEGINNER'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored beginner still shows on the revealed vocab card',
    (WidgetTester tester) async {
      _adapter.difficulty = 'beginner';

      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));

      expect(find.text('ọjà'), findsWidgets);
      await _revealVocabCard(tester);

      expect(find.text('NOUN · BEGINNER'), findsWidgets);
      await _unmount(tester);
    },
  );
}
