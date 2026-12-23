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

class _VocabDashHonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  bool omitOptionalFields = false;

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
      'word': 'ọjà',
      'part_of_speech': 'noun',
      'cultural_note': null,
      'related_words': <dynamic>[],
    };
    if (!omitOptionalFields) {
      card['pronunciation'] = '/ɔ.dʒa/';
      card['english'] = 'market';
      card['example'] = <String, String>{
        'target': 'Mo lọ sí ọjà.',
        'english': 'I went to the market.',
      };
      card['memory_peg'] = 'A market stall at dawn.';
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

late _VocabDashHonestyAdapter _adapter;

const Object _omit = Object();

Map<String, dynamic> _cardJson({
  Object? pronunciation = '/ɔ.dʒa/',
  Object? english = 'market',
  Object? exampleTarget = 'Mo lọ sí ọjà.',
  Object? exampleEnglish = 'I went to the market.',
  Object? memoryPeg = 'A market stall at dawn.',
}) {
  final Map<String, dynamic> json = <String, dynamic>{
    'word': 'ọjà',
    'part_of_speech': 'noun',
    'cultural_note': null,
    'related_words': <dynamic>[],
  };
  if (!identical(pronunciation, _omit)) {
    json['pronunciation'] = pronunciation;
  }
  if (!identical(english, _omit)) {
    json['english'] = english;
  }
  if (!identical(exampleTarget, _omit) || !identical(exampleEnglish, _omit)) {
    final Map<String, dynamic> example = <String, dynamic>{};
    if (!identical(exampleTarget, _omit)) {
      example['target'] = exampleTarget;
    }
    if (!identical(exampleEnglish, _omit)) {
      example['english'] = exampleEnglish;
    }
    json['example'] = example;
  }
  if (!identical(memoryPeg, _omit)) {
    json['memory_peg'] = memoryPeg;
  }
  return json;
}

void _expectUnlabeledField(String value) {
  expect(value, isEmpty);
  expect(value, isNot('-'));
  expect(value, isNot('--'));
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

Future<void> _revealVocabCard(WidgetTester tester) async {
  await _pumpUntil(tester, find.text('Tap to reveal'));
  await tester.ensureVisible(find.text('Tap to reveal'));
  await tester.pump();
  await tester.tap(find.text('Tap to reveal'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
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
    _adapter = _VocabDashHonestyAdapter();
  });

  test('missing, null, or blank optional vocab fields stay unlabeled', () {
    for (final Object? pronunciation in <Object?>[
      _omit,
      null,
      '',
      '   ',
      '-',
    ]) {
      _expectUnlabeledField(
        VocabPayload.fromJson(
          _cardJson(pronunciation: pronunciation),
          'fallback',
        ).pronunciation,
      );
    }
    for (final Object? english in <Object?>[_omit, null, '', '-']) {
      _expectUnlabeledField(
        VocabPayload.fromJson(_cardJson(english: english), 'fallback').english,
      );
    }
    for (final Object? memoryPeg in <Object?>[_omit, null, '', '-']) {
      _expectUnlabeledField(
        VocabPayload.fromJson(_cardJson(memoryPeg: memoryPeg), 'fallback')
            .memoryPeg,
      );
    }
    final VocabPayload noExample = VocabPayload.fromJson(
      _cardJson(exampleTarget: _omit, exampleEnglish: _omit),
      'fallback',
    );
    _expectUnlabeledField(noExample.example.target);
    _expectUnlabeledField(noExample.example.english);
    final VocabPayload dashExample = VocabPayload.fromJson(
      _cardJson(exampleTarget: '-', exampleEnglish: '-'),
      'fallback',
    );
    _expectUnlabeledField(dashExample.example.target);
    _expectUnlabeledField(dashExample.example.english);
  });

  test('stored optional vocab fields still load', () {
    final VocabPayload payload = VocabPayload.fromJson(_cardJson(), 'fallback');
    expect(payload.pronunciation, '/ɔ.dʒa/');
    expect(payload.english, 'market');
    expect(payload.example.target, 'Mo lọ sí ọjà.');
    expect(payload.example.english, 'I went to the market.');
    expect(payload.memoryPeg, 'A market stall at dawn.');
  });

  test('vocab parse source does not invent dash placeholders', () {
    final String models = File(
      'lib/features/polie_workspace/polie_workspace_models_tail.dart',
    ).readAsStringSync();
    final String vocab = File(
      'lib/features/polie_workspace/mode_surface/polie_workspace_mode_vocab.dart',
    ).readAsStringSync();

    expect(models, isNot(contains("polieJsonField(json, 'pronunciation', '-')")));
    expect(models, isNot(contains("polieJsonField(json, 'english', '-')")));
    expect(models, isNot(contains("polieJsonField(json, 'memory_peg', '-')")));
    expect(models, isNot(contains("polieJsonField(ex, 'target', '-')")));
    expect(models, isNot(contains("polieJsonField(ex, 'english', '-')")));
    expect(vocab, isNot(contains("vocabSrsChoice ?? '-'")));
    expect(vocab, isNot(contains('Last SRS choice: -')));
  });

  testWidgets(
    'missing optional vocab fields do not show dashes on the revealed card',
    (WidgetTester tester) async {
      _adapter.omitOptionalFields = true;

      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));
      await _revealVocabCard(tester);

      expect(find.text('-'), findsNothing);
      expect(find.textContaining('Memory Peg\n-'), findsNothing);
      expect(find.text('/ɔ.dʒa/'), findsNothing);
      expect(find.text('market'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored pronunciation and memory peg still show on the revealed card',
    (WidgetTester tester) async {
      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));
      await _revealVocabCard(tester);

      expect(find.text('/ɔ.dʒa/'), findsWidgets);
      expect(find.textContaining('A market stall at dawn.'), findsWidgets);
      await _unmount(tester);
    },
  );

  testWidgets(
    'last SRS choice omits placeholder dash before a choice is made',
    (WidgetTester tester) async {
      await _pumpVocab(tester);
      await _pumpUntil(tester, find.text('ọjà'));

      expect(find.textContaining('Last SRS choice'), findsNothing);
      expect(find.textContaining('Last SRS choice: -'), findsNothing);
      await _unmount(tester);
    },
  );
}