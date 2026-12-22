import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDictionary extends LivingDictionaryService {
  _FakeDictionary(this._result);

  final LivingDictionaryListResult _result;
  final List<String?> languages = <String?>[];

  @override
  Future<LivingDictionaryListResult> listEntries({
    String? sourceMediaId,
    String? language,
    String? query,
    String? before,
    int limit = 200,
  }) async {
    languages.add(language);
    return _result;
  }
}

Future<Widget> _app(
  Widget home, {
  Map<String, Object> prefsValues = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(prefs),
      ),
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

Future<void> _pumpMyWords(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'My Words without an explicit language uses a stored non-Yoruba language',
    (tester) async {
      final List<String> seen = <String>[];
      final _FakeDictionary dictionary = _FakeDictionary(
        const LivingDictionaryListResult(entries: []),
      );
      await tester.pumpWidget(
        await _app(
          MyWordsScreen(
            dictionary: dictionary,
            localWords: (String language) {
              seen.add(language);
              return const <LocalVocabulary>[];
            },
          ),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await _pumpMyWords(tester);
      expect(seen, isNotEmpty);
      expect(seen, everyElement('hausa'));
      expect(seen, isNot(contains('yo')));
      expect(dictionary.languages, everyElement('hausa'));
      expect(find.byKey(const Key('my_words_language_missing')), findsNothing);
    },
  );

  testWidgets('missing language does not become yo', (tester) async {
    final List<String> seen = <String>[];
    final _FakeDictionary dictionary = _FakeDictionary(
      const LivingDictionaryListResult(entries: []),
    );
    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          dictionary: dictionary,
          localWords: (String language) {
            seen.add(language);
            return [
              LocalVocabulary(
                id: 'chat:yo-lex-1',
                word: 'ọkọ',
                translation: '',
                language: 'yo',
              ),
            ];
          },
        ),
      ),
    );
    await _pumpMyWords(tester);
    expect(find.byKey(const Key('my_words_language_missing')), findsOneWidget);
    expect(find.text(kMyWordsLanguageMissing), findsOneWidget);
    expect(seen, isEmpty);
    expect(dictionary.languages, isEmpty);
    expect(find.text('ọkọ'), findsNothing);
    expect(find.textContaining('yo'), findsNothing);
  });

  testWidgets('failed language load shows Retry', (tester) async {
    var attempts = 0;
    final List<String> seen = <String>[];
    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
          ),
          localWords: (String language) {
            seen.add(language);
            return const <LocalVocabulary>[];
          },
          loadStoredLanguage: () async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('prefs unavailable');
            }
            return 'igbo';
          },
        ),
      ),
    );
    await _pumpMyWords(tester);
    expect(find.byKey(const Key('my_words_language_error')), findsOneWidget);
    expect(find.text(kMyWordsLanguageLoadFailed), findsOneWidget);
    expect(find.text(kMyWordsLanguageRetry), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(seen, isEmpty);
    await tester.tap(find.byKey(const Key('my_words_language_retry')));
    await _pumpMyWords(tester);
    expect(find.byKey(const Key('my_words_language_error')), findsNothing);
    expect(seen, <String>['igbo']);
    expect(attempts, 2);
  });

  testWidgets('stored yoruba still matches yo saves through VocabularyStore', (
    tester,
  ) async {
    final List<String> seen = <String>[];
    await tester.pumpWidget(
      await _app(
        MyWordsScreen(
          dictionary: _FakeDictionary(
            const LivingDictionaryListResult(entries: []),
          ),
          localWords: (String language) {
            seen.add(language);
            if (!VocabularyStore.sameLearnerLanguage(language, 'yo')) {
              return const <LocalVocabulary>[];
            }
            return [
              LocalVocabulary(
                id: 'chat:yo-lex-1',
                word: 'ọkọ',
                translation: '',
                language: 'yo',
              ),
            ];
          },
        ),
        prefsValues: const {'learning_language': 'yoruba'},
      ),
    );
    await _pumpMyWords(tester);
    expect(seen, everyElement('yoruba'));
    expect(find.text('ọkọ'), findsOneWidget);
  });
}
