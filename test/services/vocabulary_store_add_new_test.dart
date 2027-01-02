import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';

LocalVocabulary _row(String word, {String language = 'yoruba'}) =>
    LocalVocabulary(
      id: VocabularyStore.stableId('pack', language, word),
      word: word,
      translation: 'meaning',
      language: language,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final VocabularyStore store = VocabularyStore();

  setUpAll(() async {
    final Directory dir = Directory.systemTemp.createTempSync('add-new-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async => dir.path,
        );
    await LocalDatabaseService().init();
  });

  setUp(() => LocalDatabaseService().clearAll());

  test('new words become due for review once', () async {
    final List<LocalVocabulary> batch = <LocalVocabulary>[
      _row('ilé'),
      _row(' Ile\u0301 '),
      _row('ilè'),
      _row('  '),
    ];
    expect(await store.addNewWords(batch), 2);
    expect(await store.addNewWords(batch), 0);
    expect(store.getWordsDueForReview('yo'), hasLength(2));
  });

  test('a saved word keeps its progress under another language name', () async {
    await store.addWord(
      LocalVocabulary(
        id: 'older',
        word: 'bàbá',
        translation: 'dad',
        language: 'yo',
        interval: 6,
      ),
    );
    expect(await store.addNewWords(<LocalVocabulary>[_row('Bàbá')]), 0);
    expect(store.findWord('yoruba', 'bàbá')!.interval, 6);
    expect(
      await store.addNewWords(<LocalVocabulary>[
        _row('bàbá', language: 'hausa'),
      ]),
      1,
    );
  });
}
