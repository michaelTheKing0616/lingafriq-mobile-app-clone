import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/vocabulary/flashcard_review_screen.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/services/chat/chat_room_learning_service.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/services/lexicon_lookup_service.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDictionary extends LivingDictionaryService {
  _FakeDictionary(this._result, {this.error});

  final LivingDictionaryListResult _result;
  final Object? error;

  @override
  Future<LivingDictionaryListResult> listEntries({
    String? sourceMediaId,
    String? language,
    String? query,
    String? before,
    int limit = 200,
  }) async {
    final Object? thrown = error;
    if (thrown != null) throw thrown;
    return _result;
  }
}

Future<Widget> _app(Widget home) async {
  SharedPreferences.setMockInitialValues({'learning_language': 'yoruba'});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(SharedPreferencesProvider(prefs)),
    ],
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory storeDir;

  setUpAll(() async {
    storeDir = Directory.systemTemp.createTempSync('my-words-review-srs-');
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory' ||
          methodCall.method == 'getTemporaryDirectory' ||
          methodCall.method == 'getApplicationSupportDirectory') {
        return storeDir.path;
      }
      return null;
    });
    await LocalDatabaseService().init();
  });

  test('chat save writes the stored lemma into VocabularyStore', () async {
    await LocalDatabaseService().clearAll();

    final service = ChatRoomLearningService(
      languageCode: 'yo',
      learnerUserId: 'learner-1',
    );
    const lookup = LexiconLookupResult(
      kind: LexiconLookupKind.hit,
      surface: 'ọkọ',
      lexeme: VerifiedLexeme(
        lexemeId: 'yo-lex-1',
        language: 'yo',
        verificationStatus: 'expert_reviewed',
        lemma: 'ọkọ',
        standardOrthography: 'ọkọ',
        exampleSentence: null,
        audioUris: [],
        raw: {},
      ),
      resolvedLemma: 'ọkọ',
    );

    await service.saveWordToReview(lookup: lookup);
    final saved = VocabularyStore().getVocabulary('chat:yo-lex-1');
    expect(saved, isNotNull);
    expect(saved!.word, 'ọkọ');
    expect(saved.language, 'yo');
  });

  testWidgets('My Words shows a local chat save', (tester) async {
    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          languageCode: 'yo',
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
          ),
          localWords: (_) => [
            LocalVocabulary(
              id: 'chat:yo-lex-1',
              word: 'ọkọ',
              translation: '',
              language: 'yo',
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('ọkọ'), findsOneWidget);
  });

  testWidgets('My Words empty, error retry, and offline states', (tester) async {
    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          key: const Key('my-words-empty'),
          languageCode: 'yo',
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
          ),
          localWords: (_) => const [],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('No saved word yet.'), findsWidgets);

    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          key: const Key('my-words-error'),
          languageCode: 'yo',
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
            error: Exception('server failed'),
          ),
          localWords: (_) => const [],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('The word list did not open.'), findsWidgets);
    expect(find.text('Try Again'), findsWidgets);

    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          key: const Key('my-words-offline'),
          languageCode: 'yo',
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
            error: Exception('SocketException: network'),
          ),
          localWords: (_) => const [],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('You\'re offline'), findsOneWidget);
  });

  testWidgets('Review loads due words from VocabularyStore only', (tester) async {
    await tester.pumpWidget(
      await _app(
        FlashcardReviewScreen(
          words: const [],
          language: 'yo',
          loadDueFromStore: true,
          dueWordsResolver: (_) => [
            LocalVocabulary(
              id: 'chat:yo-lex-1',
              word: 'ọkọ',
              translation: '',
              language: 'yo',
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('ọkọ'), findsOneWidget);
  });

  testWidgets('Review empty state uses existing copy', (tester) async {
    await tester.pumpWidget(
      await _app(
        const FlashcardReviewScreen(
          words: [],
          language: 'yo',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('No review is saved.'), findsWidgets);
  });

  test('yoruba chat save is due for Words review language yo', () async {
    await LocalDatabaseService().clearAll();
    final service = ChatRoomLearningService(
      languageCode: 'yoruba',
      learnerUserId: 'learner-yoruba',
    );
    const lookup = LexiconLookupResult(
      kind: LexiconLookupKind.hit,
      surface: 'ọkọ',
      lexeme: VerifiedLexeme(
        lexemeId: 'yo-lex-yoruba',
        language: 'yoruba',
        verificationStatus: 'expert_reviewed',
        lemma: 'ọkọ',
        standardOrthography: 'ọkọ',
        exampleSentence: null,
        audioUris: [],
        raw: {},
      ),
      resolvedLemma: 'ọkọ',
    );
    await service.saveWordToReview(lookup: lookup);
    final due = VocabularyStore().getWordsDueForReview('yo');
    expect(due.map((word) => word.word), contains('ọkọ'));
    final mine = VocabularyStore().getVocabularyByLanguage('yo');
    expect(mine.map((word) => word.word), contains('ọkọ'));
  });
}
