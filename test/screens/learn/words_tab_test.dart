import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/learn/words_tab.dart';
import 'package:lingafriq/screens/lens/lens_results_lexicon_link.dart';
import 'package:lingafriq/screens/review/gamified_review_screen.dart';
import 'package:lingafriq/screens/village/contribute_hub.dart';
import 'package:lingafriq/screens/village/verify_queue_screen.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/widgets/word_card_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

VerifiedLexeme _fixtureLexeme() {
  final fixturePath = File(
    'test/content/fixtures/lexeme_yo_oko.json',
  ).absolute.path;
  final fixture =
      jsonDecode(File(fixturePath).readAsStringSync()) as Map<String, dynamic>;
  return VerifiedLexeme.fromApiJson({
    'lexeme_id': fixture['id'],
    'language': 'yo',
    'verification_status': 'expert_reviewed',
    'entry': fixture,
  });
}

Future<Widget> _app(
  Widget home, {
  Map<String, Object> prefsValues = const {'learning_language': 'yoruba'},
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WordsTab', () {
    testWidgets('My Words entry invokes navigation hook', (tester) async {
      var openedMyWords = false;
      await tester.pumpWidget(
        await _app(
          WordsTab(
            dueWordsCount: (_) => 0,
            onMyWordsTap: () => openedMyWords = true,
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('learn_words_my_words')));
      expect(openedMyWords, isTrue);
    });

    testWidgets('Review Rush entry invokes navigation hook', (tester) async {
      var openedRush = false;
      await tester.pumpWidget(
        await _app(
          WordsTab(dueWordsCount: (_) => 0, onRushTap: () => openedRush = true),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('learn_words_review_rush')));
      expect(openedRush, isTrue);
    });

    testWidgets('Review shows snackbar when nothing due', (tester) async {
      await tester.pumpWidget(
        await _app(
          WordsTab(
            languageCode: 'yo',
            dueWordsCount: (_) => 0,
            dueWordsForReview: (_) => const [],
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('learn_words_review')));
      await tester.pumpAndSettle();
      expect(find.text(kLearnWordsReviewEmpty), findsWidgets);
    });

    testWidgets(
      'stored non-Yoruba language opens Words review for that language',
      (tester) async {
        final seen = <String>[];
        await tester.pumpWidget(
          await _app(
            WordsTab(
              dueWordsCount: (language) {
                seen.add(language);
                return 0;
              },
              dueWordsForReview: (language) {
                seen.add(language);
                return const [];
              },
            ),
            prefsValues: const {'learning_language': 'hausa'},
          ),
        );
        await tester.pump();
        expect(seen, isNotEmpty);
        expect(seen, everyElement('hausa'));
        expect(seen, isNot(contains('yo')));
        await tester.tap(find.byKey(const Key('learn_words_review')));
        await tester.pumpAndSettle();
        expect(seen, everyElement('hausa'));
      },
    );

    testWidgets('Yoruba learner still sees yo and yoruba saves', (
      tester,
    ) async {
      await tester.pumpWidget(
        await _app(
          WordsTab(
            dueWordsCount: (language) {
              return VocabularyStore.sameLearnerLanguage(language, 'yo')
                  ? 1
                  : 0;
            },
            dueWordsForReview: (language) {
              if (!VocabularyStore.sameLearnerLanguage(language, 'yo')) {
                return const [];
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
      await tester.pump();
      expect(find.text('1 due for spaced repetition'), findsOneWidget);
    });

    testWidgets('missing language does not silently become yo', (tester) async {
      final seen = <String>[];
      await tester.pumpWidget(
        await _app(
          WordsTab(
            dueWordsCount: (language) {
              seen.add(language);
              return 3;
            },
          ),
          prefsValues: const <String, Object>{},
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('learn_words_language_missing')),
        findsOneWidget,
      );
      expect(find.text(kLearnWordsLanguageMissing), findsOneWidget);
      expect(find.byKey(const Key('learn_words_review')), findsNothing);
      expect(seen, isEmpty);
      expect(find.textContaining('yo'), findsNothing);
    });

    testWidgets('failed language load shows Retry and does not invent yo', (
      tester,
    ) async {
      var attempts = 0;
      await tester.pumpWidget(
        await _app(
          WordsTab(
            dueWordsCount: (_) => 0,
            loadStoredLanguage: () async {
              attempts += 1;
              if (attempts == 1) {
                throw Exception('prefs unavailable');
              }
              return 'igbo';
            },
          ),
          prefsValues: const <String, Object>{},
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('learn_words_language_error')),
        findsOneWidget,
      );
      expect(find.text(kLearnWordsLanguageLoadFailed), findsOneWidget);
      expect(find.text(kLearnWordsLanguageRetry), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byKey(const Key('learn_words_review')), findsNothing);
      await tester.tap(find.byKey(const Key('learn_words_language_retry')));
      await tester.pump();
      expect(find.byKey(const Key('learn_words_my_words')), findsOneWidget);
      expect(attempts, 2);
    });

    testWidgets('My Words from the hub uses the stored language', (
      tester,
    ) async {
      await tester.pumpWidget(
        await _app(
          WordsTab(dueWordsCount: (_) => 0),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('learn_words_my_words')));
      await tester.pump();
      await tester.pump();
      final MyWordsScreen screen = tester.widget<MyWordsScreen>(
        find.byType(MyWordsScreen),
      );
      expect(screen.languageCode, 'hausa');
    });

    testWidgets('Review Rush from WordsTab receives the stored language', (
      tester,
    ) async {
      await tester.pumpWidget(
        await _app(
          WordsTab(dueWordsCount: (_) => 0),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('learn_words_review_rush')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final GamifiedReviewScreen screen = tester.widget<GamifiedReviewScreen>(
        find.byType(GamifiedReviewScreen),
      );
      expect(screen.languageCode, 'hausa');
      expect(screen.languageCode, isNot('yo'));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('LensResultsLexiconLink', () {
    testWidgets('opens word card sheet when lexeme resolves', (tester) async {
      final lexeme = _fixtureLexeme();
      await tester.pumpWidget(
        await _app(
          Scaffold(
            body: LensResultsLexiconLink(
              lexemeId: lexeme.lexemeId,
              displayWord: 'ọkọ̀',
              fetchLexeme: (_) async => lexeme,
            ),
          ),
        ),
      );
      await tester.tap(find.text('ọkọ̀'));
      await tester.pumpAndSettle();
      expect(find.byType(WordCardSheet), findsOneWidget);
    });
  });

  group('ContributeHubScreen', () {
    testWidgets('Verify opens queue from Contribute hub', (tester) async {
      await tester.pumpWidget(
        await _app(const ContributeHubScreen(canApproveVerifications: false)),
      );
      await tester.tap(find.text(kVillageVerifyTileLabel));
      await tester.pumpAndSettle();
      expect(find.byType(VerifyQueueScreen), findsOneWidget);
    });

    testWidgets('non-native sees suggest-only copy on Verify', (tester) async {
      await tester.pumpWidget(
        await _app(const ContributeHubScreen(canApproveVerifications: false)),
      );
      expect(find.text(kVillageSuggestOnlyNotice), findsOneWidget);
      await tester.tap(find.text(kVillageVerifyTileLabel));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Native validators can review community word suggestions here.',
        ),
        findsOneWidget,
      );
    });
  });
}
